import Foundation
import CryptoKit
import CommonCrypto

/// Where the encryption key and salt are kept. The app uses the Keychain;
/// tests pass an in-memory store so they never touch the real Keychain.
protocol EncryptionKeyStore {
    func save(_ data: Data, account: String) throws
    func load(account: String) -> Data?
    func delete(account: String)
}

struct KeychainKeyStore: EncryptionKeyStore {
    private let service = "com.haven.encryption"

    func save(_ data: Data, account: String) throws {
        // Delete existing
        delete(account: account)

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]

        let status = SecItemAdd(query as CFDictionary, nil)
        guard status == errSecSuccess else {
            throw EncryptionError.keychainError(status)
        }
    }

    func load(account: String) -> Data? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess else { return nil }
        return result as? Data
    }

    func delete(account: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        SecItemDelete(query as CFDictionary)
    }
}

@MainActor
final class EncryptionService {

    private var masterKey: SymmetricKey?
    private let keyStore: EncryptionKeyStore

    init(keyStore: EncryptionKeyStore = KeychainKeyStore()) {
        self.keyStore = keyStore
    }

    // MARK: - Key Management

    /// Derive master key from password using PBKDF2.
    /// Marked nonisolated so it can be called from a background Task.detached context.
    /// Only touches local variables; `masterKey` is set by the caller on MainActor.
    nonisolated func deriveKey(from password: String, salt: Data? = nil) throws -> (key: SymmetricKey, salt: Data) {
        let keySalt = try salt ?? Self.generateSalt()
        guard !keySalt.isEmpty else { throw EncryptionError.invalidData }

        // PBKDF2 with SHA256, 600K iterations (OWASP 2023 recommendation)
        let passwordData = Data(password.utf8)
        var derivedKey = Data(count: 32) // 256 bits

        let status = derivedKey.withUnsafeMutableBytes { derivedKeyBytes in
            keySalt.withUnsafeBytes { saltBytes in
                passwordData.withUnsafeBytes { passwordBytes in
                    CCKeyDerivationPBKDF(
                        CCPBKDFAlgorithm(kCCPBKDF2),
                        passwordBytes.baseAddress?.assumingMemoryBound(to: Int8.self),
                        passwordData.count,
                        saltBytes.baseAddress?.assumingMemoryBound(to: UInt8.self),
                        keySalt.count,
                        CCPseudoRandomAlgorithm(kCCPRFHmacAlgSHA256),
                        600_000,
                        derivedKeyBytes.baseAddress?.assumingMemoryBound(to: UInt8.self),
                        32
                    )
                }
            }
        }
        // A failed derivation leaves the buffer all zeros; never use that as a key.
        guard status == Int32(kCCSuccess) else {
            throw EncryptionError.keyDerivationFailed(status)
        }

        let key = SymmetricKey(data: derivedKey)
        return (key, keySalt)
    }

    /// 32 random bytes for a new PBKDF2 salt.
    nonisolated static func generateSalt() throws -> Data {
        var salt = Data(count: 32)
        let status = salt.withUnsafeMutableBytes { buffer -> OSStatus in
            guard let baseAddress = buffer.baseAddress else { return errSecParam }
            return SecRandomCopyBytes(kSecRandomDefault, buffer.count, baseAddress)
        }
        // On failure the buffer stays all zeros, which would make every key predictable.
        guard status == errSecSuccess else {
            throw EncryptionError.randomGenerationFailed(status)
        }
        return salt
    }

    /// Set master key directly (loaded from Keychain)
    func setMasterKey(_ key: SymmetricKey) {
        self.masterKey = key
    }

    var hasKey: Bool { masterKey != nil }

    /// The salt saved with the key. It stays after encryption is turned off,
    /// so turning it back on with the same password gives the same key.
    var storedSalt: Data? { keyStore.load(account: keychainSaltAccount) }

    // MARK: - Keychain Storage

    private let keychainKeyAccount = "masterKey"
    private let keychainSaltAccount = "masterSalt"

    func saveKeyToKeychain(keyData: Data, salt: Data) throws {
        // Save key
        try keyStore.save(keyData, account: keychainKeyAccount)
        // Save salt
        try keyStore.save(salt, account: keychainSaltAccount)
    }

