import SwiftUI

/// Winter-forest look: moss fading into embers, cream ink, amber accents.
enum Theme {
    static let moss = Color(0x2A3B2F)
    static let bark = Color(0x1E221A)
    static let ember = Color(0x2E190C)
    static let night = Color(0x120B06)
    static let cream = Color(0xEADFC4)
    static let faded = Color(0xA59C86)
    static let amber = Color(0xE8963C)
    static let flame = Color(0xE27A32)
    static let blood = Color(0xA32F22)
    static let leaf = Color(0x6BA855)

    static func serif(_ size: CGFloat, _ weight: Font.Weight = .semibold) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }
}

extension Color {
    init(_ value: UInt32) {
        self.init(
            .sRGB, red: Double(value >> 16 & 0xFF) / 255,
            green: Double(value >> 8 & 0xFF) / 255, blue: Double(value & 0xFF) / 255)
    }
}
