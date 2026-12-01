import XCTest
import Security
@testable import Haven

/// The sync token's Keychain item must not move with backups (security review, 29 Nov 2026:
/// it was "after first unlock", which is copied into backups and restored onto other devices).
/// These tests use their own Keychain account, apart from the app's token.
final class SyncTokenKeychainTests: XCTestCase {
    private let service = "com.haven.sync"
    private var account = ""

    override func setUpWithError() throws {
        try super.setUpWithError()
        account = "test-token-\(UUID().uuidString)"
        // An unsigned test host has no Keychain (errSecMissingEntitlement). Run these signed,
        // e.g. xcodebuild test ... CODE_SIGN_IDENTITY=- CODE_SIGNING_REQUIRED=NO.
        let probe = SecItemAdd([kSecClass as String: kSecClassGenericPassword,
                                kSecAttrService as String: service,
                                kSecAttrAccount as String: account,
                                kSecValueData as String: Data()] as CFDictionary, nil)
        SecItemDelete([kSecClass as String: kSecClassGenericPassword,
                       kSecAttrService as String: service,
                       kSecAttrAccount as String: account] as CFDictionary)
        try XCTSkipIf(probe == errSecMissingEntitlement, "no Keychain in an unsigned test host; run signed")
    }

    override func tearDown() {
        SecItemDelete([kSecClass as String: kSecClassGenericPassword,
                       kSecAttrService as String: service,
                       kSecAttrAccount as String: account] as CFDictionary)
        super.tearDown()
    }

    private func storedItem() -> (token: String?, accessibility: String?) {
        var result: AnyObject?
        let status = SecItemCopyMatching([kSecClass as String: kSecClassGenericPassword,
                                          kSecAttrService as String: service,
                                          kSecAttrAccount as String: account,
                                          kSecReturnData as String: true,
                                          kSecReturnAttributes as String: true,
                                          kSecMatchLimit as String: kSecMatchLimitOne] as CFDictionary, &result)
        guard status == errSecSuccess, let item = result as? [String: Any] else { return (nil, nil) }
        let token = (item[kSecValueData as String] as? Data).flatMap { String(data: $0, encoding: .utf8) }
        return (token, item[kSecAttrAccessible as String] as? String)
    }

    func testNewTokensStayOnThisDevice() throws {
        let client = SyncHTTPClient(keychainAccount: account)
        client.configure(serverURL: URL(string: "https://sync.example.com")!, authToken: "fresh-token")
        let item = storedItem()
        XCTAssertEqual(item.token, "fresh-token")
        XCTAssertEqual(item.accessibility, kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly as String)
    }

    func testATokenSavedBefore12IsMovedToThisDeviceOnly() throws {
        // Saved the way 1.1 did.
        let status = SecItemAdd([kSecClass as String: kSecClassGenericPassword,
                                 kSecAttrService as String: service,
                                 kSecAttrAccount as String: account,
                                 kSecValueData as String: Data("old-token".utf8),
                                 kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlock] as CFDictionary, nil)
        XCTAssertEqual(status, errSecSuccess)
        XCTAssertEqual(storedItem().accessibility, kSecAttrAccessibleAfterFirstUnlock as String)

        _ = SyncHTTPClient(keychainAccount: account) // loads the token at launch

        let item = storedItem()
        XCTAssertEqual(item.token, "old-token", "the token itself must survive the move")
        XCTAssertEqual(item.accessibility, kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly as String)
    }
}
