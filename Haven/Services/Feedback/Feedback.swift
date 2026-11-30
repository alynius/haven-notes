import Foundation

/// Where Settings sends people for help, feedback and a rating. ops/support.md lists them.
enum HavenLinks {
    static let supportEmail = "support@havennotes.app"
    static let helpPage = URL(string: "https://havennotes.app/support/")!
    static let privacyPage = URL(string: "https://havennotes.app/privacy/")!
    static let writeReview = URL(string: "https://apps.apple.com/app/id6761369750?action=write-review")!

    /// A mail draft to support with the app version and system filled in, so a bug report
    /// says which build it is about. Nothing is sent until the person presses Send.
    static func feedbackMail(appVersion: String, build: String, system: String) -> URL {
        var components = URLComponents()
        components.scheme = "mailto"
        components.path = supportEmail
        components.queryItems = [
            URLQueryItem(name: "subject", value: "Haven feedback"),
            URLQueryItem(name: "body", value: "\n\n\n---\nHaven \(appVersion) (\(build)), \(system)"),
        ]
        return components.url ?? URL(string: "mailto:\(supportEmail)")!
    }

    static var currentAppVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "?"
    }

    static var currentBuild: String {
        Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "?"
    }

    static var currentSystem: String {
        let version = ProcessInfo.processInfo.operatingSystemVersion
        #if os(macOS)
        let name = "macOS"
        #else
        let name = "iOS"
        #endif
        return "\(name) \(version.majorVersion).\(version.minorVersion).\(version.patchVersion)"
    }
}

/// When Haven asks for an App Store rating.
///
/// Apple shows the system prompt at most three times in 365 days whatever the app asks for, so this
/// only picks the moment: after someone has finished writing several notes over a few days, never
/// during onboarding, and at most once per app version.
enum ReviewPromptPolicy {
    /// Times the person closed a note after typing in it, before the first ask.
    static let minimumEditedNotes = 5
    /// Days since Haven was first opened, before the first ask.
    static let minimumDaysSinceFirstLaunch = 3

    static func shouldAsk(
        editedNotes: Int,
        firstLaunch: Date,
        now: Date,
        lastAskedVersion: String?,
        currentVersion: String
    ) -> Bool {
        guard lastAskedVersion != currentVersion else { return false }
        guard editedNotes >= minimumEditedNotes else { return false }
        let days = Calendar(identifier: .gregorian).dateComponents([.day], from: firstLaunch, to: now).day ?? 0
        return days >= minimumDaysSinceFirstLaunch
    }
}

/// Keeps the counts the policy needs in UserDefaults and asks when it says so.
enum ReviewPrompter {
    enum Key {
        static let firstLaunch = "reviewPrompt.firstLaunch"
        static let editedNotes = "reviewPrompt.editedNotes"
        static let lastAskedVersion = "reviewPrompt.lastAskedVersion"
    }

    static func recordFirstLaunchIfNeeded(defaults: UserDefaults = .standard, now: Date = Date()) {
        if defaults.object(forKey: Key.firstLaunch) == nil {
            defaults.set(now, forKey: Key.firstLaunch)
        }
    }

    /// Call when the person leaves a note they typed in. Returns true when it asked.
    @discardableResult
    static func noteEditingFinished(
        defaults: UserDefaults = .standard,
        now: Date = Date(),
        currentVersion: String = HavenLinks.currentAppVersion,
        requestReview: () -> Void
    ) -> Bool {
        if ProcessInfo.processInfo.arguments.contains("--uitesting") { return false }
        recordFirstLaunchIfNeeded(defaults: defaults, now: now)
        let edited = defaults.integer(forKey: Key.editedNotes) + 1
        defaults.set(edited, forKey: Key.editedNotes)

        let firstLaunch = defaults.object(forKey: Key.firstLaunch) as? Date ?? now
        guard ReviewPromptPolicy.shouldAsk(
            editedNotes: edited,
            firstLaunch: firstLaunch,
            now: now,
            lastAskedVersion: defaults.string(forKey: Key.lastAskedVersion),
            currentVersion: currentVersion
        ) else { return false }

        defaults.set(currentVersion, forKey: Key.lastAskedVersion)
        requestReview()
        return true
    }
}
