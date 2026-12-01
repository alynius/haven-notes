import SwiftUI

/// A selectable sidebar row: icon, name and note count (All Notes, a folder, a tag).
///
/// While the sidebar has focus (iPad with a keyboard, Mac), the system fills the selected row
/// with the list's tint and turns the row white. It does that only for its own styles: icons set
/// with `foregroundColor` stayed as they were, so the All Notes icon vanished (brown on brown)
/// and counts were dark on brown (found 1 Dec 2026). SwiftUI doesn't tell the row about that fill
/// (backgroundProminence stays .standard on iPadOS 27), so the row leaves it to the list: the icon
/// keeps the list's own icon style and gets its colour as a tint, and the selected row's count
/// uses `.secondary`. Both turn white on the fill and keep their colours everywhere else.
struct SidebarRowLabel: View {
    let title: String
    let systemImage: String
    /// The icon's colour (a folder's colour, the brand brown, the celadon of tags).
    let iconTint: Color
    let count: Int
    let isSelected: Bool

    var body: some View {
        Label {
            HStack {
                Text(title)
                    .font(.havenBody)
                Spacer()
                Text("\(count)")
                    .font(.havenCaption)
                    .foregroundStyle(isSelected ? AnyShapeStyle(.secondary) : AnyShapeStyle(Color.havenTextSecondary))
            }
        } icon: {
            Image(systemName: systemImage)
                .tint(iconTint)
        }
    }
}
