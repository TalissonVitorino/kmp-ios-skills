import SwiftUI
import UIKit

/// Color tokens. The token names (background, onBackground, primary, error, done) and their
/// hex values are mirrored 1:1 in androidApp/.../theme/Theme.kt; keep the two files in sync.
enum AppColor {
    static let background = Color(light: 0xFFFFFF, dark: 0x121212)
    static let onBackground = Color(light: 0x1B1B1F, dark: 0xE6E1E5)
    static let primary = Color(light: 0x3D5AFE, dark: 0x8C9EFF)
    static let error = Color(light: 0xB3261E, dark: 0xF2B8B5)
    static let done = Color(light: 0x2E7D32, dark: 0x81C784)
}

extension Color {
    /// A color that resolves to `light` or `dark` (0xRRGGBB) with the system appearance.
    init(light: UInt32, dark: UInt32) {
        self.init(UIColor { traits in
            UIColor(hex: traits.userInterfaceStyle == .dark ? dark : light)
        })
    }
}

private extension UIColor {
    convenience init(hex: UInt32) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}

extension Color {
    static let sys = Color(.systemBackground)
    static let raw = Color(red: 0.1, green: 0.2, blue: 0.3)
    static let ui = Color(uiColor: .label)
}
