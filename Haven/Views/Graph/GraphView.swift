import SwiftUI
#if canImport(UIKit)
import UIKit
#else
import AppKit
#endif

struct GraphView: View {
    @StateObject var viewModel: GraphViewModel
    @Environment(AppState.self) var appState

    @State private var scale: CGFloat = 1
    @State private var lastScale: CGFloat = 1
    @State private var offset: CGSize = .zero
    @State private var lastOffset: CGSize = .zero
    /// Until the person pans, zooms or drags a note, the camera fits the whole graph to the
    /// screen and follows the layout as it settles (GraphViewport). Reset zoom goes back to it.
    @State private var followsLayout = true
    @State private var draggedNodeID: String?
    /// Where the finger took hold of the dragged note, relative to its dot, so a note grabbed by
    /// its label doesn't jump to the finger.
    @State private var dragAnchor: CGSize = .zero

    /// The canvas the layout runs in (GraphViewModel's canvasSize).
    private let canvasSize = CGSize(width: 1000, height: 1000)
    /// Room kept around the fitted graph: labels at the sides, the stats badge at the bottom.
    private let fitInsets = GraphViewport.Insets(top: 16, leading: 40, bottom: 76, trailing: 40)

    private struct Viewport {
        let scale: CGFloat
        let offset: CGSize
    }
    @Environment(\.accessibilityReduceMotion) var reduceMotion

    var body: some View {
        ZStack {
            Color.havenBackground
                .ignoresSafeArea()

            if viewModel.isLoading {
                ProgressView("Building graph...")
                    .font(.havenBody)
                    .foregroundColor(Color.havenTextSecondary)
            } else if viewModel.nodes.isEmpty {
                emptyState
            } else {
                graphContent
            }
        }
        .navigationTitle("Graph")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .task {
            await viewModel.load()
        }
        .onDisappear {
            viewModel.stopSimulation()
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: Spacing.md) {
            Image(systemName: "point.3.connected.trianglepath.dotted")
                .font(.system(size: 48, weight: .thin))
                .foregroundStyle(Color.havenPrimary.opacity(0.4))
                .symbolEffect(.pulse.byLayer, options: .repeating.speed(0.3), isActive: !reduceMotion)
                .accessibilityHidden(true)
            Text("No connections yet")
                .font(.havenHeadline)
                .foregroundColor(Color.havenTextPrimary)
            Text("Link notes with [[wiki links]] to see your knowledge graph")
                .font(.havenBody)
                .foregroundColor(Color.havenTextSecondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 280)
        }
    }

    // MARK: - Graph Content

