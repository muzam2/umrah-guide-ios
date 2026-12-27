import SwiftUI

struct UmrahPalette {
    let background: Color
    let surface: Color
    let surfaceVariant: Color
    let primary: Color
    let onPrimary: Color
    let primaryContainer: Color
    let onPrimaryContainer: Color
    let gold: Color
    let goldContainer: Color
    let onGoldContainer: Color
    let textPrimary: Color
    let textSecondary: Color
    let outline: Color

    static let light = UmrahPalette(
        background: Color(hex: 0xFAF8F4),
        surface: Color(hex: 0xFFFFFF),
        surfaceVariant: Color(hex: 0xF2EFE8),
        primary: Color(hex: 0x1F5E4B),
        onPrimary: Color.white,
        primaryContainer: Color(hex: 0xDCEEE7),
        onPrimaryContainer: Color(hex: 0x10382C),
        gold: Color(hex: 0xB3832D),
        goldContainer: Color(hex: 0xFBF3E1),
        onGoldContainer: Color(hex: 0x5A3F0B),
        textPrimary: Color(hex: 0x1C1B18),
        textSecondary: Color(hex: 0x615D55),
        outline: Color(hex: 0xE2DDD2)
    )

    static let dark = UmrahPalette(
        background: Color(hex: 0x101312),
        surface: Color(hex: 0x181D1B),
        surfaceVariant: Color(hex: 0x212825),
        primary: Color(hex: 0x68B89B),
        onPrimary: Color(hex: 0x0A241B),
        primaryContainer: Color(hex: 0x1A3A2F),
        onPrimaryContainer: Color(hex: 0xCDEEE1),
        gold: Color(hex: 0xD9AE5F),
        goldContainer: Color(hex: 0x332917),
        onGoldContainer: Color(hex: 0xF5DCAA),
        textPrimary: Color(hex: 0xF1EEE8),
        textSecondary: Color(hex: 0xA7A39A),
        outline: Color(hex: 0x2E3633)
    )
}

extension Color {
    init(hex: UInt32) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}
