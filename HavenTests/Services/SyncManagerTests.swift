import XCTest
import CryptoKit
@testable import Haven

@MainActor
final class SyncManagerTests: XCTestCase {

    // MARK: - Pulled tasks (1)

    func testPullAppliesTasksAndDeletionsWithoutQueueingThem() async throws {
        let server = FakeSyncServer()
        let device = try makeDevice(server)
        try await device.turnOnSync()

        let remoteUpdatedAt = wholeSecondDate("2026-01-02T03:04:05Z")
        let note = Note(id: "n1", title: "Groceries", bodyHTML: "list", updatedAt: remoteUpdatedAt)
        let task = NoteTask(id: "t1", noteID: "n1", text: "Milk", position: 2, updatedAt: remoteUpdatedAt)
        let orphan = NoteTask(id: "t2", noteID: "missing-note", text: "Orphan")
        try await server.seed(notes: [note], tasks: [task, orphan])

        try await device.sync.sync()

        let stored = try await device.tasks.fetchByID("t1")
        XCTAssertEqual(stored?.text, "Milk")
        XCTAssertEqual(stored?.position, 2)
        XCTAssertEqual(stored?.updatedAt, remoteUpdatedAt, "keeps the remote updatedAt")
        let orphanStored = try await device.tasks.fetchByID("t2")
        XCTAssertNil(orphanStored, "a task whose note isn't on the device is skipped")
        let unsynced = try await device.unsyncedCount()
        XCTAssertEqual(unsynced, 0, "pulled notes and tasks are not queued for upload")

        try await server.delete(taskIDs: ["t1"])
        try await device.sync.sync()

        let deleted = try await device.tasks.fetchByID("t1")
        XCTAssertNil(deleted)
        let unsyncedAfterDelete = try await device.unsyncedCount()
        XCTAssertEqual(unsyncedAfterDelete, 0)
    }

    func testOlderRemoteTaskDoesNotOverwriteNewerLocalTask() async throws {
        let server = FakeSyncServer()
        let device = try makeDevice(server)
        try await device.turnOnSync()
        let note = try await device.notes.create(title: "Note", bodyHTML: "", folderID: nil)
        let local = try await device.tasks.create(noteID: note.id, text: "New text", position: 0)
        try await server.seed(tasks: [NoteTask(id: local.id, noteID: note.id, text: "Old text",
                                              updatedAt: wholeSecondDate("2020-01-01T00:00:00Z"))])

        try await device.sync.pullChanges()

        let stored = try await device.tasks.fetchByID(local.id)
        XCTAssertEqual(stored?.text, "New text")
    }

    // MARK: - Pulled notes are not re-uploaded (2)

    func testPulledNoteKeepsRemoteUpdatedAtAndIsNotQueued() async throws {
        let server = FakeSyncServer()
        let device = try makeDevice(server)
        try await device.turnOnSync()
        let remoteUpdatedAt = wholeSecondDate("2026-03-04T05:06:07Z")
        try await server.seed(notes: [Note(id: "n1", title: "From phone", bodyHTML: "Hello", updatedAt: remoteUpdatedAt)])

        try await device.sync.sync()

        let stored = try await device.notes.fetchByID("n1")
        XCTAssertEqual(stored?.title, "From phone")
        XCTAssertEqual(stored?.updatedAt, remoteUpdatedAt)
        let unsynced = try await device.unsyncedCount()
        XCTAssertEqual(unsynced, 0)

        // A second sync uploads nothing: the pulled note isn't sent back.
        let pushesBefore = server.pushes.count
        try await device.sync.sync()
        XCTAssertEqual(server.pushes.count, pushesBefore)

        try await server.delete(noteIDs: ["n1"])
        try await device.sync.sync()
        let deleted = try await device.notes.fetchByID("n1")
        XCTAssertEqual(deleted?.isDeleted, true)
        XCTAssertEqual(deleted?.updatedAt, remoteUpdatedAt, "a pulled deletion doesn't restamp the note")
        let unsyncedAfterDelete = try await device.unsyncedCount()
        XCTAssertEqual(unsyncedAfterDelete, 0)
    }

