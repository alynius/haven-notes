import XCTest
@testable import Haven

final class NoteExportBuilderTests: XCTestCase {
    private let created = Date(timeIntervalSince1970: 1_775_804_400) // 2026-04-10T07:00:00Z
    private let updated = Date(timeIntervalSince1970: 1_780_000_000)

    private func note(_ id: String, _ title: String, body: String = "", folder: String? = nil,
                      pinned: Bool = false, deleted: Bool = false) -> Note {
        Note(id: id, title: title, bodyHTML: body, bodyPlaintext: body, isPinned: pinned,
             isDeleted: deleted, folderID: folder, createdAt: created, updatedAt: updated)
    }

    func testOneFilePerNoteInItsFolder() {
        let folders = [Haven.Folder(id: "f1", name: "Work", position: 0)]
        let files = NoteExportBuilder.files(
            notes: [note("a", "Plan", body: "See [[Ideas]]", folder: "f1"), note("b", "Ideas")],
            folders: folders, tagsByNote: [:], tasksByNote: [:])
        XCTAssertEqual(files.map(\.path), ["Work/Plan.md", "Ideas.md"])
        XCTAssertTrue(files[0].contents.contains("See [[Ideas]]"), "wiki links are kept as written")
    }

    func testFrontMatterHasTitleDatesTagsAndPinned() {
        let text = NoteExportBuilder.markdown(
            for: note("a", "Say \"hi\"", body: "# Body", pinned: true),
            tags: ["zeta", "alpha"].sorted(), tasks: [])
        XCTAssertTrue(text.hasPrefix("---\ntitle: \"Say \\\"hi\\\"\"\n"))
        XCTAssertTrue(text.contains("created: 2026-04-10T07:00:00Z"))
        XCTAssertTrue(text.contains("tags: [\"alpha\", \"zeta\"]"))
        XCTAssertTrue(text.contains("pinned: true"))
        XCTAssertTrue(text.hasSuffix("---\n\n# Body\n"))
    }

    func testTasksBecomeATaskList() {
        let tasks = [NoteTask(noteID: "a", text: "Second", isCompleted: true, position: 1),
                     NoteTask(noteID: "a", text: "First", position: 0)]
        let text = NoteExportBuilder.markdown(for: note("a", "T", body: "Body"), tags: [], tasks: tasks.sorted { $0.position < $1.position })
        XCTAssertTrue(text.hasSuffix("Body\n\n## Tasks\n\n- [ ] First\n- [x] Second\n"))
    }

    func testSameTitlesGetNumbersAndDeletedNotesAreLeftOut() {
        let files = NoteExportBuilder.files(
            notes: [note("a", "Same"), note("b", "same"), note("c", "Gone", deleted: true), note("d", "")],
            folders: [], tagsByNote: [:], tasksByNote: [:])
        XCTAssertEqual(files.map(\.path), ["Same.md", "same 2.md", "Untitled.md"])
    }

    func testNamesAreSafeOnEveryFileSystem() {
        XCTAssertEqual(NoteExportBuilder.safeName("a/b\\c:d*e?f\"g<h>i|j", fallback: "x"), "a-b-c-d-e-f-g-h-i-j")
        XCTAssertEqual(NoteExportBuilder.safeName("..hidden", fallback: "x"), "hidden")
        XCTAssertEqual(NoteExportBuilder.safeName("   ", fallback: "Untitled"), "Untitled")
        XCTAssertEqual(NoteExportBuilder.safeName("line\nbreak", fallback: "x"), "line-break")
        XCTAssertEqual(NoteExportBuilder.safeName(String(repeating: "a", count: 300), fallback: "x").count,
                       NoteExportBuilder.maxNameLength)
    }

    func testZipHoldsTheFiles() throws {
        let data = try NoteExporter.zip(files: [ExportFile(path: "Work/Plan.md", contents: "hello")],
                                        folderName: "Haven Notes 2026-11-30")
        XCTAssertGreaterThan(data.count, 22)
        XCTAssertEqual(Array(data.prefix(4)), [0x50, 0x4B, 0x03, 0x04], "starts with a ZIP local file header")
    }
}
