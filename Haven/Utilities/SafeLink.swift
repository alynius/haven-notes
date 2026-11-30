import Foundation

/// Which links in a note Haven will open, and how a fetched page title is made safe to put in one.
///
/// Notes can arrive from a sync server, a Notion import or a paste, so a link's visible text can hide
/// any URL. Only web and mail links open; `file:`, `smb:`, `shortcuts:` and other schemes stay plain text.
enum SafeLink {
    static let allowedSchemes: Set<String> = ["http", "https", "mailto"]

    static func isAllowed(_ url: URL) -> Bool {
        guard let scheme = url.scheme?.lowercased() else { return false }
        return allowedSchemes.contains(scheme)
    }

    /// A page title as plain link text: no brackets or parentheses that could close the Markdown link
    /// early and start another, no line breaks, single spaces.
    static func cleanTitle(_ raw: String) -> String {
        let removed = CharacterSet(charactersIn: "[]()").union(.newlines).union(.controlCharacters)
        let scalars = raw.unicodeScalars.map { removed.contains($0) ? " " : Character($0) }
        return String(scalars)
            .split(whereSeparator: { $0 == " " })
            .joined(separator: " ")
    }
}