    func testOlderRemoteNoteDoesNotOverwriteNewerLocalEdit() async throws {
        let server = FakeSyncServer()
        let device = try makeDevice(server)
        try await device.turnOnSync()
        let local = try await device.notes.create(title: "Local edit", bodyHTML: "new", folderID: nil)
        try await server.seed(notes: [Note(id: local.id, title: "Old", bodyHTML: "old",
                                          updatedAt: wholeSecondDate("2020-01-01T00:00:00Z"))])

        try await device.sync.sync()

        let stored = try await device.notes.fetchByID(local.id)
        XCTAssertEqual(stored?.title, "Local edit")
        XCTAssertEqual(server.notes[local.id]?.value.title, "Local edit", "the local edit is still pushed")
    }

    func testEncryptedNotesStopBeingReuploadedAfterOneRoundTrip() async throws {
        let server = FakeSyncServer()
        let phone = try makeDevice(server)
        let laptop = try makeDevice(server)
        try await phone.turnOnSync()
        try await laptop.turnOnSync()
        try await phone.sync.enableEncryption(password: "correct horse")
        try await laptop.sync.enableEncryption(password: "correct horse")

        _ = try await phone.notes.create(title: "Secret", bodyHTML: "body", folderID: nil)
        try await phone.sync.sync()
        try await laptop.sync.sync()
        try await phone.sync.sync()
        try await laptop.sync.sync()

        // Ciphertext differs on every upload, so a loop would show up as new pushes here.
        let pushesBefore = server.pushes.count
        try await phone.sync.sync()
        try await laptop.sync.sync()
        XCTAssertEqual(server.pushes.count, pushesBefore)
        let phoneUnsynced = try await phone.unsyncedCount()
        let laptopUnsynced = try await laptop.unsyncedCount()
        XCTAssertEqual(phoneUnsynced, 0)
        XCTAssertEqual(laptopUnsynced, 0)
    }

    // MARK: - Folders (3)

    func testRemoteNoteInUnknownFolderFallsBackToNoFolder() async throws {
        let server = FakeSyncServer()
        let device = try makeDevice(server)
        try await device.turnOnSync()
        let folder = try await device.folders.create(name: "Work")
        try await server.seed(notes: [
            Note(id: "unknown-folder", title: "A", folderID: "folder-on-another-device"),
            Note(id: "known-folder", title: "B", folderID: folder.id)
        ])

        try await device.sync.sync()

        let unknown = try await device.notes.fetchByID("unknown-folder")
        let known = try await device.notes.fetchByID("known-folder")
        XCTAssertNotNil(unknown)
        XCTAssertNil(unknown?.folderID)
        XCTAssertEqual(known?.folderID, folder.id)
        XCTAssertEqual(device.sync.skippedItemCount, 0)
    }

    func testUpdateWritesFolderID() async throws {
        let device = try makeDevice(FakeSyncServer())
        let folder = try await device.folders.create(name: "Home")
        var note = try await device.notes.create(title: "Note", bodyHTML: "", folderID: nil)

        note.folderID = folder.id
        try await device.notes.update(note)
        let moved = try await device.notes.fetchByID(note.id)
        XCTAssertEqual(moved?.folderID, folder.id)

        note.folderID = "no-such-folder"
        try await device.notes.update(note)
        let fallback = try await device.notes.fetchByID(note.id)
        XCTAssertNil(fallback?.folderID)
    }

    // MARK: - Task text encryption (4)

    func testTaskTextIsEncryptedOnPushAndDecryptedOnPull() async throws {
        let server = FakeSyncServer()
        let phone = try makeDevice(server)
        let laptop = try makeDevice(server)
        try await phone.turnOnSync()
        try await laptop.turnOnSync()
        try await phone.sync.enableEncryption(password: "correct horse")
        try await laptop.sync.enableEncryption(password: "correct horse")

        let note = try await phone.notes.create(title: "Trip", bodyHTML: "", folderID: nil)
        let task = try await phone.tasks.create(noteID: note.id, text: "Book flights", position: 0)
        try await phone.sync.sync()

        let uploaded = try XCTUnwrap(server.tasks[task.id]?.value)
        XCTAssertNotEqual(uploaded.text, "Book flights")
        XCTAssertEqual(try phone.encryption.decrypt(uploaded.text), "Book flights")

        try await laptop.sync.sync()
        let pulled = try await laptop.tasks.fetchByID(task.id)
        XCTAssertEqual(pulled?.text, "Book flights")
    }

