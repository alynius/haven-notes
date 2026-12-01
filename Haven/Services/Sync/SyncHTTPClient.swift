import Foundation
import Security

/// Represents a batch of changes to send to the server.
struct SyncPushPayload: Codable {
    let notes: [Note]
    let tasks: [NoteTask]
    let deletedNoteIDs: [String]
    let deletedTaskIDs: [String]
}

/// Represents a batch of changes received from the server.
struct SyncPullResponse: Codable {
    let notes: [Note]
    let tasks: [NoteTask]
    let deletedNoteIDs: [String]
    let deletedTaskIDs: [String]
    let serverTimestamp: String
}

/// The calls SyncManager makes to the sync server. Tests use a stub.
protocol SyncTransport: AnyObject {
    /// True when a server address and token are set.
    var isConfigured: Bool { get }
    func configure(serverURL: URL, authToken: String)
    /// Puts back the saved server address at launch; the token comes back from the Keychain.
    func restore(serverURL: URL)
    func clearCredentials()
    func push(_ payload: SyncPushPayload) async throws
    func pull(since timestamp: String?) async throws -> SyncPullResponse
}

final class SyncHTTPClient: SyncTransport {
    private var serverURL: URL?
    private var authToken: String?
    private let session: URLSession
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    private let keychainService = "com.haven.sync"
    private let keychainAccount: String

    /// `keychainAccount` lets tests keep their token apart from the app's.
    init(keychainAccount: String = "authToken") {
        self.keychainAccount = keychainAccount
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 60
        self.session = URLSession(configuration: config)

        self.encoder = JSONEncoder()
        self.encoder.dateEncodingStrategy = .iso8601

        self.decoder = JSONDecoder()
        self.decoder.dateDecodingStrategy = .iso8601

        // Restore persisted token so sync survives app restarts
        self.authToken = loadStoredToken()
    }

    var isConfigured: Bool { serverURL != nil && authToken != nil }

    func configure(serverURL: URL, authToken: String) {
        self.serverURL = serverURL
        self.authToken = authToken
        saveTokenToKeychain(authToken)
    }

    func restore(serverURL: URL) {
        self.serverURL = serverURL
    }

    /// Clear credentials and remove token from Keychain (call on disconnect).
    func clearCredentials() {
        serverURL = nil
        authToken = nil
        deleteTokenFromKeychain()
    }

    // MARK: - Keychain helpers

    /// The sync token stays on this device: a phone restored from a backup asks to connect to the
    /// server again instead of carrying the credential along (security review, 29 Nov 2026).
    /// "After first unlock" keeps it readable for sync while the phone is locked.
    static let tokenAccessibility = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly

    private func saveTokenToKeychain(_ token: String) {
        guard let data = token.data(using: .utf8) else { return }
        // Delete any existing entry first
        deleteTokenFromKeychain()
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: keychainAccount,
            kSecValueData as String: data,
            kSecAttrAccessible as String: Self.tokenAccessibility
        ]
        SecItemAdd(query as CFDictionary, nil)
    }

    private func loadStoredToken() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: keychainAccount,
            kSecReturnData as String: true,
            kSecReturnAttributes as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: AnyObject?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let item = result as? [String: Any],
              let data = item[kSecValueData as String] as? Data,
              let token = String(data: data, encoding: .utf8) else {
            return nil
        }
        #if os(iOS)
        // Tokens saved before 1.2 moved with backups: save them again as this-device-only.
        // (The Mac's file-based keychain doesn't keep this attribute, so it isn't checked there.)
        if item[kSecAttrAccessible as String] as? String != Self.tokenAccessibility as String {
            saveTokenToKeychain(token)
        }
        #endif
        return token
    }

    private func deleteTokenFromKeychain() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: keychainAccount
        ]
        SecItemDelete(query as CFDictionary)
    }

    /// Push local changes to the server.
    func push(_ payload: SyncPushPayload) async throws {
        guard let url = serverURL?.appendingPathComponent("sync/push"),
              let token = authToken else {
            throw SyncHTTPError.notConfigured
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.httpBody = try encoder.encode(payload)

        let (_, response) = try await session.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw SyncHTTPError.serverError
        }
    }

    /// Pull remote changes since the given timestamp.
    func pull(since timestamp: String?) async throws -> SyncPullResponse {
        guard var urlComponents = serverURL.flatMap({ URLComponents(url: $0.appendingPathComponent("sync/pull"), resolvingAgainstBaseURL: false) }),
              let token = authToken else {
            throw SyncHTTPError.notConfigured
        }

        if let timestamp = timestamp {
            urlComponents.queryItems = [URLQueryItem(name: "since", value: timestamp)]
        }

        guard let url = urlComponents.url else {
            throw SyncHTTPError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")

        let (data, response) = try await session.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw SyncHTTPError.serverError
        }

        return try decoder.decode(SyncPullResponse.self, from: data)
    }
}

enum SyncHTTPError: Error, LocalizedError {
    case notConfigured
    case invalidURL
    case serverError
    case decodingFailed

    var errorDescription: String? {
        switch self {
        case .notConfigured: return "Sync server not configured"
        case .invalidURL: return "Invalid sync URL"
        case .serverError: return "Sync server error"
        case .decodingFailed: return "Failed to decode sync response"
        }
    }
}