    private var graphContent: some View {
        GeometryReader { geo in
            let viewport = currentViewport(in: geo.size)
            ZStack {
                // The 1000 pt canvas is centred in the screen-sized frame, so the gestures cover
                // the whole screen and the badge below stays on it.
                graphCanvas(viewport: viewport)
                    .scaleEffect(viewport.scale)
                    .offset(viewport.offset)
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                    .contentShape(Rectangle())
                    .gesture(panGesture(from: viewport))
                    .gesture(zoomGesture(from: viewport))

                // Stats badge + Reset zoom
                VStack {
                    Spacer()
                    HStack {
                        Text("\(viewModel.nodes.count) notes \u{00B7} \(viewModel.edges.count) links")
                            .font(.havenCaption)
                            // Solid surface and full ink: on a see-through material, nodes and
                            // lines behind it failed the audit's contrast check (1 Dec 2026).
                            .foregroundColor(Color.havenTextPrimary)
                            .padding(.horizontal, Spacing.md)
                            .padding(.vertical, Spacing.xs)
                            .background(Color.havenSurface)
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(Color.havenBorder, lineWidth: 0.5))
                            .accessibilityIdentifier("graph_badge_stats")
                        Spacer()
                        Button {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                followsLayout = true
                            }
                        } label: {
                            Image(systemName: "arrow.up.left.and.arrow.down.right")
                                .font(.havenCaption)
                                .foregroundColor(Color.havenTextSecondary)
                                .padding(Spacing.sm)
                                .background(Color.havenSurface)
                                .clipShape(Circle())
                                .overlay(Circle().stroke(Color.havenBorder, lineWidth: 0.5))
                        }
                        .accessibilityLabel("Reset zoom")
                        .accessibilityIdentifier("graph_button_resetZoom")
                    }
                    .padding(Spacing.lg)
                }
            }
        }
    }

    // MARK: - Camera

    private func currentViewport(in viewSize: CGSize) -> Viewport {
        guard followsLayout, !viewModel.nodes.isEmpty else { return Viewport(scale: scale, offset: offset) }
        let bounds = viewModel.nodes.reduce(CGRect.null) { rect, node in
            let radius = nodeSize(for: node) / 2
            return rect.union(CGRect(x: node.position.x - radius, y: node.position.y - radius,
                                     width: radius * 2, height: radius * 2))
        }
        let fitted = GraphViewport.fit(contentBounds: bounds, canvasSize: canvasSize,
                                       viewSize: viewSize, insets: fitInsets)
        return Viewport(scale: fitted.scale, offset: fitted.offset)
    }

    /// The person took over the camera: keep it where the fit left it.
    private func stopFollowingLayout(at viewport: Viewport) {
        guard followsLayout else { return }
        scale = viewport.scale
        lastScale = viewport.scale
        offset = viewport.offset
        lastOffset = viewport.offset
        followsLayout = false
    }

    // MARK: - Canvas

    private func graphCanvas(viewport: Viewport) -> some View {
        // Canvas + node overlays are in the same coordinate space,
        // both transformed together by scaleEffect and offset.
        let labelFrames = GraphLabelPolicy.labelFrames(
            for: viewModel.nodes.map { node in
                GraphLabelPolicy.NodeInfo(id: node.id, position: node.position, radius: nodeSize(for: node) / 2,
                                          title: node.title, linkCount: node.linkCount,
                                          isSelected: node.id == viewModel.selectedNodeID)
            },
            scale: viewport.scale,
            measure: Self.measureLabel
        )
        return ZStack {
            Canvas { context, _ in
                // Draw edges
                for edge in viewModel.edges {
                    guard let sourceNode = viewModel.nodes.first(where: { $0.id == edge.sourceID }),
                          let targetNode = viewModel.nodes.first(where: { $0.id == edge.targetID }) else { continue }

                    var path = Path()
                    path.move(to: sourceNode.position)
                    path.addLine(to: targetNode.position)

                    context.stroke(path, with: .color(Color.havenBorder), lineWidth: 1)
                }

                // Draw nodes
                for node in viewModel.nodes {
                    let nodeSize = nodeSize(for: node)
                    let rect = CGRect(
                        x: node.position.x - nodeSize / 2,
                        y: node.position.y - nodeSize / 2,
                        width: nodeSize,
                        height: nodeSize
                    )

                    let isSelected = node.id == viewModel.selectedNodeID
                    let fillColor = isSelected ? Color.havenAccent : Color.havenPrimary

                    context.fill(
                        Path(ellipseIn: rect),
                        with: .color(fillColor.opacity(0.85))
                    )
                }

                // Labels go on top, a constant size on screen, and never on top of each other
                let fontSize = GraphLabelPolicy.fontSize(scale: viewport.scale)
                for node in viewModel.nodes {
                    guard let frame = labelFrames[node.id] else { continue }
                    let isSelected = node.id == viewModel.selectedNodeID
                    context.draw(
                        Text(GraphLabelPolicy.displayTitle(node.title))
                            .font(.system(size: fontSize, weight: isSelected ? .semibold : .regular))
                            .foregroundColor(Color.havenTextPrimary),
                        at: CGPoint(x: frame.midX, y: frame.midY)
                    )
                }
            }

            // Node hit targets — same coordinate space as the canvas
            ForEach(viewModel.nodes) { node in
                // The dot and its label, so a tap on the name works and VoiceOver's frame covers both.
                let hit = GraphLabelPolicy.hitFrame(position: node.position, nodeSize: nodeSize(for: node),
                                                    label: labelFrames[node.id])

                Rectangle()
                    .fill(Color.clear)
                    .frame(width: hit.width, height: hit.height)
                    .contentShape(Rectangle())
                    .position(x: hit.midX, y: hit.midY)
                    .accessibilityLabel("\(node.title), \(node.linkCount) links")
                    .onTapGesture {
                        viewModel.selectedNodeID = node.id
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            appState.navigateTo(.noteEditor(noteID: node.id))
                        }
                    }
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                stopFollowingLayout(at: viewport)
                                if draggedNodeID != node.id {
                                    dragAnchor = CGSize(width: node.position.x - value.startLocation.x,
                                                        height: node.position.y - value.startLocation.y)
                                    draggedNodeID = node.id
                                }
                                // The gesture sits inside the scaled canvas, so its location is
                                // already in canvas units. Converting it again with the scale and
                                // offset threw the note off the screen (found 1 Dec 2026).
                                viewModel.updateNodePosition(id: node.id, position: CGPoint(
                                    x: value.location.x + dragAnchor.width,
                                    y: value.location.y + dragAnchor.height))
                            }
                            .onEnded { _ in
                                draggedNodeID = nil
                            }
                    )
            }
        }
        .frame(width: canvasSize.width, height: canvasSize.height)
    }

    // MARK: - Gestures

    private func panGesture(from viewport: Viewport) -> some Gesture {
        DragGesture()
            .onChanged { value in
                guard draggedNodeID == nil else { return }
                stopFollowingLayout(at: viewport)
                offset = CGSize(
                    width: lastOffset.width + value.translation.width,
                    height: lastOffset.height + value.translation.height
                )
            }
            .onEnded { _ in
                lastOffset = offset
            }
    }

    private func zoomGesture(from viewport: Viewport) -> some Gesture {
        MagnificationGesture()
            .onChanged { value in
                stopFollowingLayout(at: viewport)
                scale = max(GraphViewport.minScale, min(GraphViewport.maxScale, lastScale * value))
            }
            .onEnded { value in
                scale = max(GraphViewport.minScale, min(GraphViewport.maxScale, lastScale * value))
                lastScale = scale
            }
    }

    // MARK: - Helpers

    /// A title's size at a font size, as the canvas will draw it.
    private static func measureLabel(_ text: String, fontSize: CGFloat, semibold: Bool) -> CGSize {
        #if canImport(UIKit)
        let font = UIFont.systemFont(ofSize: fontSize, weight: semibold ? .semibold : .regular)
        #else
        let font = NSFont.systemFont(ofSize: fontSize, weight: semibold ? .semibold : .regular)
        #endif
        let size = (text as NSString).size(withAttributes: [.font: font])
        return CGSize(width: ceil(size.width), height: ceil(size.height))
    }

    private func nodeSize(for node: GraphNode) -> CGFloat {
        CGFloat(max(24, min(48, 24 + node.linkCount * 6)))
    }
}