    // MARK: - One bad item doesn't stop sync (5)

    func testUndecryptableNoteIsSkippedAndSyncContinues() async throws {
        let server = FakeSyncServer()
        let device = try makeDevice(server)
        try await device.turnOnSync()
        try await device.sync.enableEncryption(password: "correct horse")
        try await device.sync.sync()

        let good = try device.encryption.encryptNote(Note(id: "good", title: "Readable", bodyHTML: "ok"))
        let otherKey = SymmetricKey(size: .bits256)
        let bad = Note(id: "bad",
                       title: try EncryptionService.encrypt("Other key", using: otherKey),
                       bodyHTML: try EncryptionService.encrypt("x", using: otherKey),
                       bodyPlaintext: try EncryptionService.encrypt("x", using: otherKey))
        let badTask = NoteTask(id: "bad-task", noteID: "good", text: "not base64 ciphertext")
        try await server.seed(notes: [bad, good], tasks: [badTask])
        let localNote = try await device.notes.create(title: "Written offline", bodyHTML: "", folderID: nil)

        try await device.sync.sync()

        XCTAssertEqual(device.sync.status, .idle)
        XCTAssertEqual(device.sync.skippedItemCount, 2)
        let goodStored = try await device.notes.fetchByID("good")
        let badStored = try await device.notes.fetchByID("bad")
        XCTAssertEqual(goodStored?.title, "Readable")
        XCTAssertNil(badStored)
        XCTAssertNotNil(server.notes[localNote.id], "push still ran")

        // The cursor moved past the bad items, so they aren't retried every sync.
        try await device.sync.sync()
        XCTAssertEqual(device.sync.skippedItemCount, 0)
    }

    // MARK: - Turning encryption on and off (6)

    func testEnablingEncryptionReuploadsEverythingAsCiphertext() async throws {
        let server = FakeSyncServer()
        let device = try makeDevice(server)
        try await device.turnOnSync()
        let note = try await device.notes.create(title: "Plain title", bodyHTML: "Plain body", folderID: nil)
        let task = try await device.tasks.create(noteID: note.id, text: "Plain task", position: 0)
        try await device.sync.sync()
        XCTAssertEqual(server.notes[note.id]?.value.title, "Plain title")

        try await device.sync.enableEncryption(password: "correct horse")
        try await device.sync.sync()

        let uploadedNote = try XCTUnwrap(server.notes[note.id]?.value)
        let uploadedTask = try XCTUnwrap(server.tasks[task.id]?.value)
        XCTAssertEqual(try device.encryption.decrypt(uploadedNote.title), "Plain title")
        XCTAssertEqual(try device.encryption.decrypt(uploadedNote.bodyHTML), "Plain body")
        XCTAssertEqual(try device.encryption.decrypt(uploadedTask.text), "Plain task")
    }

    func testDisablingKeepsSaltSoTheSamePasswordReadsOldNotesAgain() async throws {
        let device = try makeDevice(FakeSyncServer())
        try await device.sync.enableEncryption(password: "correct horse")
        let salt = try XCTUnwrap(device.encryption.storedSalt)
        let ciphertext = try device.encryption.encrypt("hello")

        device.sync.disableEncryption()
        XCTAssertFalse(device.encryption.hasKey)
        XCTAssertEqual(device.encryption.storedSalt, salt)

        try await device.sync.enableEncryption(password: "correct horse")
        XCTAssertEqual(try device.encryption.decrypt(ciphertext), "hello")
    }

    // MARK: - Shared salt (7)

