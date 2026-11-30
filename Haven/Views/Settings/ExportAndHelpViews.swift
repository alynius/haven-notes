import SwiftUI
import UniformTypeIdentifiers

/// State for "Export All Notes". The row button starts the export; the save sheet is attached at the
/// screen level with `.notesExportSheet(_:)`, because `.fileExporter` inside a List row doesn't present.
@MainActor
final class NotesExportState: ObservableObject {
    @Published var document: NotesArchiveDocument?
    @Published var showSaveSheet = false
    @Published var isWorking = false
    @Published var lastResult: String?
    @Published var errorMessage: String?
    private(set) var fileName = NoteExporter.archiveName()

    func export(using exporter: NoteExporter) async {
        isWorking = true
        defer { isWorking = false }
        do {
            let archive = try await exporter.exportArchive()
            fileName = NoteExporter.archiveName()
            document = NotesArchiveDocument(data: archive.data)
            showSaveSheet = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func finished(_ result: Result<URL, Error>) {
        switch result {
        case .success:
            lastResult = "Exported \(fileName).zip"
        case .failure(let error):
            errorMessage = error.localizedDescription
        }
        document = nil
    }
}

/// The "Export All Notes" row, in iOS Settings and the Mac Settings window.
struct ExportNotesButton: View {
    let exporter: NoteExporter
    @ObservedObject var state: NotesExportState

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Button {
                Task { await state.export(using: exporter) }
            } label: {
                HStack {
                    Label("Export All Notes", systemImage: "square.and.arrow.up")
                        .font(.havenBody)
                        .foregroundColor(Color.havenTextPrimary)
                    Spacer()
                    if state.isWorking {
                        ProgressView()
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(state.isWorking)
            .accessibilityIdentifier("settings_button_exportNotes")
            .accessibilityHint("Saves every note as a Markdown file, in a ZIP")

            if let lastResult = state.lastResult {
                Text(lastResult)
                    .font(.caption2)
                    .foregroundColor(Color.havenTextSecondary)
            }
        }
    }
}

extension View {
    /// The save sheet (Save to Files on iOS, a save panel on macOS) and the error alert for an export.
    func notesExportSheet(_ state: NotesExportState) -> some View {
        modifier(NotesExportSheet(state: state))
    }
}

private struct NotesExportSheet: ViewModifier {
    @ObservedObject var state: NotesExportState

    func body(content: Content) -> some View {
        content
            .fileExporter(
                isPresented: $state.showSaveSheet,
                document: state.document,
                contentType: .zip,
                defaultFilename: state.fileName
            ) { result in
                state.finished(result)
            }
            .alert("Export failed", isPresented: Binding(
                get: { state.errorMessage != nil },
                set: { if !$0 { state.errorMessage = nil } }
            )) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(state.errorMessage ?? "")
            }
    }
}

/// Help, feedback, rating and privacy links. Each opens outside the app (Safari, Mail, the App Store).
struct HelpLinksSection: View {
    var body: some View {
        Section {
            linkRow("Help & FAQ", systemImage: "questionmark.circle", url: HavenLinks.helpPage,
                    id: "settings_link_help")
            linkRow("Send Feedback", systemImage: "envelope",
                    url: HavenLinks.feedbackMail(appVersion: HavenLinks.currentAppVersion,
                                                 build: HavenLinks.currentBuild,
                                                 system: HavenLinks.currentSystem),
                    id: "settings_link_feedback")
            linkRow("Rate Haven", systemImage: "star", url: HavenLinks.writeReview,
                    id: "settings_link_rate")
            linkRow("Privacy Policy", systemImage: "hand.raised", url: HavenLinks.privacyPage,
                    id: "settings_link_privacy")
        } header: {
            Text("Help")
                .foregroundColor(Color.havenTextSecondary)
        } footer: {
            Text("Feedback opens a mail to \(HavenLinks.supportEmail) with your Haven version filled in.")
                .font(.caption2)
                .foregroundColor(Color.havenTextSecondary)
        }
    }

    private func linkRow(_ title: String, systemImage: String, url: URL, id: String) -> some View {
        Link(destination: url) {
            HStack {
                Label(title, systemImage: systemImage)
                    .font(.havenBody)
                    .foregroundColor(Color.havenTextPrimary)
                Spacer()
                Image(systemName: "arrow.up.right")
                    .font(.caption)
                    .foregroundColor(Color.havenTextSecondary)
                    .accessibilityHidden(true)
            }
        }
        .accessibilityIdentifier(id)
    }
}
