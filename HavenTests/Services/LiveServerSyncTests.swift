import XCTest
@testable import Haven

/// Two devices syncing through a real haven-sync-server. Skipped unless these are
/// set (prefix them with TEST_RUNNER_ when passing them to xcodebuild):
///   HAVEN_LIVE_SYNC_URL          e.g. http://127.0.0.1:3999
///   HAVEN_LIVE_SYNC_TOKEN_A/_B   two device tokens for one new, empty account
@MainActor
final class LiveServerSyncTests: XCTestCase {

    func testTwoDevicesSyncEncryptedThroughTheRealServer() async throws {
        let env = ProcessInfo.processInfo.environment
        guard let urlString = env["HAVEN_LIVE_SYNC_URL"], let url = URL(string: urlString),
              let tokenA = env["HAVEN_LIVE_SYNC_TOKEN_A"], let tokenB = env["HAVEN_LIVE_SYNC_TOKEN_B"] else {
            throw XCTSkip("Set HAVEN_LIVE_SYNC_URL and HAVEN_LIVE_SYNC_TOKEN_A/_B to run against a real server")
        }
        let phone = try makeDevice(SyncHTTPClient(keychainAccount: "live-test-phone"))
        let laptop = try makeDevice(SyncHTTPClient(keychainAccount: "live-test-laptop"))
        try await phone.turnOnSync()
        try await phone.sync.configure(serverURL: url, authToken: tokenA)
        try await laptop.turnOnSync()
        try await laptop.sync.configure(serverURL: url, authToken: tokenB)

        // A note synced before anyone turned encryption on.
        let early = try await laptop.notes.create(title: "Before encryption", bodyHTML: "plain", folderID: nil)
        try await laptop.sync.sync()
        var raw = try await rawPull(url, token: tokenA)
        XCTAssertEqual(raw.note(early.id)?["title"] as? String, "Before encryption")

        // The phone turns encryption on: it pulls first, then publishes the salt.
        try await phone.sync.enableEncryption(password: "live test password")
        let folder = try await phone.folders.create(name: "Phone only folder")
        let note = try await phone.notes.create(title: "Phone note", bodyHTML: "secret body", folderID: folder.id)
        let task = try await phone.tasks.create(noteID: note.id, text: "secret task", position: 0)
        try await phone.sync.sync()

        raw = try await rawPull(url, token: tokenA)
        let params = try XCTUnwrap(raw.note(E2EParams.noteID))
        XCTAssertTrue((params["title"] as? String)?.hasPrefix("v1:") ?? false)
        let earlyTitle = try XCTUnwrap(raw.note(early.id)?["title"] as? String)
        XCTAssertEqual(try phone.encryption.decrypt(earlyTitle), "Before encryption", "re-uploaded as ciphertext")
        let noteTitle = try XCTUnwrap(raw.note(note.id)?["title"] as? String)
        XCTAssertEqual(try phone.encryption.decrypt(noteTitle), "Phone note")
        let taskText = try XCTUnwrap(raw.task(task.id)?["text"] as? String)
        XCTAssertEqual(try phone.encryption.decrypt(taskText), "secret task")

        // Wrong password on the laptop: refused, nothing changes.
        do {
            try await laptop.sync.enableEncryption(password: "not the password")
            XCTFail("expected wrongPassword")
        } catch let error as SyncEncryptionError {
            XCTAssertEqual(error, .wrongPassword)
        }
        XCTAssertFalse(laptop.encryption.hasKey)

        // Right password: same salt, and the laptop reads the phone's note and task.
        try await laptop.sync.enableEncryption(password: "live test password")
        XCTAssertEqual(laptop.encryption.storedSalt, phone.encryption.storedSalt)
        try await laptop.sync.sync()
        let pulledNote = try await laptop.notes.fetchByID(note.id)
        XCTAssertEqual(pulledNote?.title, "Phone note")
        XCTAssertEqual(pulledNote?.bodyHTML, "secret body")
        XCTAssertNil(pulledNote?.folderID, "unknown folder falls back to none")
        let pulledTask = try await laptop.tasks.fetchByID(task.id)
        XCTAssertEqual(pulledTask?.text, "secret task")
        let laptopParams = try await laptop.notes.fetchByID(E2EParams.noteID)
        XCTAssertNil(laptopParams)
        XCTAssertEqual(laptop.sync.skippedItemCount, 0)

        // Let both settle, then a further round uploads nothing.
        try await phone.sync.sync()
        try await laptop.sync.sync()
        let cursor = try await rawPull(url, token: tokenA).serverTimestamp
        try await phone.sync.sync()
        try await laptop.sync.sync()
        let changes = try await rawPull(url, token: tokenA, since: cursor)
        XCTAssertEqual(changes.notes.count, 0, "pulled notes are not uploaded again")
        XCTAssertEqual(changes.tasks.count, 0)
        let phoneUnsynced = try await phone.unsyncedCount()
        let laptopUnsynced = try await laptop.unsyncedCount()
        XCTAssertEqual(phoneUnsynced, 0)
        XCTAssertEqual(laptopUnsynced, 0)
    }

    private struct RawPull {
        let notes: [[String: Any]]
        let tasks: [[String: Any]]
        let serverTimestamp: String

        func note(_ id: String) -> [String: Any]? { notes.first { $0["id"] as? String == id } }
        func task(_ id: String) -> [String: Any]? { tasks.first { $0["id"] as? String == id } }
    }

    /// What the server stores, read without the app's decoding.
    private func rawPull(_ url: URL, token: String, since: String? = nil) async throws -> RawPull {
        var components = try XCTUnwrap(URLComponents(url: url.appendingPathComponent("sync/pull"), resolvingAgainstBaseURL: false))
        if let since { components.queryItems = [URLQueryItem(name: "since", value: since)] }
        var request = URLRequest(url: try XCTUnwrap(components.url))
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        let (data, _) = try await URLSession.shared.data(for: request)
        let json = try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? [String: Any])
        return RawPull(
            notes: json["notes"] as? [[String: Any]] ?? [],
            tasks: json["tasks"] as? [[String: Any]] ?? [],
            serverTimestamp: try XCTUnwrap(json["serverTimestamp"] as? String)
        )
    }
}
