import SwiftUI

struct EncryptionSettingsView: View {
    @EnvironmentObject var container: DependencyContainer
    @Environment(ToastManager.self) var toastManager
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var hasAcknowledged = false
    @State private var isEnabled = false
    @State private var isSettingUp = false
    @State private var showDisableConfirm = false
    @State private var setupErrorMessage: String?
    /// The sync server's encryption key differs from this device's: ask for the password again.
    @State private var needsPassword = false

    private var passwordIsLongEnough: Bool { password.count >= 8 }
    private var passwordsMatch: Bool { !confirmPassword.isEmpty && password == confirmPassword }
    private var canEnable: Bool { passwordIsLongEnough && passwordsMatch && (hasAcknowledged || needsPassword) }

    var body: some View {
        ZStack {
            Color.havenBackground
                .ignoresSafeArea()

            if case .free = container.subscriptionManager.entitlement {
                proUpgradePrompt
            } else {
            List {
                // Status section
                Section {
                    HStack {
                        Image(systemName: isEnabled ? "lock.fill" : "lock.open")
                            .foregroundColor(isEnabled ? Color.havenAccent : Color.havenTextSecondary)
                        Text(isEnabled ? "Encryption is ON" : "Encryption is OFF")
                            .font(.havenBody)
                            .foregroundColor(Color.havenTextPrimary)
                        Spacer()
                        if isEnabled {
                            Text("AES-256")
                                .font(.havenCaption)
                                .foregroundColor(Color.havenAccent)
                        }
                    }
                } header: {
                    Text("Status")
                } footer: {
                    Text(isEnabled
                         ? "Your notes are encrypted before leaving your device. Not even Haven's server can read them."
                         : "Enable encryption to protect your synced notes with a password. Notes are encrypted on your device before being sent to the server.")
                        .font(.caption2)
                }
                .listRowBackground(Color.havenSurface)

                if needsPassword {
                    Section {
                        VStack(alignment: .leading, spacing: Spacing.sm) {
                            HStack(spacing: Spacing.sm) {
                                Image(systemName: "key.fill")
                                    .font(.title3)
                                    .foregroundColor(.orange)
                                Text("Re-enter your encryption password")
                                    .font(.havenBody.weight(.semibold))
                                    .foregroundColor(Color.havenTextPrimary)
                            }
                            Text("Your other devices use a different encryption key, so sync is paused. Enter the encryption password you use on them.")
                                .font(.havenCaption)
                                .foregroundColor(Color.havenTextPrimary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(.vertical, 4)
                    }
                    .listRowBackground(Color.havenSurface)
                } else if !isEnabled {
                    // Prominent data-loss callout — placed before the form so it can't be missed.
                    Section {
                        VStack(alignment: .leading, spacing: Spacing.sm) {
                            HStack(spacing: Spacing.sm) {
                                Image(systemName: "exclamationmark.triangle.fill")
                                    .font(.title3)
                                    .foregroundColor(.orange)
                                Text("Choose your password carefully")
                                    .font(.havenBody.weight(.semibold))
                                    .foregroundColor(Color.havenTextPrimary)
                            }
                            Text("If you forget this password, your encrypted notes cannot be recovered. There is no password reset.")
                                .font(.havenCaption)
                                .foregroundColor(Color.havenTextPrimary)
                                .fixedSize(horizontal: false, vertical: true)
                            Text("We recommend storing it in a password manager.")
                                .font(.havenCaption)
                                .foregroundColor(Color.havenTextSecondary)
                        }
                        .padding(.vertical, 4)
                    }
                    .listRowBackground(Color.havenSurface)
                }

                if !isEnabled || needsPassword {
                    // Setup section
                    Section {
                        VStack(alignment: .leading, spacing: 4) {
                            SecureField("Encryption password", text: $password)
                                .font(.havenBody)
                                .textContentType(.newPassword)
                                .accessibilityIdentifier("encryption_secureField_password")

                            passwordLengthIndicator
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            SecureField("Confirm password", text: $confirmPassword)
                                .font(.havenBody)
                                .textContentType(.newPassword)
                                .accessibilityIdentifier("encryption_secureField_confirmPassword")

                            passwordMatchIndicator
                        }

                        if !needsPassword {
                            Toggle(isOn: $hasAcknowledged) {
                                Text("I understand my password cannot be recovered.")
                                    .font(.havenCaption)
                                    .foregroundColor(Color.havenTextPrimary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .tint(Color.havenAccent)
                            .accessibilityIdentifier("encryption_toggle_acknowledge")
                        }

                        Button {
                            setupEncryption()
                        } label: {
                            HStack {
                                Text(needsPassword ? "Use This Password" : "Enable Encryption")
                                    .font(.havenBody.weight(.semibold))
                                Spacer()
                                if isSettingUp {
                                    ProgressView()
                                }
                            }
                        }
                        .disabled(!canEnable || isSettingUp)
                        .accessibilityHint("Sets up end-to-end encryption for your notes")
                        .accessibilityIdentifier("encryption_button_enable")
                    } header: {
                        Text(needsPassword ? "Password" : "Set Up")
                    }
                    .listRowBackground(Color.havenSurface)
                }

                if isEnabled {
                    // Disable section
                    Section {
                        Button(role: .destructive) {
                            showDisableConfirm = true
                        } label: {
                            Text("Disable Encryption")
                                .font(.havenBody)
                        }
                        .accessibilityHint("Removes end-to-end encryption from your notes")
                        .accessibilityIdentifier("encryption_button_disable")
                    } header: {
                        Text("Manage")
                    } footer: {
                        Text("Disabling encryption removes the encryption key from this device, and future syncs from it are unencrypted. Turn it back on with the same password to read your encrypted notes here again.")
                            .font(.caption2)
                    }
                    .listRowBackground(Color.havenSurface)
                }
            }
            #if os(iOS)
            .listStyle(.insetGrouped)
            #endif
            .scrollContentBackground(.hidden)
            } // end else (Pro)
        }
        .navigationTitle("Encryption")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .task {
            isEnabled = container.encryptionService.hasKey
            needsPassword = container.syncManager.needsEncryptionPassword
        }
        .confirmationDialog("Disable Encryption?", isPresented: $showDisableConfirm, titleVisibility: .visible) {
            Button("Disable", role: .destructive) {
                container.syncManager.disableEncryption()
                isEnabled = false
                needsPassword = false
                toastManager.showSuccess("Encryption disabled")
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Future syncs will be unencrypted: notes you change on this device will be uploaded to your sync server as plain text. Your encryption key will be deleted from this device. Notes already on the server stay encrypted; turn encryption back on with the same password to read them here.")
        }
        .alert("Couldn't enable encryption", isPresented: Binding(
            get: { setupErrorMessage != nil },
            set: { if !$0 { setupErrorMessage = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(setupErrorMessage ?? "An error occurred during setup.")
        }
    }

    @ViewBuilder
    private var passwordLengthIndicator: some View {
        if password.isEmpty {
            Text("At least 8 characters.")
                .font(.caption2)
                .foregroundColor(Color.havenTextSecondary)
        } else if passwordIsLongEnough {
            HStack(spacing: 4) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.caption2)
                Text("8 or more characters")
                    .font(.caption2)
            }
            .foregroundColor(Color.havenAccent)
        } else {
            HStack(spacing: 4) {
                Image(systemName: "circle")
                    .font(.caption2)
                Text("\(password.count) of 8 characters")
                    .font(.caption2)
            }
            .foregroundColor(Color.havenTextSecondary)
        }
    }

    @ViewBuilder
    private var passwordMatchIndicator: some View {
        if confirmPassword.isEmpty {
            Color.clear.frame(height: 0)
        } else if passwordsMatch {
            HStack(spacing: 4) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.caption2)
                Text("Passwords match")
                    .font(.caption2)
            }
            .foregroundColor(Color.havenAccent)
        } else {
            HStack(spacing: 4) {
                Image(systemName: "xmark.circle.fill")
                    .font(.caption2)
                Text("Passwords don't match")
                    .font(.caption2)
            }
            .foregroundStyle(.red)
        }
    }

    @ViewBuilder
    private var proUpgradePrompt: some View {
        VStack(spacing: 20) {
            Image(systemName: "lock.fill")
                .font(.system(size: 44))
                .foregroundColor(Color.havenAccent)
            Text("Haven Pro Required")
                .font(.havenHeadline)
                .foregroundColor(Color.havenTextPrimary)
            Text("Upgrade to Haven Pro to unlock encryption.")
                .font(.havenBody)
                .foregroundColor(Color.havenTextSecondary)
                .multilineTextAlignment(.center)
            NavigationLink(value: Route.subscription) {
                Text("Upgrade to Pro")
                    .font(.havenBody.weight(.semibold))
                    .foregroundColor(Color.havenOnAccent)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(Color.havenAccent)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding(32)
    }

    private func setupEncryption() {
        // Button is gated on canEnable, so we shouldn't reach here invalid — but defend anyway.
        guard canEnable else { return }

        isSettingUp = true

        // With sync set up, this checks the password against the salt and key check
        // stored on the server before anything changes. PBKDF2 runs off the main actor.
        let pw = password
        let syncManager = container.syncManager

        Task {
            do {
                try await syncManager.enableEncryption(password: pw)
                isSettingUp = false
                isEnabled = true
                needsPassword = false
                password = ""
                confirmPassword = ""
                hasAcknowledged = false
                toastManager.showSuccess("Encryption enabled")
                // Upload everything now so the server's copies become ciphertext.
                try? await syncManager.sync()
            } catch {
                isSettingUp = false
                setupErrorMessage = error.localizedDescription
            }
        }
    }
}
