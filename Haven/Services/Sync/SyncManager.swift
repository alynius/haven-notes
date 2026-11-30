import Foundation
import os

/// Why sync or turning on encryption stopped because of the account's encryption settings.
enum SyncEncryptionError: Error, LocalizedError, Equatable {
    /// The password entered doesn't match the one used on the other devices.
    case wrongPassword
    /// The server's encryption salt or key check doesn't match this device's key.
    case passwordReentryRequired
    /// The server holds encrypted notes but encryption is off on this device.
    case encryptionRequired
    /// The server's encryption settings are in a format this version can't read.
    case unsupportedParams

    var errorDescription: String? {
        switch self {
        case .wrongPassword:
            return "That password doesn't match the encryption password used on your other devices. Nothing was changed."
        case .passwordReentryRequired:
            return "Your other devices use a different encryption key. Re-enter your encryption password in Settings › Encryption to keep syncing."
        case .encryptionRequired:
            return "The notes on your sync server are encrypted. Turn on encryption in Settings › Encryption with the same password to sync them."
        case .unsupportedParams:
            return "Your sync server has encryption settings from a newer version of Haven. Update Haven on this device to keep syncing."
        }
    }
}

@MainActor
final class SyncManager: ObservableObject, SyncManagerProtocol {
    @Published private(set) var status: SyncStatus = .disabled
    @Published private(set) var isEnabled: Bool = false
    /// Pulled notes and tasks the last pull couldn't apply, for example ones that don't decrypt.
    @Published private(set) var skippedItemCount: Int = 0
    /// True when the server's encryption key differs from this device's,
    /// so the person must re-enter their encryption password.
    @Published private(set) var needsEncryptionPassword: Bool = false

    private let changeQueue: ChangeQueue
    private let conflictResolver: ConflictResolver
    private let httpClient: SyncTransport
    private let noteRepo: NoteRepository
    private let taskRepo: TaskRepository
    private let db: DatabaseManager
    private let encryptionService: EncryptionService
    private let logger = Logger(subsystem: "com.havennotes.app", category: "sync")

    /// app_settings key: the salt (base64) this device has confirmed is the one on the server.
    private static let confirmedSaltKey = "e2e_confirmed_salt"
    private static let lastSyncKey = "last_sync_timestamp"

    private var syncTimer: Timer?

    init(
        db: DatabaseManager,
        noteRepo: NoteRepository,
        taskRepo: TaskRepository,
        encryptionService: EncryptionService,
        httpClient: SyncTransport = SyncHTTPClient()
    ) {
        self.db = db
        self.changeQueue = ChangeQueue(db: db)
        self.conflictResolver = ConflictResolver()
        self.httpClient = httpClient
        self.noteRepo = noteRepo
        self.taskRepo = taskRepo
        self.encryptionService = encryptionService
    }

    func setEnabled(_ enabled: Bool) async throws {
        isEnabled = enabled
        status = enabled ? .idle : .disabled

        // Save setting
        try db.executeStatement(
            "UPDATE app_settings SET value = ? WHERE key = 'sync_enabled'",
            params: [enabled ? "true" : "false"]
        )

        if enabled {
            startPeriodicSync()
        } else {
            stopPeriodicSync()
            httpClient.clearCredentials()
        }
    }

    /// Brings back the saved server address and the on/off setting at launch, so sync keeps running
    /// after a restart. The token is already back: SyncHTTPClient reads it from the Keychain.
    func restoreSavedSettings() {
        do {
            if let address = try setting("sync_server_url"), let url = URL(string: address) {
                httpClient.restore(serverURL: url)
            }
            if try setting("sync_enabled") == "true", httpClient.isConfigured {
                isEnabled = true
                status = .idle
                startPeriodicSync()
            }
        } catch {
            logger.warning("Couldn't restore the sync settings: \(String(describing: type(of: error)), privacy: .public)")
        }
    }

    func configure(serverURL: URL, authToken: String) async throws {
        httpClient.configure(serverURL: serverURL, authToken: authToken)
        try db.executeStatement(
            "UPDATE app_settings SET value = ? WHERE key = 'sync_server_url'",
            params: [serverURL.absoluteString]
        )
    }

