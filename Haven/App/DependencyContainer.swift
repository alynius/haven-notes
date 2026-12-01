import Foundation
import Combine

@MainActor
final class DependencyContainer: ObservableObject {

    // MARK: - Database

    let databaseManager: DatabaseManager = .shared

    // MARK: - Repositories

    lazy var noteRepository: NoteRepository = {
        NoteRepository(db: databaseManager)
    }()

    lazy var taskRepository: TaskRepository = {
        TaskRepository(db: databaseManager)
    }()

    lazy var linkRepository: LinkRepository = {
        LinkRepository(db: databaseManager)
    }()

    lazy var folderRepository: FolderRepository = FolderRepository(db: databaseManager)

    lazy var tagRepository: TagRepository = TagRepository(db: databaseManager)

    lazy var searchService: SearchService = {
        SearchService(db: databaseManager)
    }()

    // MARK: - Encryption

    lazy var encryptionService: EncryptionService = {
        let service = EncryptionService()
        // Try to load existing key from Keychain
        _ = service.loadKeyFromKeychain()
        return service
    }()

    // MARK: - Sync

    lazy var syncManager: SyncManager = {
        SyncManager(db: databaseManager, noteRepo: noteRepository, taskRepo: taskRepository, encryptionService: encryptionService)
    }()

    // MARK: - Subscription

    /// Made with the container rather than on first use, so it reads the current subscription at
    /// launch, and the container passes its changes on, so the screens that read `entitlement`
    /// (Sync, Encryption) redraw when it arrives. Made lazily, those screens created it on their
    /// first draw, drew as free and never redrew: subscribers saw "Haven Pro Required" on every
    /// launch until they opened the Haven Pro screen (found 1 Dec 2026).
    let subscriptionManager = SubscriptionManager()
    private var subscriptionChanges: AnyCancellable?

    init() {
        subscriptionChanges = subscriptionManager.objectWillChange.sink { [weak self] _ in
            self?.objectWillChange.send()
        }
    }

    // MARK: - Import

    lazy var notionImporter: NotionImporter = NotionImporter(noteRepo: noteRepository)

    lazy var noteExporter: NoteExporter = NoteExporter(
        noteRepo: noteRepository, folderRepo: folderRepository,
        tagRepo: tagRepository, taskRepo: taskRepository
    )

    // MARK: - Security

    lazy var biometricService: BiometricService = BiometricService()

    // MARK: - Daily Note

    lazy var dailyNoteService: DailyNoteService = DailyNoteService(noteRepo: noteRepository)

    // MARK: - Editor

    lazy var wikiLinkParser: WikiLinkParser = {
        WikiLinkParser()
    }()

    // MARK: - Initialization

    func initialize() throws {
        try databaseManager.open()
        databaseManager.createTables()
    }
}
