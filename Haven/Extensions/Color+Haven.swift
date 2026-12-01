import SwiftUI

extension Color {
    /// Construct a Color from a "#RRGGBB" hex string. Returns nil for invalid input.
    init?(hex: String) {
        var s = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if s.hasPrefix("#") { s.removeFirst() }
        guard s.count == 6, let value = UInt32(s, radix: 16) else { return nil }
        self.init(
            .sRGB,
            red: Double((value >> 16) & 0xff) / 255,
            green: Double((value >> 8) & 0xff) / 255,
            blue: Double(value & 0xff) / 255,
            opacity: 1
        )
    }

    /// A color with one value for light mode and one for dark mode, on iOS and macOS.
    /// Values are "RRGGBB" hex.
    static func haven(light: UInt32, dark: UInt32) -> Color {
        func rgb(_ v: UInt32) -> (CGFloat, CGFloat, CGFloat) {
            (CGFloat((v >> 16) & 0xff) / 255, CGFloat((v >> 8) & 0xff) / 255, CGFloat(v & 0xff) / 255)
        }
        let l = rgb(light), d = rgb(dark)
        #if os(iOS)
        return Color(UIColor { trait in
            let c = trait.userInterfaceStyle == .dark ? d : l
            return UIColor(red: c.0, green: c.1, blue: c.2, alpha: 1)
        })
        #elseif os(macOS)
        return Color(NSColor(name: nil) { appearance in
            let c = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua ? d : l
            return NSColor(red: c.0, green: c.1, blue: c.2, alpha: 1)
        })
        #endif
    }

    // Palette "Paper and espresso", chosen by the owner on 30 Nov 2026 (design/brand/brand.md).
    // Every text color is 4.5:1 or better on the background and the surface, light and dark.

    // MARK: - Brand
    /// Brown by day, lamplight amber at night: buttons, selection, headings.
    static var havenPrimary: Color { .haven(light: 0x7A5C33, dark: 0xD9A866) }
    /// Deep celadon by day, light celadon at night: links, sidebar icons, the cursor.
    static var havenAccent: Color { .haven(light: 0x3F6B5E, dark: 0x8FBFB2) }
    /// Text and icons on a havenPrimary fill (white by day, espresso on amber at night).
    static var havenOnPrimary: Color { .haven(light: 0xFFFFFF, dark: 0x221A13) }
    /// The fill behind the selected row of a focused sidebar, where the system sets the row's text
    /// white. At night havenPrimary is light amber (white on it is 2.2:1), so the fill stays a
    /// darker brown: white on it is 6.2:1 by day (#7A5C33) and 5.0:1 at night (#8A6A3C).
    static var havenSelection: Color { .haven(light: 0x7A5C33, dark: 0x8A6A3C) }
    /// Text and icons on a havenAccent fill.
    static var havenOnAccent: Color { .haven(light: 0xFFFFFF, dark: 0x221A13) }

    // MARK: - Backgrounds
    /// Cream paper by day, espresso at night.
    static var havenBackground: Color { .haven(light: 0xF4ECE0, dark: 0x221A13) }
    /// Cards, sheets and grouped lists.
    static var havenSurface: Color { .haven(light: 0xFBF6EE, dark: 0x2E241B) }

    // MARK: - Text
    static var havenTextPrimary: Color { .haven(light: 0x2B2118, dark: 0xF4ECE0) }
    static var havenTextSecondary: Color { .haven(light: 0x5B4A3C, dark: 0xC9B9A6) }

    // MARK: - Borders
    static var havenBorder: Color { .haven(light: 0xD9CCB8, dark: 0x4A3C2E) }
}