    func sync() async throws {
        guard isEnabled else { return }
        status = .syncing

        do {
            // Before anything is applied or uploaded, make sure the server has this device's salt.
            if encryptionService.hasKey {
                try await confirmRemoteEncryptionParams()
            }
            let pull = try await applyPull()
            skippedItemCount = pull.skipped
            if let blocked = pull.blocked { throw blocked }
            try await pushChanges()
            // Purge synced log entries older than 30 days to prevent unbounded growth
            try changeQueue.purgeSynced(olderThan: Date().addingTimeInterval(-30 * 86400))
            status = .idle
        } catch {
            status = .error(error.localizedDescription)
            throw error
        }
    }

    func pushChanges() async throws {
        let unsynced = try changeQueue.fetchUnsynced()
        guard !unsynced.isEmpty else { return }

        let encrypt = encryptionService.hasKey

        // Gather changed entities
        var notes: [Note] = []
        var tasks: [NoteTask] = []
        var deletedNoteIDs: [String] = []
        var deletedTaskIDs: [String] = []
        var changedNoteIDs: Set<String> = []

        // Collect unique note IDs that have task changes so we can fetch their tasks
        var noteIDsWithTaskChanges: Set<String> = []

        for entry in unsynced {
            switch (entry.entityType, entry.operation) {
            case ("note", _) where entry.entityID == E2EParams.noteID:
                break // never upload the reserved encryption note as a normal note
            case ("note", "delete"):
                deletedNoteIDs.append(entry.entityID)
            case ("note", _):
                guard changedNoteIDs.insert(entry.entityID).inserted else { break }
                if var note = try await noteRepo.fetchByID(entry.entityID) {
                    if encrypt {
                        note = try encryptionService.encryptNote(note)
                    }
                    notes.append(note)
                }
            case ("task", "delete"):
                deletedTaskIDs.append(entry.entityID)
            case ("task", "reorder"):
                // TaskRepository.reorder records the note's ID, not a task's.
                noteIDsWithTaskChanges.insert(entry.entityID)
            case ("task", _):
                // Look up the note_id for this task to fetch all tasks for that note
                let taskID = entry.entityID
                try db.query(
                    "SELECT note_id FROM \(HavenConstants.Database.tasksTable) WHERE id = ?",
                    params: [taskID]
                ) { stmt in
                    let noteID = DatabaseManager.columnTextNonNull(stmt, 0)
                    noteIDsWithTaskChanges.insert(noteID)
                }
            default:
                break
            }
        }

        // Fetch tasks for notes that had task changes
        for noteID in noteIDsWithTaskChanges {
            for var task in try await taskRepo.fetchTasks(for: noteID) {
                if encrypt {
                    task = try encryptionService.encryptTask(task)
                }
                tasks.append(task)
            }
        }

        let payload = SyncPushPayload(
            notes: notes,
            tasks: tasks,
            deletedNoteIDs: deletedNoteIDs,
            deletedTaskIDs: deletedTaskIDs
        )

        try await httpClient.push(payload)

        // Mark as synced
        let ids = unsynced.map(\.id)
        try changeQueue.markSynced(ids: ids)
    }

    func pullChanges() async throws {
        let pull = try await applyPull()
        skippedItemCount = pull.skipped
        if let blocked = pull.blocked { throw blocked }
    }

    func recordChange(entityType: String, entityID: String, operation: String) async throws {
        try changeQueue.record(entityType: entityType, entityID: entityID, operation: operation)
    }

    func markSynced(ids: [Int]) async throws {
        try changeQueue.markSynced(ids: ids)
    }

    func fetchUnsyncedChanges() async throws -> [SyncLogEntry] {
        try changeQueue.fetchUnsynced()
    }

    func resolveConflict(local: Note, remote: Note) -> Note {
        conflictResolver.resolve(local: local, remote: remote)
    }

    // MARK: - Encryption

