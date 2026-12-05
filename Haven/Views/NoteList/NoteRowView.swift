import SwiftUI

struct NoteRowView: View {
    let note: Note
    var folderName: String? = nil

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// At the accessibility text sizes the folder chip goes on its own line under the title and the
    /// title may wrap: side by side, the title shrank to "Lisbo…" and the chip broke mid-word
    /// ("Trav / el"), which the accessibility audit reported as clipped text (1 Dec 2026).
    private var stacked: Bool { dynamicTypeSize.isAccessibilitySize }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            if stacked {
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    titleLine
                    folderChip
                }
            } else {
                HStack {
                    titleLine
                    Spacer()
                    folderChip
                }
            }

            if !note.bodyPlaintext.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                preview
            }

            Text(note.updatedAt, style: .relative)
                .font(.caption2)
                .foregroundColor(Color.havenTextSecondary)
        }
        .padding(.vertical, Spacing.sm)
        .accessibilityElement(children: .combine)
    }

    /// The longest cut of the note that fits in two lines, ending on a whole word and "…". It used to
    /// be the whole note with a two-line limit: every preview was cut off mid-text, which the
    /// accessibility audit reported as "text may be clipped" (with no element, as the row is one
    /// combined element), and VoiceOver read each row's whole note (5 Dec 2026).
    private var preview: some View {
        let excerpts = PreviewExcerpt.candidates(for: note.bodyPlaintext)
        return TwoLineCap {
            Text(verbatim: "A\nA").hidden() // two lines of the same font, at any text size
            ViewThatFits(in: .vertical) {
                ForEach(excerpts.indices, id: \.self) { index in
                    Text(excerpts[index])
                        // Only the last, a single word, could still be too long for two lines.
                        .lineLimit(index == excerpts.count - 1 ? 2 : nil)
                }
            }
        }
        .font(.havenCaption)
        .foregroundColor(Color.havenTextSecondary)
    }

    private var titleLine: some View {
        HStack {
            if note.isPinned {
                Image(systemName: "pin.fill")
                    .font(.caption2)
                    .foregroundColor(Color.havenAccent)
                    .transition(.scale.combined(with: .opacity))
                    .accessibilityLabel("Pinned")
            }
            Text(note.title.isEmpty ? "Untitled" : note.title)
                .font(.havenBody.weight(.medium))
                .foregroundColor(Color.havenTextPrimary)
                .lineLimit(stacked ? 3 : 1)
        }
    }

    @ViewBuilder
    private var folderChip: some View {
        if let folderName = folderName {
            HStack(spacing: 3) {
                Image(systemName: "folder.fill")
                    .font(.caption2)
                Text(folderName)
                    .font(.caption2)
                    .lineLimit(1)
            }
            // Full strength: at 85% this small text was about 3.6:1 on the chip, under the
            // 4.5:1 small text needs (accessibility audit, 1 Dec 2026). Now about 4.8:1.
            .foregroundColor(Color.havenPrimary)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(Color.havenPrimary.opacity(0.08))
            .clipShape(.rect(cornerRadius: CornerRadius.xs))
            .fixedSize()
        }
    }
}

/// Offers its second view at most the height of its first (a hidden two-line text in the same
/// font), and takes the size the second view needs: one line for a short note, two at most.
private struct TwoLineCap: Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard subviews.count == 2 else { return .zero }
        return subviews[1].sizeThatFits(capped(proposal.width, subviews))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count == 2 else { return }
        // Hidden, but at its own size: squeezed to nothing, it read as clipped text to the audit.
        subviews[0].place(at: bounds.origin, proposal: ProposedViewSize(width: bounds.width, height: nil))
        subviews[1].place(at: bounds.origin, proposal: capped(bounds.width, subviews))
    }

    private func capped(_ width: CGFloat?, _ subviews: Subviews) -> ProposedViewSize {
        let twoLines = subviews[0].sizeThatFits(ProposedViewSize(width: width, height: nil)).height
        return ProposedViewSize(width: width, height: twoLines + 1) // + 1: rounding, far below a third line
    }
}

/// Cuts of a note's text for its preview in the list.
enum PreviewExcerpt {
    /// The text itself, then shorter and shorter cuts of it, each ending on a whole word with "…",
    /// longest first. Only the first `limit` characters count: more never fits in two lines.
    static func candidates(for text: String, limit: Int = 280) -> [String] {
        let text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return [] }
        var cuts: [String] = []
        if text.count <= limit { cuts.append(text) }

        let head = text.prefix(limit + 1)
        var wordEnds: [Substring.Index] = []
        var previousIsSpace = true
        for index in head.indices {
            let isSpace = head[index].isWhitespace
            if isSpace && !previousIsSpace { wordEnds.append(index) }
            previousIsSpace = isSpace
        }
        for end in wordEnds.reversed() {
            var cut = String(head[..<end])
            while let last = cut.last, ",;:.-–—".contains(last) { cut.removeLast() }
            if !cut.isEmpty { cuts.append(cut + "…") }
        }
        if cuts.isEmpty { cuts.append(String(text.prefix(limit)) + "…") }
        return cuts
    }
}
