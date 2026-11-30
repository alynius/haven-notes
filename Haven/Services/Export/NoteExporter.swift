import Foundation
import SwiftUI
import UniformTypeIdentifiers

/// One file in an export: a path inside the export folder and its text.
struct ExportFile: Equatable {
    let path: String
    let contents: String
}

/// Turns notes into Markdown files, one per note, in a folder per Haven folder.
///
/// Pure: no database and no disk, so it is unit-tested on its own. Each file starts with YAML front
/// matter (title, dates, tags, pinned) that Obsidian, Bear, iA Writer and most Markdown apps read.
/// The note body is written exactly as stored (Haven keeps raw Markdown in `bodyHTML`), so
/// `[[wiki links]]` survive. A note's tasks follow the body as a Markdown task list.
enum NoteExportBuilder {
    static let maxNameLength = 100

    static func files(
        notes: [Note],
        folders: [Folder],
        tagsByNote: [String: [Tag]],
        tasksByNote: [String: [NoteTask]]
    ) -> [ExportFile] {
        let folderNames = uniqueFolderNames(folders)
        var usedPaths = Set<String>()
        var result: [ExportFile] = []

        for note in notes where !note.isDeleted {
            let directory = note.folderID.flatMap { folderNames[$0] }
            let base = safeName(note.title, fallback: "Untitled")
            var name = base
            var counter = 2
            while usedPaths.contains(path(directory, name).lowercased()) {
                name = "\(base) \(counter)"
                counter += 1
            }
            let filePath = path(directory, name)
            usedPaths.insert(filePath.lowercased())

            let tags = (tagsByNote[note.id] ?? []).map(\.name).sorted()
            let tasks = (tasksByNote[note.id] ?? []).sorted { $0.position < $1.position }
            result.append(ExportFile(path: filePath, contents: markdown(for: note, tags: tags, tasks: tasks)))
        }
        return result
    }

    static func markdown(for note: Note, tags: [String], tasks: [NoteTask]) -> String {
        var lines = ["---", "title: \(yamlString(note.title))"]
        lines.append("created: \(iso8601(note.createdAt))")
        lines.append("updated: \(iso8601(note.updatedAt))")
        if !tags.isEmpty {
            lines.append("tags: [\(tags.map(yamlString).joined(separator: ", "))]")
        }
        if note.isPinned {
            lines.append("pinned: true")
        }
        lines.append("---")
        lines.append("")

        var text = lines.joined(separator: "\n") + "\n"
        let body = note.bodyHTML.trimmingCharacters(in: .whitespacesAndNewlines)
        if !body.isEmpty {
            text += body + "\n"
        }
        if !tasks.isEmpty {
            text += (body.isEmpty ? "" : "\n") + "## Tasks\n\n"
            for task in tasks {
                let line = task.text.replacingOccurrences(of: "\n", with: " ")
                text += "- [\(task.isCompleted ? "x" : " ")] \(line)\n"
            }
        }
        return text
    }

    /// A file or folder name that every file system accepts: no path separators or reserved
    /// characters, no leading dot, not empty, at most `maxNameLength` characters.
    static func safeName(_ raw: String, fallback: String) -> String {
        let forbidden = CharacterSet(charactersIn: "/\\:*?\"<>|").union(.controlCharacters).union(.newlines)
        var name = String(raw.unicodeScalars.map { forbidden.contains($0) ? "-" : Character($0) })
        name = name.trimmingCharacters(in: .whitespaces)
        while name.hasPrefix(".") { name.removeFirst() }
        if name.count > maxNameLength {
            name = String(name.prefix(maxNameLength)).trimmingCharacters(in: .whitespaces)
        }
        return name.isEmpty ? fallback : name
    }

    private static func uniqueFolderNames(_ folders: [Folder]) -> [String: String] {
        var used = Set<String>()
        var names: [String: String] = [:]
        for folder in folders.sorted(by: { ($0.position, $0.createdAt) < ($1.position, $1.createdAt) }) {
            let base = safeName(folder.name, fallback: "Folder")
            var name = base
            var counter = 2
            while used.contains(name.lowercased()) {
                name = "\(base) \(counter)"
                counter += 1
            }
            used.insert(name.lowercased())
            names[folder.id] = name
        }
        return names
    }

