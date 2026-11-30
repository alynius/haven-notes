import XCTest
@testable import Haven

@MainActor
final class WelcomeNotesTests: XCTestCase {
    func testTheTwoNotesLinkEachOtherAndShowAsBacklinks() async throws {
        let device = try makeDevice(FakeSyncServer())
        let welcomeID = try await WelcomeNotes.create(noteRepo: device.notes, taskRepo: device.tasks)

        let all = try await device.notes.fetchAll()
        XCTAssertEqual(Set(all.map(\.title)), [WelcomeNotes.welcomeTitle, WelcomeNotes.linksTitle])
        let linksNote = try XCTUnwrap(all.first { $0.title == WelcomeNotes.linksTitle })

        let backlinksToLinksNote = try await device.notes.fetchBacklinks(for: linksNote.id)
        XCTAssertEqual(backlinksToLinksNote.map(\.id), [welcomeID])
        let backlinksToWelcome = try await device.notes.fetchBacklinks(for: welcomeID)
        XCTAssertEqual(backlinksToWelcome.map(\.id), [linksNote.id])

        let tasks = try await device.tasks.fetchTasks(for: welcomeID)
        XCTAssertEqual(tasks.map(\.text), [WelcomeNotes.taskText])
    }

    func testTheWelcomeNoteMakesNoClaimsAboutPro() {
        for body in [WelcomeNotes.welcomeBody, WelcomeNotes.linksBody] {
            XCTAssertNil(body.range(of: #"\bPro\b"#, options: .regularExpression), "Pro stays out of the first run until the sync server is public")
            XCTAssertFalse(body.localizedCaseInsensitiveContains("dictation"))
        }
    }

    func testEachNoteHasExactlyOneCleanLink() {
        XCTAssertEqual(WelcomeNotes.welcomeBody.wikiLinkTargets, [WelcomeNotes.linksTitle])
        XCTAssertEqual(WelcomeNotes.linksBody.wikiLinkTargets, [WelcomeNotes.welcomeTitle])
    }
}