    /// Turn on end-to-end encryption with `password`, or replace this device's key
    /// when the server's differs. With sync set up, the salt comes from the server
    /// (or is published to it), so every device with the same password derives the
    /// same key. Throws `SyncEncryptionError.wrongPassword` when the password doesn't
    /// match the server's key check. If it throws before the key is saved, the
    /// device's key, salt and upload queue are left as they were.
    func enableEncryption(password: String) async throws {
        let syncConfigured = isEnabled && httpClient.isConfigured
        var remote: E2EParams?
        if syncConfigured {
            remote = try await fetchRemoteParams()
            if remote == nil && !encryptionService.hasKey {
                // Apply plain-text changes waiting on the server first:
                // once the key is on they would no longer decrypt.
                let pull = try await applyPull()
                skippedItemCount = pull.skipped
            }
        }

        let salt = try remote?.salt ?? encryptionService.storedSalt ?? EncryptionService.generateSalt()
        let service = encryptionService
        // PBKDF2 is deliberately slow, so derive off the main actor.
        let key = try await Task.detached(priority: .userInitiated) {
            try service.deriveKey(from: password, salt: salt).key
        }.value

        if let remote {
            guard remote.verifies(key) else { throw SyncEncryptionError.wrongPassword }
        } else if syncConfigured {
            try await publish(try E2EParams.make(salt: salt, key: key))
        }

        try encryptionService.activate(key: key, salt: salt)
        // Without sync, the salt is published (or checked) on the first sync.
        try setSetting(Self.confirmedSaltKey, syncConfigured ? salt.base64EncodedString() : nil)
        needsEncryptionPassword = false
        try await repairLocalCiphertext()
        // Upload every note and task again so the server's copies become ciphertext.
        try changeQueue.queueAllForUpload()
    }

    /// Remove the key from this device. Later syncs from this device upload plain text.
    func disableEncryption() {
        encryptionService.deleteKeyFromKeychain()
        needsEncryptionPassword = false
    }

    /// Make sure the server holds this device's salt. Runs once per salt: publishes it
    /// when the server has none, and stops sync when the server's differs.
    private func confirmRemoteEncryptionParams() async throws {
        guard let salt = encryptionService.storedSalt else { return }
        if try setting(Self.confirmedSaltKey) == salt.base64EncodedString() { return }

        if let remote = try await fetchRemoteParams() {
            guard remote.salt == salt, keyMatches(remote) else {
                needsEncryptionPassword = true
                throw SyncEncryptionError.passwordReentryRequired
            }
        } else {
            // Encryption was set up before sync: publish this device's salt.
            let check = try encryptionService.encrypt(E2EParams.checkPlaintext)
            try await publish(E2EParams(salt: salt, check: check))
        }
        try setSetting(Self.confirmedSaltKey, salt.base64EncodedString())
        needsEncryptionPassword = false
    }

    /// Look for the reserved encryption note among everything on the server.
    private func fetchRemoteParams() async throws -> E2EParams? {
        let everything = try await httpClient.pull(since: nil)
        guard let note = everything.notes.first(where: { $0.id == E2EParams.noteID }) else { return nil }
        guard let params = E2EParams(note: note) else { throw SyncEncryptionError.unsupportedParams }
        return params
    }

    private func publish(_ params: E2EParams) async throws {
        try await httpClient.push(SyncPushPayload(
            notes: [params.note()],
            tasks: [],
            deletedNoteIDs: [],
            deletedTaskIDs: []
        ))
    }

    private func keyMatches(_ params: E2EParams) -> Bool {
        (try? encryptionService.decrypt(params.check)) == E2EParams.checkPlaintext
    }

    /// Check the reserved encryption note from a pull against this device's key.
    /// Returns why sync must stop, or nil when they match.
    private func checkPulledParams(_ note: Note) throws -> SyncEncryptionError? {
        guard let params = E2EParams(note: note) else { return .unsupportedParams }
        guard encryptionService.hasKey else { return .encryptionRequired }
        if params.salt == encryptionService.storedSalt, keyMatches(params) {
            try setSetting(Self.confirmedSaltKey, params.salt.base64EncodedString())
            return nil
        }
        try setSetting(Self.confirmedSaltKey, nil)
        needsEncryptionPassword = true
        return .passwordReentryRequired
    }

    /// Notes and tasks that arrived as ciphertext while this device had no key were
    /// stored as they came. Put back the plain text of any that open with the new key,
    /// so they aren't encrypted a second time when everything is uploaded again.
    private func repairLocalCiphertext() async throws {
        for note in try await noteRepo.fetchAll() where Data(base64Encoded: note.title) != nil {
            guard let title = try? encryptionService.decrypt(note.title),
                  let body = try? encryptionService.decrypt(note.bodyHTML) else { continue }
            var plain = note
            plain.title = title
            plain.bodyHTML = body
            try await noteRepo.applyFromSync(plain)
        }
        for task in try await taskRepo.fetchAll() where Data(base64Encoded: task.text) != nil {
            guard let plain = try? encryptionService.decryptTask(task) else { continue }
            _ = try await taskRepo.applyFromSync(plain)
        }
    }

    // MARK: - Pull

    private struct PullResult {
        var skipped = 0
        /// Set when nothing was applied because of the account's encryption settings.
        var blocked: SyncEncryptionError?
    }