    private static func path(_ directory: String?, _ name: String) -> String {
        if let directory { return "\(directory)/\(name).md" }
        return "\(name).md"
    }

    private static func yamlString(_ value: String) -> String {
        let escaped = value
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
            .replacingOccurrences(of: "\n", with: " ")
        return "\"\(escaped)\""
    }

    private static func iso8601(_ date: Date) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter.string(from: date)
    }
}

enum NoteExportError: LocalizedError {
    case zipFailed

    var errorDescription: String? {
        switch self {
        case .zipFailed: return "Haven couldn't create the export file. Please try again."
        }
    }
}

/// Reads every note, writes the Markdown files into a temporary folder and zips it.
///
/// The ZIP comes from the system: asking `NSFileCoordinator` to read a folder `.forUploading`
/// hands back a zipped copy, on iOS and macOS alike, so the app keeps zero dependencies.
final class NoteExporter {
    private let noteRepo: NoteRepositoryProtocol
    private let folderRepo: FolderRepositoryProtocol
    private let tagRepo: TagRepositoryProtocol
    private let taskRepo: TaskRepositoryProtocol

    init(noteRepo: NoteRepositoryProtocol, folderRepo: FolderRepositoryProtocol,
         tagRepo: TagRepositoryProtocol, taskRepo: TaskRepositoryProtocol) {
        self.noteRepo = noteRepo
        self.folderRepo = folderRepo
        self.tagRepo = tagRepo
        self.taskRepo = taskRepo
    }

    /// The export's file name without extension, e.g. "Haven Notes 2026-11-30".
    static func archiveName(date: Date = Date()) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return "Haven Notes \(formatter.string(from: date))"
    }

    /// Builds the export and returns the ZIP's bytes and how many notes it holds.
    func exportArchive() async throws -> (data: Data, noteCount: Int) {
        let notes = try await noteRepo.fetchAll()
        let folders = try await folderRepo.fetchAll()
        var tagsByNote: [String: [Tag]] = [:]
        var tasksByNote: [String: [NoteTask]] = [:]
        for note in notes {
            tagsByNote[note.id] = try await tagRepo.fetchTags(for: note.id)
            tasksByNote[note.id] = try await taskRepo.fetchTasks(for: note.id)
        }
        let files = NoteExportBuilder.files(notes: notes, folders: folders,
                                            tagsByNote: tagsByNote, tasksByNote: tasksByNote)
        let name = Self.archiveName()
        let data = try await Task.detached(priority: .userInitiated) {
            try Self.zip(files: files, folderName: name)
        }.value
        return (data, files.count)
    }

    static func zip(files: [ExportFile], folderName: String) throws -> Data {
        let fileManager = FileManager.default
        let workDir = fileManager.temporaryDirectory.appendingPathComponent("export-\(UUID().uuidString)")
        let root = workDir.appendingPathComponent(folderName, isDirectory: true)
        defer { try? fileManager.removeItem(at: workDir) }

        try fileManager.createDirectory(at: root, withIntermediateDirectories: true)
        for file in files {
            let url = root.appendingPathComponent(file.path)
            try fileManager.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try Data(file.contents.utf8).write(to: url, options: .atomic)
        }

        var zipped: Data?
        var copyError: Error?
        var coordinationError: NSError?
        NSFileCoordinator().coordinate(readingItemAt: root, options: .forUploading, error: &coordinationError) { zipURL in
            do { zipped = try Data(contentsOf: zipURL) } catch { copyError = error }
        }
        if let error = coordinationError ?? copyError { throw error }
        guard let zipped else { throw NoteExportError.zipFailed }
        return zipped
    }
}

/// The ZIP handed to `.fileExporter`, which shows Save to Files on iOS and a save panel on macOS.
struct NotesArchiveDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.zip] }
    let data: Data

    init(data: Data) { self.data = data }

    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else {
            throw CocoaError(.fileReadCorruptFile)
        }
        self.data = data
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: data)
    }
}
