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

            if !note.bodyPlaintext.isEmpty {
                Text(note.bodyPlaintext)
                    .font(.havenCaption)
                    .foregroundColor(Color.havenTextSecondary)
                    .lineLimit(2)
            }

            Text(note.updatedAt, style: .relative)
                .font(.caption2)
                .foregroundColor(Color.havenTextSecondary)
        }
        .padding(.vertical, Spacing.sm)
        .accessibilityElement(children: .combine)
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
