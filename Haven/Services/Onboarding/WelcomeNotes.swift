import Foundation

/// The two notes a new install starts with: a short, hands-on tour (bold, a heading, a task to tick,
/// a [[link]]) and the note it links to, which links back, so backlinks and the graph have
/// something to show on day one. Created once, only on an empty library.
enum WelcomeNotes {
    static let welcomeTitle = "Welcome to Haven"
    static let linksTitle = "How links work"
    static let taskText = "Tick this box when you've read this note"

    static let welcomeBody = """
    Haven is for your notes and nothing else. **No AI, no account, nothing collected.**

    ## Try it here
    - Put **two stars** around a word to make it bold.
    - Start a line with # to make a heading.
    - Tick the task below this note.
    - Open [[\(linksTitle)]] to follow a link.

    Coming from Notion? Settings › Import.
    Want a lock? Turn on Face ID in Settings.

    Your notes stay on this device. Settings › Library › Export All Notes saves them as Markdown any time.
    """

    static let linksBody = """
    Type two opening square brackets and the start of a title to link to another note. This note links back to [[\(welcomeTitle)]].

    Each note lists its backlinks: the notes that point to it. Open the graph from the note list to see every link at once.
    """

    /// Creates both notes and the task, and returns the welcome note's id.
    static func create(noteRepo: NoteRepository, taskRepo: TaskRepository) async throws -> String {
        let welcome = try await noteRepo.create(title: welcomeTitle, bodyHTML: welcomeBody, folderID: nil)
        let links = try await noteRepo.create(title: linksTitle, bodyHTML: linksBody, folderID: nil)
        try await noteRepo.rebuildLinks(for: welcome.id, bodyHTML: welcome.bodyHTML)
        try await noteRepo.rebuildLinks(for: links.id, bodyHTML: links.bodyHTML)
        _ = try await taskRepo.create(noteID: welcome.id, text: taskText, position: 0)
        return welcome.id
    }
}
