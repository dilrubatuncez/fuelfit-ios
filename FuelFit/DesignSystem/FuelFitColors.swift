import SwiftUI

extension Color {
    static let forestDark = Color(hex: "#2d3a2e")
    static let warmGold = Color(hex: "#c8a96e")
    static let activeCoral = Color(hex: "#d4695a")
    static let recoveryLav = Color(hex: "#7b6fa0")
    static let creamBase = Color(hex: "#f5f2ec")
    static let charcoal = Color(hex: "#2d2d2a")

    static let ffBackground = Color.charcoal
    static let ffSurface = Color.forestDark
    static let ffAccent = Color.warmGold
    static let ffPrimary = Color.activeCoral
    static let ffSecondary = Color.recoveryLav
    static let ffText = Color.creamBase
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