    func testSecondDeviceWithSamePasswordReadsFirstDevicesNotes() async throws {
        let server = FakeSyncServer()
        let phone = try makeDevice(server)
        let laptop = try makeDevice(server)
        try await phone.turnOnSync()
        try await laptop.turnOnSync()

        try await phone.sync.enableEncryption(password: "correct horse")
        let params = try XCTUnwrap(server.notes[E2EParams.noteID].flatMap { E2EParams(note: $0.value) })
        XCTAssertEqual(params.salt, phone.encryption.storedSalt)
        XCTAssertTrue(server.notes[E2EParams.noteID]?.value.title.hasPrefix("v1:") ?? false)

        let note = try await phone.notes.create(title: "Shared", bodyHTML: "Across devices", folderID: nil)
        try await phone.sync.sync()

        try await laptop.sync.enableEncryption(password: "correct horse")
        XCTAssertEqual(laptop.encryption.storedSalt, phone.encryption.storedSalt)
        try await laptop.sync.sync()

        let pulled = try await laptop.notes.fetchByID(note.id)
        XCTAssertEqual(pulled?.title, "Shared")
        XCTAssertEqual(pulled?.bodyHTML, "Across devices")
        XCTAssertEqual(laptop.sync.skippedItemCount, 0)

        // The reserved note never becomes a local note or a normal upload.
        let phoneParams = try await phone.notes.fetchByID(E2EParams.noteID)
        let laptopParams = try await laptop.notes.fetchByID(E2EParams.noteID)
        XCTAssertNil(phoneParams)
        XCTAssertNil(laptopParams)
        let laptopNotes = try await laptop.notes.fetchAll()
        XCTAssertFalse(laptopNotes.contains { $0.id == E2EParams.noteID })
        let normalUploads = server.pushes.filter { $0.notes.count != 1 || $0.notes.first?.id != E2EParams.noteID }
        XCTAssertFalse(normalUploads.contains { $0.notes.contains { $0.id == E2EParams.noteID } })
    }

    func testWrongPasswordOnSecondDeviceChangesNothing() async throws {
        let server = FakeSyncServer()
        let phone = try makeDevice(server)
        let laptop = try makeDevice(server)
        try await phone.turnOnSync()
        try await laptop.turnOnSync()
        try await phone.sync.enableEncryption(password: "correct horse")
        _ = try await laptop.notes.create(title: "Laptop note", bodyHTML: "", folderID: nil)
        let unsyncedBefore = try await laptop.unsyncedCount()
        let pushesBefore = server.pushes.count

        do {
            try await laptop.sync.enableEncryption(password: "wrong password")
            XCTFail("expected wrongPassword")
        } catch let error as SyncEncryptionError {
            XCTAssertEqual(error, .wrongPassword)
        }

        XCTAssertFalse(laptop.encryption.hasKey)
        XCTAssertNil(laptop.encryption.storedSalt)
        let unsyncedAfter = try await laptop.unsyncedCount()
        XCTAssertEqual(unsyncedAfter, unsyncedBefore)
        XCTAssertEqual(server.pushes.count, pushesBefore)
    }

    func testLocalSaltIsPublishedOnFirstSync() async throws {
        let server = FakeSyncServer()
        // An existing user: key and salt already in the Keychain from an earlier version.
        let keyStore = InMemoryKeyStore()
        let salt = try EncryptionService.generateSalt()
        let key = SymmetricKey(size: .bits256)
        try keyStore.save(key.withUnsafeBytes { Data($0) }, account: "masterKey")
        try keyStore.save(salt, account: "masterSalt")
        let device = try makeDevice(server, keyStore: keyStore)
        XCTAssertTrue(device.encryption.hasKey)

        try await device.turnOnSync()
        try await device.sync.sync()

        let params = try XCTUnwrap(server.notes[E2EParams.noteID].flatMap { E2EParams(note: $0.value) })
        XCTAssertEqual(params.salt, salt, "keeps the salt the user already has")
        XCTAssertTrue(params.verifies(key))
    }

