import XCTest
import SwiftUI
@testable import Haven

/// The editor must be as tall as its text. Found 30 Nov 2026: a note whose heading wraps opened
/// with its last paragraph cut off, because the height came from a stale intrinsic size.
@MainActor
final class RichTextEditorSizingTests: XCTestCase {
    private let lisbon = """
    # Lisbon & Porto, 12–19 March

    Five days in Lisbon, two in Porto. **Book the Douro train by Friday.**

    ## Plan
    - Day 1–2: Alfama, Graça and the viewpoints
    - Day 3: [[Sintra]], back for dinner
    - Day 4: LX Factory, then the [[Lisbon food list]]
    - Day 6: [[Douro valley day]]

    Tickets and times are in [[Bookings]].
    """

    private func textView(in view: UIView) -> UITextView? {
        if let tv = view as? UITextView { return tv }
        for sub in view.subviews { if let tv = textView(in: sub) { return tv } }
        return nil
    }

    private func hosted<V: View>(_ view: V, width: CGFloat = 370) -> UIHostingController<V> {
        let host = UIHostingController(rootView: view)
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: width, height: 800))
        window.rootViewController = host
        window.makeKeyAndVisible()
        for _ in 0..<5 {
            host.view.setNeedsLayout()
            host.view.layoutIfNeeded()
            RunLoop.main.run(until: Date().addingTimeInterval(0.05))
        }
        return host
    }

    func testEditorIsTallEnoughForItsText() throws {
        let host = hosted(
            ScrollView {
                VStack(spacing: 0) {
                    RichTextEditor(htmlContent: .constant(lisbon))
                    Text("Tags")
                }
            }
            .frame(width: 370, height: 800)
        )

        let tv = try XCTUnwrap(textView(in: host.view))
        let needed = tv.sizeThatFits(CGSize(width: tv.bounds.width, height: .greatestFiniteMagnitude)).height
        XCTAssertGreaterThanOrEqual(tv.bounds.height + 1, needed,
                                    "the editor is \(tv.bounds.height) pt tall but its text needs \(needed) pt")
    }

    /// A short note starts right under the title and the editor fills its box, so a tap anywhere
    /// in it starts typing (the first fix centred short notes in the box, found 1 Dec 2026).
    func testShortNoteFillsItsBoxFromTheTop() throws {
        let host = hosted(
            VStack(spacing: 0) {
                Color.clear.frame(height: 40) // the title
                RichTextEditor(htmlContent: .constant("A short note."), minHeight: 300)
                    .frame(minHeight: 300)
                Text("Tags")
                Spacer(minLength: 0)
            }
            .frame(width: 370, height: 800)
            .ignoresSafeArea()
        )

        let tv = try XCTUnwrap(textView(in: host.view))
        let frame = tv.convert(tv.bounds, to: host.view)
        XCTAssertEqual(frame.minY, 40, accuracy: 1, "the text should start under the title, not \(frame.minY) pt down")
        XCTAssertGreaterThanOrEqual(frame.height, 299, "the editor should fill its 300 pt box, not \(frame.height) pt")
    }
}
