import XCTest
import CryptoKit
@testable import Haven

@MainActor
final class EncryptionServiceTests: XCTestCase {

    // MARK: - Key derivation and salt (8)

    func testGeneratedSaltIsRandomAndNotAllZeros() throws {
        let first = try EncryptionService.generateSalt()
        let second = try EncryptionService.generateSalt()
        XCTAssertEqual(first.count, 32)
        XCTAssertNotEqual(first, Data(count: 32))
        XCTAssertNotEqual(first, second)
    }

    func testSamePasswordAndSaltGiveTheSameKey() throws {
        let service = EncryptionService(keyStore: InMemoryKeyStore())
        let salt = try EncryptionService.generateSalt()
        let first = try service.deriveKey(from: "correct horse", salt: salt)
        let second = try service.deriveKey(from: "correct horse", salt: salt)
        XCTAssertEqual(first.salt, salt)

        let ciphertext = try EncryptionService.encrypt("hello", using: first.key)
        XCTAssertEqual(try EncryptionService.decrypt(ciphertext, using: second.key), "hello")
        XCTAssertNotEqual(first.key.withUnsafeBytes { Data($0) }, Data(count: 32))
    }

    func testDeriveKeyRejectsAnEmptySalt() {
        let service = EncryptionService(keyStore: InMemoryKeyStore())
        XCTAssertThrowsError(try service.deriveKey(from: "correct horse", salt: Data()))
    }

    // MARK: - Tasks and key storage

    func testTaskTextRoundTrips() throws {
        let service = EncryptionService(keyStore: InMemoryKeyStore())
        service.setMasterKey(SymmetricKey(size: .bits256))
        let task = NoteTask(noteID: "n1", text: "Call the bank")

        let encrypted = try service.encryptTask(task)
        XCTAssertNotEqual(encrypted.text, task.text)
        XCTAssertEqual(try service.decryptTask(encrypted), task)
    }

    func testDeletingTheKeyKeepsTheSalt() throws {
        let store = InMemoryKeyStore()
        let service = EncryptionService(keyStore: store)
        let salt = try EncryptionService.generateSalt()
        try service.activate(key: SymmetricKey(size: .bits256), salt: salt)
        XCTAssertTrue(service.hasKey)

        service.deleteKeyFromKeychain()

        XCTAssertFalse(service.hasKey)
        XCTAssertEqual(service.storedSalt, salt)
        XCTAssertNil(EncryptionService(keyStore: store).loadKeyFromKeychain())
    }

    // MARK: - Reserved params note (7)

    func testParamsNoteRoundTrips() throws {
        let key = SymmetricKey(size: .bits256)
        let salt = try EncryptionService.generateSalt()
        let params = try E2EParams.make(salt: salt, key: key)

        let note = params.note()
        XCTAssertEqual(note.id, "haven-e2e-params-v1")
        XCTAssertEqual(note.title, "v1:" + salt.base64EncodedString())
        XCTAssertEqual(try EncryptionService.decrypt(note.bodyHTML, using: key), "haven-key-check")

        let parsed = try XCTUnwrap(E2EParams(note: note))
        XCTAssertEqual(parsed, params)
        XCTAssertTrue(parsed.verifies(key))
        XCTAssertFalse(parsed.verifies(SymmetricKey(size: .bits256)))
    }

    func testParamsNoteParsingRejectsOtherNotes() throws {
        let check = try EncryptionService.encrypt("haven-key-check", using: SymmetricKey(size: .bits256))
        XCTAssertNil(E2EParams(note: Note(id: "other", title: "v1:AAAA", bodyHTML: check)))
        XCTAssertNil(E2EParams(note: Note(id: E2EParams.noteID, title: "v2:AAAA", bodyHTML: check)))
        XCTAssertNil(E2EParams(note: Note(id: E2EParams.noteID, title: "v1:not base64!", bodyHTML: check)))
        XCTAssertNil(E2EParams(note: Note(id: E2EParams.noteID, title: "v1:AAAA", bodyHTML: "")))
    }
}
