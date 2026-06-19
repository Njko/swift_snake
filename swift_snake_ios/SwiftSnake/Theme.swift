import SwiftUI

enum Theme {
    // Backgrounds
    static let background     = Color(hex: "#1a1a2e")
    static let gridLine       = Color(hex: "#16213e")

    // Snake
    static let snakeHead      = Color(hex: "#38b28a")
    static let snakeBody      = Color(hex: "#4ecca3")
    static let snakeEye       = Color(hex: "#1a1a2e")

    // Food
    static let foodBody       = Color(hex: "#e94560")
    static let foodHighlight  = Color(hex: "#ff7a8a")
    static let foodStem       = Color(hex: "#7a4f3a")

    // UI
    static let accent         = Color(hex: "#4ecca3")
    static let text           = Color.white
    static let textDim        = Color.white.opacity(0.6)
    static let overlayBG      = Color(hex: "#1a1a2e").opacity(0.92)
    static let buttonActive   = Color(hex: "#38b28a")
    static let buttonInactive = Color(hex: "#16213e")
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255,
                            (int >> 8) * 17,
                            (int >> 4 & 0xF) * 17,
                            (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255,
                            int >> 16,
                            int >> 8 & 0xFF,
                            int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24,
                            int >> 16 & 0xFF,
                            int >> 8  & 0xFF,
                            int       & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red:     Double(r) / 255,
            green:   Double(g) / 255,
            blue:    Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
