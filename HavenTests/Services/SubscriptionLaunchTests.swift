import XCTest
import StoreKit
import StoreKitTest
import Combine
@testable import Haven

/// A subscriber must be Pro from the moment the app starts. Found 1 Dec 2026: the entitlement
/// was read only on the Haven Pro screen and after a purchase, and `Transaction.updates` reports
/// only new transactions, so every launch began as free and Sync and Encryption showed
/// "Haven Pro Required" until the subscriber opened the Pro screen.
@MainActor
final class SubscriptionLaunchTests: XCTestCase {
    private var session: SKTestSession!

    override func setUp() async throws {
        // The app's own StoreKit configuration (monthly and yearly Pro).
        let config = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Haven/Configuration.storekit")
        session = try SKTestSession(contentsOf: config)
        session.resetToDefaultState()
        session.clearTransactions()
        session.disableDialogs = true
    }

    override func tearDown() async throws {
        session.clearTransactions()
    }

    func testASubscriberIsProFromLaunch() async throws {
        // An earlier launch: the purchase arrives as a transaction update and is finished.
        let transaction = try await session.buyProduct(identifier: SubscriptionProductID.monthly.rawValue)
        await transaction.finish()
        let earlierLaunch = SubscriptionManager()
        try await waitUntilPro(earlierLaunch, "the purchase itself should unlock Pro")

        // The next launch: nothing new arrives, the subscription is still active.
        let nextLaunch = SubscriptionManager()
        try await waitUntilPro(nextLaunch, "a subscriber starts the next launch on the free tier")
    }

    /// The Sync and Encryption screens read the entitlement through the container. It has to
    /// exist from launch and pass the change on, or those screens draw as free and stay that way.
    func testTheAppsScreensHearWhenProArrives() async throws {
        let transaction = try await session.buyProduct(identifier: SubscriptionProductID.yearly.rawValue)
        await transaction.finish()
        try await waitUntilPro(SubscriptionManager(), "the purchase itself should unlock Pro") // an earlier launch

        let container = DependencyContainer() // this launch
        var announced = false
        let observation = container.objectWillChange.sink { announced = true }
        defer { observation.cancel() }
        for _ in 0..<30 where !announced {
            try await Task.sleep(for: .milliseconds(100))
        }
        XCTAssertTrue(announced, "the container never told its screens that Pro arrived")
        guard case .pro = container.subscriptionManager.entitlement else {
            return XCTFail("the container's subscription is \(container.subscriptionManager.entitlement)")
        }
    }

    private func waitUntilPro(_ manager: SubscriptionManager, _ message: String) async throws {
        for _ in 0..<30 {
            if case .pro = manager.entitlement { return }
            try await Task.sleep(for: .milliseconds(100))
        }
        XCTFail("\(message): \(manager.entitlement)")
    }

    func testWithoutASubscriptionTheAppStaysFree() async throws {
        let manager = SubscriptionManager()
        try await Task.sleep(for: .seconds(1))
        XCTAssertEqual(manager.entitlement, .free)
    }

}
