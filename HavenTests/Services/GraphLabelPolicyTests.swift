import XCTest
@testable import Haven

final class GraphLabelPolicyTests: XCTestCase {
    func testLabelsKeepTheirSizeOnScreenAtAnyZoom() {
        for scale in [0.2, 0.5, 1.0, 3.0] as [CGFloat] {
            XCTAssertEqual(GraphLabelPolicy.fontSize(scale: scale) * scale, GraphLabelPolicy.screenPointSize, accuracy: 0.001)
        }
        // The bug: the opening zoom of 0.5 used to show 10 pt labels at 5 pt.
        XCTAssertGreaterThanOrEqual(GraphLabelPolicy.fontSize(scale: 0.5) * 0.5, 11)
    }

    func testOverlappingLabelsKeepTheBestLinkedNote() {
        let labels = [
            candidate("few", x: 0, links: 1),
            candidate("many", x: 10, links: 5),   // overlaps "few"
            candidate("apart", x: 300, links: 0), // clear of both
        ]
        XCTAssertEqual(GraphLabelPolicy.visibleLabels(labels, spacing: 4), ["many", "apart"])
    }

    func testTheSelectedNoteAlwaysGetsItsLabel() {
        let labels = [
            candidate("hub", x: 0, links: 9),
            candidate("picked", x: 10, links: 0, selected: true),
        ]
        XCTAssertEqual(GraphLabelPolicy.visibleLabels(labels, spacing: 4), ["picked"])
    }

    func testSpacingKeepsNearlyTouchingLabelsApart() {
        let labels = [candidate("a", x: 0, links: 2), candidate("b", x: 102, links: 1)] // 2 apart
        XCTAssertEqual(GraphLabelPolicy.visibleLabels(labels, spacing: 4), ["a"])
        XCTAssertEqual(GraphLabelPolicy.visibleLabels(labels, spacing: 0), ["a", "b"])
    }

    func testLongTitlesAreCut() {
        XCTAssertEqual(GraphLabelPolicy.displayTitle("Short"), "Short")
        let cut = GraphLabelPolicy.displayTitle(String(repeating: "a", count: 40))
        XCTAssertEqual(cut.count, GraphLabelPolicy.maxCharacters)
        XCTAssertTrue(cut.hasSuffix("…"))
    }

    // MARK: - Viewport

    private let canvas = CGSize(width: 1000, height: 1000)
    private let noInsets = GraphViewport.Insets(top: 0, leading: 0, bottom: 0, trailing: 0)

    func testFitFillsTheNarrowSideAndCentresTheGraph() {
        // A 400 x 200 graph left of the canvas centre, on a 400 x 800 phone screen.
        let bounds = CGRect(x: 200, y: 400, width: 400, height: 200)
        let fit = GraphViewport.fit(contentBounds: bounds, canvasSize: canvas,
                                    viewSize: CGSize(width: 400, height: 800), insets: noInsets)
        XCTAssertEqual(fit.scale, 1, accuracy: 0.001)
        // Its centre (400, 500) is 100 left of the canvas centre, so the camera moves right 100.
        XCTAssertEqual(fit.offset.width, 100, accuracy: 0.001)
        XCTAssertEqual(fit.offset.height, 0, accuracy: 0.001)
    }

    func testFitLeavesRoomForInsets() {
        let bounds = CGRect(x: 300, y: 300, width: 400, height: 400)
        let insets = GraphViewport.Insets(top: 0, leading: 0, bottom: 100, trailing: 0)
        let fit = GraphViewport.fit(contentBounds: bounds, canvasSize: canvas,
                                    viewSize: CGSize(width: 400, height: 400), insets: insets)
        XCTAssertEqual(fit.scale, 0.75, accuracy: 0.001)        // 300 of height left for 400
        XCTAssertEqual(fit.offset.height, -50, accuracy: 0.001) // centred in the top 300
    }

    func testFitDoesNotBlowUpASmallGraph() {
        let bounds = CGRect(x: 480, y: 480, width: 40, height: 40)
        let fit = GraphViewport.fit(contentBounds: bounds, canvasSize: canvas,
                                    viewSize: CGSize(width: 400, height: 800), insets: noInsets)
        XCTAssertEqual(fit.scale, GraphViewport.maxFitScale, accuracy: 0.001)
    }

    private func candidate(_ id: String, x: CGFloat, links: Int, selected: Bool = false) -> GraphLabelPolicy.Candidate {
        GraphLabelPolicy.Candidate(id: id, frame: CGRect(x: x, y: 0, width: 100, height: 14),
                                   linkCount: links, isSelected: selected)
    }
}