    /// Pull and apply remote changes. A note or task that can't be applied is
    /// skipped and counted, and the rest still go through.
    private func applyPull() async throws -> PullResult {
        let response = try await httpClient.pull(since: try setting(Self.lastSyncKey))

        // The reserved encryption note is never applied as a note. When it shows
        // this device's key is wrong or missing, apply nothing and keep the cursor,
        // so these changes come again once the password is entered.
        if let paramsNote = response.notes.first(where: { $0.id == E2EParams.noteID }),
           let blocked = try checkPulledParams(paramsNote) {
            return PullResult(blocked: blocked)
        }
        if response.deletedNoteIDs.contains(E2EParams.noteID) {
            // Publish it again on the next sync.
            try setSetting(Self.confirmedSaltKey, nil)
        }

        var skipped = 0
        for remoteNote in response.notes where remoteNote.id != E2EParams.noteID {
            do {
                try await applyRemoteNote(remoteNote)
            } catch {
                skipped += 1
                logSkip("note", id: remoteNote.id, error: error)
            }
        }
        for noteID in response.deletedNoteIDs where noteID != E2EParams.noteID {
            do {
                try await noteRepo.softDeleteFromSync(id: noteID)
            } catch {
                skipped += 1
                logSkip("note deletion", id: noteID, error: error)
            }
        }
        for remoteTask in response.tasks {
            do {
                let applied = try await applyRemoteTask(remoteTask)
                if !applied {
                    logger.info("Sync skipped a pulled task (\(remoteTask.id, privacy: .private(mask: .hash))): its note isn't on this device")
                }
            } catch {
                skipped += 1
                logSkip("task", id: remoteTask.id, error: error)
            }
        }
        for taskID in response.deletedTaskIDs {
            do {
                try await taskRepo.deleteFromSync(id: taskID)
            } catch {
                skipped += 1
                logSkip("task deletion", id: taskID, error: error)
            }
        }

        // Advance the cursor even when some items were skipped, so one bad item can't stop sync.
        try setSetting(Self.lastSyncKey, response.serverTimestamp)
        return PullResult(skipped: skipped)
    }

    private func applyRemoteNote(_ remoteNote: Note) async throws {
        var note = remoteNote
        if encryptionService.hasKey {
            note = try encryptionService.decryptNote(remoteNote)
        }
        if let local = try await noteRepo.fetchByID(note.id) {
            // Last write wins; on a tie the local copy is kept.
            guard conflictResolver.resolve(local: local, remote: note).updatedAt > local.updatedAt else { return }
        }
        try await noteRepo.applyFromSync(note)
    }

    /// Returns false when the task's note isn't on this device.
    private func applyRemoteTask(_ remoteTask: NoteTask) async throws -> Bool {
        var task = remoteTask
        if encryptionService.hasKey {
            task = try encryptionService.decryptTask(remoteTask)
        }
        if let local = try await taskRepo.fetchByID(task.id) {
            // Last write wins; on a tie the local copy is kept.
            guard conflictResolver.resolve(local: local, remote: task).updatedAt > local.updatedAt else { return true }
        }
        return try await taskRepo.applyFromSync(task)
    }

    /// Log a skipped item by kind, hashed ID and error type only: never its content.
    private func logSkip(_ kind: String, id: String, error: Error) {
        let errorType = String(describing: type(of: error))
        logger.warning("Sync skipped a pulled \(kind, privacy: .public) (\(id, privacy: .private(mask: .hash))): \(errorType, privacy: .public)")
    }

    // MARK: - Settings

    private func setting(_ key: String) throws -> String? {
        var value: String?
        try db.query("SELECT value FROM app_settings WHERE key = ?", params: [key]) { stmt in
            let text = DatabaseManager.columnTextNonNull(stmt, 0)
            if !text.isEmpty { value = text }
        }
        return value
    }

    private func setSetting(_ key: String, _ value: String?) throws {
        try db.executeStatement(
            "INSERT OR REPLACE INTO app_settings (key, value) VALUES (?, ?)",
            params: [key, value ?? ""]
        )
    }

    // MARK: - Private

    private func startPeriodicSync() {
        syncTimer = Timer.scheduledTimer(withTimeInterval: HavenConstants.defaultSyncIntervalSeconds, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                try? await self?.sync()
            }
        }
        syncTimer?.tolerance = 60
    }

    private func stopPeriodicSync() {
        syncTimer?.invalidate()
        syncTimer = nil
    }
}
