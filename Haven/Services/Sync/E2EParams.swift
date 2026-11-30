import Foundation
import CryptoKit

/// The account's encryption settings, kept on the sync server so every device
/// derives the same key from the same password.
///
/// The server has no place for them, so they travel as a note with a reserved
/// ID: the title is `v1:<base64 salt>` and the body is the key-check string
/// encrypted with the account key. The salt is not secret. The check lets a
/// device tell a wrong password from a right one before it changes anything.
///
/// This note is never stored in the local database, shown, or applied as a
/// normal note.
struct E2EParams: Equatable {
    static let noteID = "haven-e2e-params-v1"
    static let checkPlaintext = "haven-key-check"
    private static let titlePrefix = "v1:"

    let salt: Data
    /// `checkPlaintext` encrypted with the account key (base64 AES-GCM sealed box).
    let check: String

    init(salt: Data, check: String) {
        self.salt = salt
        self.check = check
    }

    /// New parameters for a salt and the key derived from it.
    static func make(salt: Data, key: SymmetricKey) throws -> E2EParams {
        E2EParams(salt: salt, check: try EncryptionService.encrypt(checkPlaintext, using: key))
    }

    /// Read the parameters from the reserved note. Returns nil when the note
    /// has another ID or a format this version doesn't understand.
    init?(note: Note) {
        guard note.id == Self.noteID, note.title.hasPrefix(Self.titlePrefix),
              let salt = Data(base64Encoded: String(note.title.dropFirst(Self.titlePrefix.count))),
              !salt.isEmpty, !note.bodyHTML.isEmpty else {
            return nil
        }
        self.salt = salt
        self.check = note.bodyHTML
    }

    /// The reserved note to upload.
    func note(date: Date = Date()) -> Note {
        Note(
            id: Self.noteID,
            title: Self.titlePrefix + salt.base64EncodedString(),
            bodyHTML: check,
            bodyPlaintext: "",
            createdAt: date,
            updatedAt: date
        )
    }

    /// True when `key` was derived from the same password and salt as the check.
    func verifies(_ key: SymmetricKey) -> Bool {
        (try? EncryptionService.decrypt(check, using: key)) == Self.checkPlaintext
    }
}
