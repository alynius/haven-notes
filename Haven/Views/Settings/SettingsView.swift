import SwiftUI

struct SettingsView: View {
    @StateObject var viewModel: SettingsViewModel
    @Environment(AppState.self) var appState
    @EnvironmentObject var container: DependencyContainer
    @State private var showNotionImport = false
    @StateObject private var exportState = NotesExportState()
    @State private var lockEnabled = false

    private var biometricIconName: String {
        switch container.biometricService.availableBiometric {
        case .faceID: return "faceid"
        case .touchID: return "touchid"
        case .none: return "lock"
        }
    }

    private var biometricLabel: String {
        switch container.biometricService.availableBiometric {
        case .faceID: return "Face ID Lock"
        case .touchID: return "Touch ID Lock"
        case .none: return "Lock"
        }
    }

    var body: some View {
        ZStack {
            Color.havenBackground
                .ignoresSafeArea()

            List {
                // App info section
                Section {
                    HStack {
                        Text("Notes")
                            .font(.havenBody)
                            .foregroundColor(Color.havenTextPrimary)
                        Spacer()
                        Text("\(viewModel.noteCount)")
                            .font(.havenBody)
                            .foregroundColor(Color.havenTextSecondary)
                    }
                    ExportNotesButton(exporter: container.noteExporter, state: exportState)
                } header: {
                    Text("Library")
                        .foregroundColor(Color.havenTextSecondary)
                } footer: {
                    Text("Export saves every note as a Markdown file in a ZIP, with folders, tags and tasks kept.")
                        .font(.caption2)
                        .foregroundColor(Color.havenTextSecondary)
                }
                .listRowBackground(Color.havenSurface)

                // Security section — hidden when no biometric hardware is available
                if container.biometricService.availableBiometric != .none {
                    Section {
                        Toggle(isOn: Binding(
                            get: { lockEnabled },
                            set: { setLock($0) }
                        )) {
                            HStack {
                                Image(systemName: biometricIconName)
                                    .foregroundColor(Color.havenAccent)
                                Text(biometricLabel)
                                    .font(.havenBody)
                            }
                        }
                        .tint(Color.havenAccent)
                        .accessibilityIdentifier("settings_toggle_faceId")
                    } header: {
                        Text("Security")
                            .foregroundColor(Color.havenTextSecondary)
                    } footer: {
                        Text("Require authentication to open Haven.")
                            .font(.caption2)
                            .foregroundColor(Color.havenTextSecondary)
                    }
                    .listRowBackground(Color.havenSurface)
                }

                // Appearance section
                Section {
                    Picker("Theme", selection: $viewModel.themeMode) {
                        Text("System").tag("system")
                        Text("Light").tag("light")
                        Text("Dark").tag("dark")
                    }
                    .font(.havenBody)
                    .foregroundColor(Color.havenTextPrimary)
                    .accessibilityIdentifier("settings_picker_theme")
                    .onChange(of: viewModel.themeMode) { _, newValue in
                        viewModel.setThemeMode(newValue)
                        appState.applyTheme(newValue)
                    }
                } header: {
                    Text("Appearance")
                        .foregroundColor(Color.havenTextSecondary)
                }
                .listRowBackground(Color.havenSurface)

                // Import section
                Section {
                    Button {
                        showNotionImport = true
                    } label: {
                        HStack {
                            Label("Import from Notion", systemImage: "square.and.arrow.down")
                                .font(.havenBody)
                                .foregroundColor(Color.havenTextPrimary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(Color.havenTextSecondary)
                        }
                    }
                    .accessibilityIdentifier("settings_button_importNotion")
                } header: {
                    Text("Import")
                        .foregroundColor(Color.havenTextSecondary)
                }
                .listRowBackground(Color.havenSurface)

                // Sync section
                Section {
                    NavigationLink(value: Route.syncSettings) {
                        Text("Sync Settings")
                            .font(.havenBody)
                    }
                    .accessibilityIdentifier("settings_navLink_sync")

                    NavigationLink(value: Route.encryption) {
                        HStack {
                            Text("Encryption")
                                .font(.havenBody)
                            Spacer()
                            Text(container.encryptionService.hasKey ? "On" : "Off")
                                .font(.havenCaption)
                                .foregroundColor(container.encryptionService.hasKey ? Color.havenAccent : Color.havenTextSecondary)
                        }
                    }
                    .accessibilityIdentifier("settings_navLink_encryption")
                } header: {
                    Text("Sync")
                        .foregroundColor(Color.havenTextSecondary)
                }
                .listRowBackground(Color.havenSurface)

                // Subscription section
                Section {
                    NavigationLink(value: Route.subscription) {
                        Text("Haven Pro")
                            .font(.havenBody)
                    }
                    .accessibilityIdentifier("settings_navLink_subscription")
                } header: {
                    Text("Subscription")
                        .foregroundColor(Color.havenTextSecondary)
                }
                .listRowBackground(Color.havenSurface)

                HelpLinksSection()
                    .listRowBackground(Color.havenSurface)

                // About section
                Section {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Haven")
                            .font(.havenBody.weight(.medium))
                            .foregroundColor(Color.havenTextPrimary)
                        Text("Fast. Private. Solid.")
                            .font(.havenCaption)
                            .foregroundColor(Color.havenTextSecondary)
                        Text("Your notes stay on your device.")
                            .font(.havenCaption)
                            .foregroundColor(Color.havenTextSecondary)
                        if let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String,
                           let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String {
                            Text("Version \(version) (\(build))")
                                .font(.caption2)
                                .foregroundColor(Color.havenTextSecondary)
                                .padding(.top, 2)
                        }
                    }
                    .padding(.vertical, 4)
                } header: {
                    Text("About")
                        .foregroundColor(Color.havenTextSecondary)
                }
                .listRowBackground(Color.havenSurface)
            }
            #if os(iOS)
            .listStyle(.insetGrouped)
            #endif
            .scrollContentBackground(.hidden)
        }
        .navigationTitle("Settings")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .notesExportSheet(exportState)
        .sheet(isPresented: $showNotionImport) {
            NotionImportView(importer: container.notionImporter)
        }
        .task {
            lockEnabled = container.biometricService.isEnabled
            await viewModel.load()
        }
    }

    /// Turning the lock on is immediate. Turning it off needs Face ID, Touch ID or the passcode first,
    /// so someone holding an unlocked phone can't switch it off.
    private func setLock(_ on: Bool) {
        if on {
            container.biometricService.isEnabled = true
            lockEnabled = true
        } else {
            Task {
                let ok = await container.biometricService.authenticate()
                await MainActor.run {
                    if ok { container.biometricService.isEnabled = false }
                    lockEnabled = container.biometricService.isEnabled
                }
            }
        }
    }
}
