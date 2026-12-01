import CoreGraphics

/// How node labels are drawn in the knowledge graph.
///
/// The canvas is zoomed with `scaleEffect`, so a fixed font size shrank with the view: at the
/// opening zoom of 0.5, 10 pt labels showed at 5 pt (found 30 Nov 2026). Labels are now sized in
/// canvas units so they always appear at `screenPointSize` on screen, and labels that would
/// overlap are left out, most-linked notes first, so the ones shown can be read. Zooming in makes
/// room, so more labels appear.
enum GraphLabelPolicy {
    /// The label size on screen, whatever the zoom.
    static let screenPointSize: CGFloat = 12
    /// Longer titles are cut with an ellipsis.
    static let maxCharacters = 24

    /// Font size in canvas units, so that `size * scale == screenPointSize`.
    static func fontSize(scale: CGFloat) -> CGFloat {
        screenPointSize / max(scale, 0.01)
    }

    /// Gap between a node's edge and its label, in canvas units (4 pt on screen).
    static func labelGap(scale: CGFloat) -> CGFloat {
        4 / max(scale, 0.01)
    }

    /// The least space kept between two labels, in canvas units (4 pt on screen).
    static func labelSpacing(scale: CGFloat) -> CGFloat {
        4 / max(scale, 0.01)
    }

    /// What the layout needs to know about a note.
    struct NodeInfo {
        let id: String
        let position: CGPoint
        /// Half the dot's size, in canvas units.
        let radius: CGFloat
        let title: String
        let linkCount: Int
        let isSelected: Bool
    }

    /// Where each shown label goes, in canvas units, keyed by note id: centred under its dot, and
    /// left out where it would overlap a better-linked note's label (`visibleLabels`).
    /// `measure` gives the size of a title at a font size (semibold for the selected note).
    static func labelFrames(for nodes: [NodeInfo], scale: CGFloat,
                            measure: (String, CGFloat, Bool) -> CGSize) -> [String: CGRect] {
        let size = fontSize(scale: scale)
        let gap = labelGap(scale: scale)
        let candidates = nodes.map { node -> Candidate in
            let text = measure(displayTitle(node.title), size, node.isSelected)
            return Candidate(id: node.id,
                             frame: CGRect(x: node.position.x - text.width / 2, y: node.position.y + node.radius + gap,
                                           width: text.width, height: text.height),
                             linkCount: node.linkCount, isSelected: node.isSelected)
        }
        let shown = Set(visibleLabels(candidates, spacing: labelSpacing(scale: scale)))
        var frames: [String: CGRect] = [:]
        for candidate in candidates where shown.contains(candidate.id) {
            frames[candidate.id] = candidate.frame
        }
        return frames
    }

    /// The area a note answers to, for taps, drags and VoiceOver: its dot (at least 44 canvas
    /// units across) and its label when one is shown. With the label inside, the accessibility
    /// audit no longer finds text that no element covers.
    static func hitFrame(position: CGPoint, nodeSize: CGFloat, label: CGRect?) -> CGRect {
        let side = max(44, nodeSize)
        let dot = CGRect(x: position.x - side / 2, y: position.y - side / 2, width: side, height: side)
        return label.map { dot.union($0) } ?? dot
    }

    static func displayTitle(_ title: String) -> String {
        title.count > maxCharacters ? String(title.prefix(maxCharacters - 1)) + "…" : title
    }

    struct Candidate {
        let id: String
        /// Where the label would be drawn, in canvas units.
        let frame: CGRect
        let linkCount: Int
        let isSelected: Bool
    }

    /// The labels to draw: the selected note first, then the most-linked notes, each one only if
    /// it keeps `spacing` clear of every label already chosen. Ties keep their original order.
    static func visibleLabels(_ candidates: [Candidate], spacing: CGFloat) -> [String] {
        let ordered = candidates.enumerated().sorted { a, b in
            if a.element.isSelected != b.element.isSelected { return a.element.isSelected }
            if a.element.linkCount != b.element.linkCount { return a.element.linkCount > b.element.linkCount }
            return a.offset < b.offset
        }
        var placed: [CGRect] = []
        var shown: [String] = []
        for (_, candidate) in ordered {
            let padded = candidate.frame.insetBy(dx: -spacing / 2, dy: -spacing / 2)
            if placed.contains(where: { $0.intersects(padded) }) { continue }
            placed.append(padded)
            shown.append(candidate.id)
        }
        return shown
    }
}

/// Where the graph's camera sits until the person pans or zooms: the whole graph, fitted to the
/// screen. The canvas is scaled around its centre, so a canvas point `p` lands at
/// `viewCentre + (p - canvasCentre) * scale + offset`.
enum GraphViewport {
    static let minScale: CGFloat = 0.2
    static let maxScale: CGFloat = 3.0
    /// Fitting never zooms in further than this, so a graph of two notes doesn't fill the screen.
    static let maxFitScale: CGFloat = 1.25

    struct Insets {
        var top: CGFloat, leading: CGFloat, bottom: CGFloat, trailing: CGFloat
    }

    /// The scale and offset that fit `contentBounds` (canvas units) inside `viewSize` minus `insets`.
    static func fit(
        contentBounds: CGRect,
        canvasSize: CGSize,
        viewSize: CGSize,
        insets: Insets
    ) -> (scale: CGFloat, offset: CGSize) {
        let available = CGSize(
            width: max(1, viewSize.width - insets.leading - insets.trailing),
            height: max(1, viewSize.height - insets.top - insets.bottom)
        )
        let content = CGSize(width: max(1, contentBounds.width), height: max(1, contentBounds.height))
        let scale = min(maxFitScale, max(minScale, min(available.width / content.width,
                                                       available.height / content.height)))
        // Centre the content in the available area, which the insets can push off the view's centre.
        let availableCentreShift = CGSize(
            width: (insets.leading - insets.trailing) / 2,
            height: (insets.top - insets.bottom) / 2
        )
        let offset = CGSize(
            width: -(contentBounds.midX - canvasSize.width / 2) * scale + availableCentreShift.width,
            height: -(contentBounds.midY - canvasSize.height / 2) * scale + availableCentreShift.height
        )
        return (scale, offset)
    }
}
