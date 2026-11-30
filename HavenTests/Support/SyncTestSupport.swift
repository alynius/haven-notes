import Foundation
import XCTest
@testable import Haven

/// Key store that keeps the key and salt in memory, so tests never touch the Keychain.
final class InMemoryKeyStore: EncryptionKeyStore {
    private(set) var items: [String: Data] = [:]

    func save(_ data: Data, account: String) throws { items[account] = data }
    func load(account: String) -> Data? { items[account] }
    func delete(account: String) { items[account] = nil }
}

/// An in-memory stand-in for haven-sync-server with the same behaviour as its
/// db.js: one account, a stamp per change, `since` cursors, tombstones, and
/// unchanged upserts skipped. Payloads go through the app's JSON encoding, so
/// dates come back in whole seconds as they do from the real server.
final class FakeSyncServer: SyncTransport {
    struct Stored<T> {
        var value: T
        var stamp: Int
    }

    var isConfigured = true
    private(set) var notes: [String: Stored<Note>] = [:]
    private(set) var tasks: [String: Stored<NoteTask>] = [:]
    private var tombstones: [String: Int] = [:] // "note:<id>" / "task:<id>" -> stamp
    private var clock = 0
    /// Every payload received, in order.
    private(set) var pushes: [SyncPushPayload] = []
    private(set) var pullCount = 0

    private let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }()
    private let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()

    func configure(serverURL: URL, authToken: String) { isConfigured = true }
    func restore(serverURL: URL) {}
    func clearCredentials() {}

    func push(_ payload: SyncPushPayload) async throws {
        let payload = try decoder.decode(SyncPushPayload.self, from: encoder.encode(payload))
        pushes.append(payload)
        clock += 1
        for note in payload.notes {
            if let existing = notes[note.id]?.value, Self.sameContent(existing, note) { continue }
            notes[note.id] = Stored(value: note, stamp: clock)
            tombstones["note:\(note.id)"] = nil
        }
        for task in payload.tasks {
            if let existing = tasks[task.id]?.value, Self.sameContent(existing, task) { continue }
            tasks[task.id] = Stored(value: task, stamp: clock)
            tombstones["task:\(task.id)"] = nil
        }
        for id in payload.deletedNoteIDs {
            notes[id] = nil
            tombstones["note:\(id)"] = clock
        }
        for id in payload.deletedTaskIDs {
            tasks[id] = nil
            tombstones["task:\(id)"] = clock
        }
    }

    func pull(since timestamp: String?) async throws -> SyncPullResponse {
        pullCount += 1
        clock += 1
        let since = timestamp.flatMap(Int.init) ?? 0
        let response = SyncPullResponse(
            notes: notes.values.filter { $0.stamp > since }.map(\.value),
            tasks: tasks.values.filter { $0.stamp > since }.map(\.value),
            deletedNoteIDs: tombstones.filter { $0.key.hasPrefix("note:") && $0.value > since }.map { String($0.key.dropFirst(5)) },
            deletedTaskIDs: tombstones.filter { $0.key.hasPrefix("task:") && $0.value > since }.map { String($0.key.dropFirst(5)) },
            serverTimestamp: String(clock)
        )
        return try decoder.decode(SyncPullResponse.self, from: encoder.encode(response))
    }

    /// Store a note as if another client had pushed it.
    func seed(notes seeded: [Note] = [], tasks seededTasks: [NoteTask] = []) async throws {
        try await push(SyncPushPayload(notes: seeded, tasks: seededTasks, deletedNoteIDs: [], deletedTaskIDs: []))
    }

    func delete(noteIDs: [String] = [], taskIDs: [String] = []) async throws {
        try await push(SyncPushPayload(notes: [], tasks: [], deletedNoteIDs: noteIDs, deletedTaskIDs: taskIDs))
    }

    private static func sameContent(_ a: Note, _ b: Note) -> Bool {
        a.title == b.title && a.bodyHTML == b.bodyHTML && a.bodyPlaintext == b.bodyPlaintext
            && a.isPinned == b.isPinned && a.isDeleted == b.isDeleted && a.folderID == b.folderID
    }

    private static func sameContent(_ a: NoteTask, _ b: NoteTask) -> Bool {
        a.noteID == b.noteID && a.text == b.text && a.isCompleted == b.isCompleted && a.position == b.position
    }
}

/// One device: its own database file, key store and SyncManager.
@MainActor
final class TestDevice {
    let db: DatabaseManager
    let notes: NoteRepository
    let tasks: TaskRepository
    let folders: FolderRepository
    let keyStore: InMemoryKeyStore
    let encryption: EncryptionService
    let sync: SyncManager
    private let fileURL: URL

    init(transport: SyncTransport, keyStore: InMemoryKeyStore = InMemoryKeyStore()) throws {
        fileURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("haven-test-\(UUID().uuidString).sqlite")
        db = DatabaseManager(fileURL: fileURL)
        try db.open()
        db.createTables()
        notes = NoteRepository(db: db)
        tasks = TaskRepository(db: db)
        folders = FolderRepository(db: db)
        self.keyStore = keyStore
        encryption = EncryptionService(keyStore: keyStore)
        _ = encryption.loadKeyFromKeychain()
        sync = SyncManager(db: db, noteRepo: notes, taskRepo: tasks, encryptionService: encryption, httpClient: transport)
    }

    func turnOnSync() async throws {
        try await sync.setEnabled(true)
    }

    func unsyncedCount() async throws -> Int {
        try await sync.fetchUnsyncedChanges().count
    }

    func setting(_ key: String) throws -> String? {
        var value: String?
        try db.query("SELECT value FROM app_settings WHERE key = ?", params: [key]) { stmt in
            value = DatabaseManager.columnText(stmt, 0)
        }
        return value
    }

    func close() async {
        try? await sync.setEnabled(false)
        db.close()
        for suffix in ["", "-wal", "-shm"] {
            try? FileManager.default.removeItem(atPath: fileURL.path + suffix)
        }
    }
}

extension XCTestCase {
    /// A device that is closed and deleted when the test ends.
    @MainActor
    func makeDevice(_ transport: SyncTransport, keyStore: InMemoryKeyStore = InMemoryKeyStore()) throws -> TestDevice {
        let device = try TestDevice(transport: transport, keyStore: keyStore)
        addTeardownBlock { await device.close() }
        return device
    }
}

/// A fixed date in whole seconds, as the server returns them.
func wholeSecondDate(_ string: String) -> Date {
    ISO8601DateFormatter().date(from: string)!
}