    /// Save the key and salt and start using the key.
    func activate(key: SymmetricKey, salt: Data) throws {
        try saveKeyToKeychain(keyData: key.withUnsafeBytes { Data($0) }, salt: salt)
        masterKey = key
    }

    func loadKeyFromKeychain() -> (key: SymmetricKey, salt: Data)? {
        guard let keyData = keyStore.load(account: keychainKeyAccount),
              let salt = keyStore.load(account: keychainSaltAccount) else {
            return nil
        }
        let key = SymmetricKey(data: keyData)
        self.masterKey = key
        return (key, salt)
    }

    /// Remove the key from this device. The salt is kept (it isn't secret).
    func deleteKeyFromKeychain() {
        keyStore.delete(account: keychainKeyAccount)
        masterKey = nil
    }

    // MARK: - Encrypt / Decrypt

    /// Encrypt a string using AES-256-GCM. Returns base64-encoded sealed box.
    func encrypt(_ plaintext: String) throws -> String {
        guard let key = masterKey else { throw EncryptionError.noKey }
        return try Self.encrypt(plaintext, using: key)
    }

    /// Decrypt a base64-encoded AES-256-GCM sealed box. Returns plaintext string.
    func decrypt(_ base64Ciphertext: String) throws -> String {
        guard let key = masterKey else { throw EncryptionError.noKey }
        return try Self.decrypt(base64Ciphertext, using: key)
    }

    nonisolated static func encrypt(_ plaintext: String, using key: SymmetricKey) throws -> String {
        let data = Data(plaintext.utf8)
        let sealedBox = try AES.GCM.seal(data, using: key)
        guard let combined = sealedBox.combined else { throw EncryptionError.encryptionFailed }
        return combined.base64EncodedString()
    }

    nonisolated static func decrypt(_ base64Ciphertext: String, using key: SymmetricKey) throws -> String {
        guard let combined = Data(base64Encoded: base64Ciphertext) else {
            throw EncryptionError.invalidData
        }
        let sealedBox = try AES.GCM.SealedBox(combined: combined)
        let decrypted = try AES.GCM.open(sealedBox, using: key)
        guard let plaintext = String(data: decrypted, encoding: .utf8) else {
            throw EncryptionError.decryptionFailed
        }
        return plaintext
    }

    /// Encrypt a Note for sync. Returns an encrypted copy.
    func encryptNote(_ note: Note) throws -> Note {
        var encrypted = note
        encrypted.title = try encrypt(note.title)
        encrypted.bodyHTML = try encrypt(note.bodyHTML)
        encrypted.bodyPlaintext = try encrypt(note.bodyPlaintext)
        return encrypted
    }

    /// Decrypt a Note received from sync. Returns a plaintext copy.
    func decryptNote(_ note: Note) throws -> Note {
        var decrypted = note
        decrypted.title = try decrypt(note.title)
        decrypted.bodyHTML = try decrypt(note.bodyHTML)
        decrypted.bodyPlaintext = try decrypt(note.bodyPlaintext)
        return decrypted
    }

    /// Encrypt a task's text for sync. Returns an encrypted copy.
    func encryptTask(_ task: NoteTask) throws -> NoteTask {
        var encrypted = task
        encrypted.text = try encrypt(task.text)
        return encrypted
    }

    /// Decrypt a task received from sync. Returns a plaintext copy.
    func decryptTask(_ task: NoteTask) throws -> NoteTask {
        var decrypted = task
        decrypted.text = try decrypt(task.text)
        return decrypted
    }
}

enum EncryptionError: Error, LocalizedError {
    case noKey
    case encryptionFailed
    case decryptionFailed
    case invalidData
    case keychainError(OSStatus)
    case keyDerivationFailed(Int32)
    case randomGenerationFailed(OSStatus)

    var errorDescription: String? {
        switch self {
        case .noKey: return "No encryption key. Please set up encryption in Settings."
        case .encryptionFailed: return "Failed to encrypt data"
        case .decryptionFailed: return "Failed to decrypt data. Wrong password?"
        case .invalidData: return "Invalid encrypted data"
        case .keychainError(let status): return "Keychain error: \(status)"
        case .keyDerivationFailed(let status): return "Couldn't create the encryption key (error \(status))."
        case .randomGenerationFailed(let status): return "Couldn't generate secure random data (error \(status))."
        }
    }
}
