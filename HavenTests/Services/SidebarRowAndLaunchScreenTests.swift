import XCTest
import SwiftUI
@testable import Haven

/// Found 1 Dec 2026 while capturing the iPad screenshots: in a focused sidebar the selected row's
/// icon vanished (brown on the brown selection) and its count was dark on brown; at night the
/// selection was light amber under white text; and the launch screen was plain white.
///
/// The focused fill itself only appears with keyboard focus, which a unit test can't give a list,
/// so it was checked by eye on the iPad simulator. These tests hold the pieces it rests on.
@MainActor
final class SidebarRowAndLaunchScreenTests: XCTestCase {

    // MARK: - Sidebar rows

    /// A sidebar list with one row, drawn in a real window so the list styles its icons.
    private func renderSidebar(iconTint: Color, style: UIUserInterfaceStyle) throws -> RenderedImage {
        let list = List {
            SidebarRowLabel(title: "Kitchen", systemImage: "folder.fill", iconTint: iconTint,
                            count: 5, isSelected: false)
        }
        .listStyle(.sidebar)
        .tint(Color.havenSelection) // as SidebarView sets it
        let host = UIHostingController(rootView: list)
        // A window has to belong to the app's scene to draw.
        let scene = try XCTUnwrap(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        window.frame = CGRect(x: 0, y: 0, width: 360, height: 200)
        window.overrideUserInterfaceStyle = style
        window.rootViewController = host
        window.makeKeyAndVisible()
        for _ in 0..<5 {
            host.view.setNeedsLayout()
            host.view.layoutIfNeeded()
            RunLoop.main.run(until: Date().addingTimeInterval(0.05))
        }
        let image = UIGraphicsImageRenderer(bounds: window.bounds).image { _ in
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
        }
        window.isHidden = true
        return try RenderedImage(XCTUnwrap(image.cgImage), scale: image.scale)
    }

    func testRowIconsKeepTheirOwnColour() throws {
        // A red folder keeps its red, not the list's selection brown.
        let folder = try renderSidebar(iconTint: XCTUnwrap(Color(hex: "#E74C3C")), style: .light)
        XCTAssertGreaterThan(folder.pixels(near: (0xE7, 0x4C, 0x3C)), 30, "the folder icon lost its colour")
        // All Notes keeps the brand colour: lamplight amber at night, where the selection is darker.
        let allNotes = try renderSidebar(iconTint: Color.havenPrimary, style: .dark)
        XCTAssertGreaterThan(allNotes.pixels(near: (0xD9, 0xA8, 0x66)), 30, "the All Notes icon lost its amber at night")
    }

    func testWhiteTextIsReadableOnTheSelection() {
        // The system sets the selected row white; the fill under it must carry that by day and night.
        for style in [UIUserInterfaceStyle.light, .dark] {
            let fill = UIColor(Color.havenSelection).resolvedColor(with: UITraitCollection(userInterfaceStyle: style))
            XCTAssertGreaterThanOrEqual(contrast(.white, fill), 4.5, "white on the \(style == .dark ? "night" : "day") selection")
        }
    }

    // MARK: - Launch screen

    func testLaunchScreenUsesThePaperBackground() throws {
        let launch = try XCTUnwrap(Bundle.main.object(forInfoDictionaryKey: "UILaunchScreen") as? [String: Any])
        let name = try XCTUnwrap(launch["UIColorName"] as? String,
                                 "the launch screen has no background colour, so iOS shows white")
        let color = try XCTUnwrap(UIColor(named: name, in: .main, compatibleWith: nil), "no colour set named \(name)")
        XCTAssertEqual(hex(color.resolvedColor(with: UITraitCollection(userInterfaceStyle: .light))), 0xF4ECE0)
        XCTAssertEqual(hex(color.resolvedColor(with: UITraitCollection(userInterfaceStyle: .dark))), 0x221A13)
    }

    // MARK: - Helpers

    private func hex(_ color: UIColor) -> Int {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        color.getRed(&r, green: &g, blue: &b, alpha: &a)
        return Int((r * 255).rounded()) << 16 | Int((g * 255).rounded()) << 8 | Int((b * 255).rounded())
    }

    private func contrast(_ a: UIColor, _ b: UIColor) -> Double {
        func luminance(_ c: UIColor) -> Double {
            var r: CGFloat = 0, g: CGFloat = 0, bl: CGFloat = 0, al: CGFloat = 0
            c.getRed(&r, green: &g, blue: &bl, alpha: &al)
            func lin(_ v: CGFloat) -> Double { let v = Double(v); return v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4) }
            return 0.2126 * lin(r) + 0.7152 * lin(g) + 0.0722 * lin(bl)
        }
        let (l1, l2) = (luminance(a), luminance(b))
        return (max(l1, l2) + 0.05) / (min(l1, l2) + 0.05)
    }
}

/// An RGBA copy of a rendered image.
private struct RenderedImage {
    let width: Int, height: Int, scale: CGFloat
    private var data: [UInt8]

    init(_ image: CGImage, scale: CGFloat) {
        width = image.width
        height = image.height
        self.scale = scale
        data = [UInt8](repeating: 0, count: width * height * 4)
        let context = CGContext(data: &data, width: width, height: height, bitsPerComponent: 8,
                                bytesPerRow: width * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
    }

    /// How many pixels are within `tolerance` of a colour on each channel.
    func pixels(near rgb: (Int, Int, Int), tolerance: Int = 24) -> Int {
        var count = 0
        for i in stride(from: 0, to: data.count, by: 4)
        where abs(Int(data[i]) - rgb.0) <= tolerance && abs(Int(data[i + 1]) - rgb.1) <= tolerance
            && abs(Int(data[i + 2]) - rgb.2) <= tolerance {
            count += 1
        }
        return count
    }
}
