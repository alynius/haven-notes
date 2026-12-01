import SwiftUI

/// The first run: one welcome screen, then straight into the welcome note.
///
/// Replaced six slides and a paywall on 30 Nov 2026 (research/2026-11-30-onboarding-screenshots.md §7.2):
/// the best-reviewed notes apps open into writing and teach with a welcome note, and Haven Pro is
/// offered where it's needed (Sync and Encryption), not before the first word.
struct OnboardingView: View {
    @Binding var hasCompletedOnboarding: Bool
    @EnvironmentObject var container: DependencyContainer
    @State private var appeared = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var deviceName: String {
        #if os(macOS)
        return "this Mac"
        #else
        return UIDevice.current.userInterfaceIdiom == .pad ? "this iPad" : "this iPhone"
        #endif
    }

    var body: some View {
        ZStack {
            Color.havenBackground
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer(minLength: 40)

                VStack(spacing: 20) {
                    Text("Haven")
                        .font(.system(.largeTitle, design: .serif).weight(.bold))
                        .foregroundColor(Color.havenPrimary)
                        .accessibilityAddTraits(.isHeader)

                    Text("No AI. No bloat. Just notes.")
                        .font(.system(.title2, design: .serif).weight(.semibold))
                        .foregroundColor(Color.havenTextPrimary)
                        .multilineTextAlignment(.center)
                }

                VStack(alignment: .leading, spacing: 14) {
                    promise("person.crop.circle.badge.xmark", "No account.")
                    promise("iphone", "Your notes stay on \(deviceName).")
                    promise("eye.slash", "Nothing is collected.")
                }
                .padding(.top, 36)

                Spacer(minLength: 40)

                Button {
                    completeOnboarding()
                } label: {
                    Text("Start writing")
                        .font(.havenBody.weight(.semibold))
                        .foregroundColor(Color.havenOnPrimary)
                        .frame(maxWidth: .infinity, minHeight: 52)
                        .background(Color.havenPrimary)
                        .clipShape(.rect(cornerRadius: 14))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("onboarding_button_startWriting")
                .padding(.bottom, 24)
            }
            .padding(.horizontal, 32)
            .frame(maxWidth: 480)
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared || reduceMotion ? 0 : 12)
        }
        .onAppear {
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.4)) {
                appeared = true
            }
        }
    }

    private func promise(_ icon: String, _ text: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.body.weight(.medium))
                .foregroundColor(Color.havenPrimary)
                .frame(width: 28)
                .accessibilityHidden(true)
            Text(text)
                .font(.havenBody)
                .foregroundColor(Color.havenTextPrimary)
        }
    }

    private func completeOnboarding() {
        #if os(iOS)
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        #endif
        UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
        // HavenApp seeds the welcome notes and opens the first one when this flips.
        withAnimation(reduceMotion ? nil : .spring(response: 0.4, dampingFraction: 0.8)) {
            hasCompletedOnboarding = true
        }
    }
}