    func testDifferentRemoteSaltAsksForPasswordAgain() async throws {
        let server = FakeSyncServer()
        let phone = try makeDevice(server)
        let laptop = try makeDevice(server)
        try await phone.turnOnSync()
        try await phone.sync.enableEncryption(password: "correct horse")
        let note = try await phone.notes.create(title: "From phone", bodyHTML: "", folderID: nil)
        try await phone.sync.sync()

        // The laptop set up encryption before sync, so it has its own salt.
        try await laptop.sync.enableEncryption(password: "correct horse")
        XCTAssertNotEqual(laptop.encryption.storedSalt, phone.encryption.storedSalt)
        _ = try await laptop.notes.create(title: "From laptop", bodyHTML: "", folderID: nil)
        try await laptop.turnOnSync()
        let pushesBefore = server.pushes.count

        do {
            try await laptop.sync.sync()
            XCTFail("expected passwordReentryRequired")
        } catch let error as SyncEncryptionError {
            XCTAssertEqual(error, .passwordReentryRequired)
        }
        XCTAssertTrue(laptop.sync.needsEncryptionPassword)
        XCTAssertEqual(server.pushes.count, pushesBefore, "nothing is uploaded with the wrong key")
        let notYetPulled = try await laptop.notes.fetchByID(note.id)
        XCTAssertNil(notYetPulled)

        try await laptop.sync.enableEncryption(password: "correct horse")
        XCTAssertFalse(laptop.sync.needsEncryptionPassword)
        XCTAssertEqual(laptop.encryption.storedSalt, phone.encryption.storedSalt)
        try await laptop.sync.sync()

        let pulled = try await laptop.notes.fetchByID(note.id)
        XCTAssertEqual(pulled?.title, "From phone")
        try await phone.sync.sync()
        let phoneNotes = try await phone.notes.fetchAll()
        XCTAssertTrue(phoneNotes.contains { $0.title == "From laptop" })
    }

    func testDeviceWithoutKeyDoesNotApplyAnEncryptedAccount() async throws {
        let server = FakeSyncServer()
        let phone = try makeDevice(server)
        let tablet = try makeDevice(server)
        try await phone.turnOnSync()
        try await phone.sync.enableEncryption(password: "correct horse")
        let note = try await phone.notes.create(title: "Private", bodyHTML: "", folderID: nil)
        try await phone.sync.sync()
        try await tablet.turnOnSync()

        do {
            try await tablet.sync.sync()
            XCTFail("expected encryptionRequired")
        } catch let error as SyncEncryptionError {
            XCTAssertEqual(error, .encryptionRequired)
        }
        let tabletNotes = try await tablet.notes.fetchAll()
        XCTAssertTrue(tabletNotes.isEmpty, "ciphertext isn't stored as note text")

        try await tablet.sync.enableEncryption(password: "correct horse")
        try await tablet.sync.sync()
        let pulled = try await tablet.notes.fetchByID(note.id)
        XCTAssertEqual(pulled?.title, "Private")
    }

    func testEnablingRepairsNotesStoredAsCiphertext() async throws {
        let server = FakeSyncServer()
        let phone = try makeDevice(server)
        let tablet = try makeDevice(server)
        try await phone.turnOnSync()
        try await tablet.turnOnSync()
        try await phone.sync.enableEncryption(password: "correct horse")
        try await tablet.sync.enableEncryption(password: "correct horse")
        try await tablet.sync.sync()
        tablet.sync.disableEncryption()

        // With encryption off, the tablet stores the phone's ciphertext as it comes.
        let note = try await phone.notes.create(title: "Phone title", bodyHTML: "Phone body", folderID: nil)
        try await phone.sync.sync()
        try await tablet.sync.sync()
        let scrambled = try await tablet.notes.fetchByID(note.id)
        XCTAssertNotEqual(scrambled?.title, "Phone title")

        try await tablet.sync.enableEncryption(password: "correct horse")
        let repaired = try await tablet.notes.fetchByID(note.id)
        XCTAssertEqual(repaired?.title, "Phone title")
        XCTAssertEqual(repaired?.bodyHTML, "Phone body")

        try await tablet.sync.sync()
        let uploaded = try XCTUnwrap(server.notes[note.id]?.value)
        XCTAssertEqual(try phone.encryption.decrypt(uploaded.title), "Phone title", "not encrypted twice")
    }

    func testSyncSettingsComeBackAfterARestart() async throws {
        let server = FakeSyncServer()
        let device = try makeDevice(server)
        try await device.sync.configure(serverURL: URL(string: "https://sync.example.com")!, authToken: "token")
        try await device.sync.setEnabled(true)

        // A new SyncManager on the same database, as after relaunching the app.
        let relaunched = SyncManager(db: device.db, noteRepo: device.notes, taskRepo: device.tasks,
                                     encryptionService: device.encryption, httpClient: server)
        XCTAssertFalse(relaunched.isEnabled)
        relaunched.restoreSavedSettings()
        XCTAssertTrue(relaunched.isEnabled)
        try await relaunched.setEnabled(false)
    }
}
