import SwiftUI

struct EditorToolbarView: View {
    var onBold: () -> Void = {}
    var onItalic: () -> Void = {}
    var onHeading: () -> Void = {}
    var onList: () -> Void = {}
    var onCheckbox: () -> Void = {}
    var onLink: () -> Void = {}
    var activeFormats: Set<MarkdownFormat> = []

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                toolbarButton("bold", label: "Bold", isActive: activeFormats.contains(.bold), action: onBold)
                    .accessibilityIdentifier("editorToolbar_button_bold")
                toolbarButton("italic", label: "Italic", isActive: activeFormats.contains(.italic), action: onItalic)
                    .accessibilityIdentifier("editorToolbar_button_italic")
                toolbarButton("textformat.size", label: "Heading", isActive: activeFormats.contains(.heading), action: onHeading)
                    .accessibilityIdentifier("editorToolbar_button_heading")
                toolbarButton("list.bullet", label: "List", isActive: activeFormats.contains(.list), action: onList)
                    .accessibilityIdentifier("editorToolbar_button_list")
                toolbarButton("checkmark.square", label: "Checkbox", action: onCheckbox)
                    .accessibilityIdentifier("editorToolbar_button_checkbox")
                toolbarButton("link", label: "Link", action: onLink)
                    .accessibilityIdentifier("editorToolbar_button_link")
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
        .background(Color.havenSurface)
        .overlay(
            Divider().background(Color.havenBorder),
            alignment: .top
        )
        // A bar, like the system's: its icons stop growing at the largest standard text size (at the
        // accessibility sizes they spilled out of their 44 pt buttons, 1 Dec 2026), and a long
        // press shows each button large instead (Large Content Viewer).
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }

    #if os(iOS)
    private let haptic = UIImpactFeedbackGenerator(style: .light)
    #endif

    private func toolbarButton(_ systemName: String, label: String, isActive: Bool = false, action: @escaping () -> Void) -> some View {
        Button {
            #if os(iOS)
            haptic.impactOccurred()
            #endif
            action()
        } label: {
            Image(systemName: systemName)
                .font(.callout.weight(.medium))
                .foregroundColor(isActive ? Color.havenAccent : Color.havenTextPrimary)
                .frame(width: 44, height: 44)
                .background(isActive ? Color.havenAccent.opacity(0.12) : Color.havenBackground)
                .clipShape(.rect(cornerRadius: 6))
        }
        .buttonStyle(ToolbarPressStyle())
        .accessibilityLabel(label)
        .accessibilityShowsLargeContentViewer {
            Label(label, systemImage: systemName)
        }
        .accessibilityAddTraits(isActive ? .isSelected : [])
    }
}

/// Scale-down press effect for toolbar buttons.
private struct ToolbarPressStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect((!reduceMotion && configuration.isPressed) ? 0.9 : 1.0)
            .animation(reduceMotion ? .none : .havenSnappy, value: configuration.isPressed)
    }
}
