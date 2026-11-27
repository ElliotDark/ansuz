public struct RGB: Equatable {
    public var r, g, b: UInt8

    public init(_ r: UInt8, _ g: UInt8, _ b: UInt8) {
        (self.r, self.g, self.b) = (r, g, b)
    }

    public static let off = RGB(0, 0, 0)

    static let names: [String: RGB] = [
        "red": RGB(255, 0, 0), "green": RGB(0, 255, 0), "blue": RGB(0, 0, 255),
        "white": RGB(255, 255, 255), "yellow": RGB(255, 255, 0), "cyan": RGB(0, 255, 255),
        "pink": RGB(255, 0, 255), "orange": RGB(255, 128, 0), "purple": RGB(128, 0, 255),
        "off": .off,
    ]

    /// Accepts a color name, `ff8800` or `#ff8800`.
    public init?(_ text: String) {
        let s = text.lowercased()
        if let named = RGB.names[s] {
            self = named
            return
        }
        let hex = s.hasPrefix("#") ? String(s.dropFirst()) : s
        guard hex.count == 6, hex.allSatisfy(\.isHexDigit), let v = UInt32(hex, radix: 16) else { return nil }
        self.init(UInt8(v >> 16), UInt8(v >> 8 & 0xFF), UInt8(v & 0xFF))
    }

    public func scaled(_ factor: Double) -> RGB {
        func s(_ c: UInt8) -> UInt8 { UInt8((Double(c) * min(max(factor, 0), 1)).rounded()) }
        return RGB(s(r), s(g), s(b))
    }

    public var hex: String {
        [r, g, b].map { ($0 < 16 ? "0" : "") + String($0, radix: 16) }.joined()
    }

    /// Color at a color wheel position: `turn` (0..<1) around the rim,
    /// `saturation` (0...1) from the white center outward.
    public static func wheel(turn: Double, saturation: Double) -> RGB {
        let pure = RGB.hue(turn)
        let amount = min(max(saturation, 0), 1)
        func mix(_ c: UInt8) -> UInt8 { UInt8((255 + (Double(c) - 255) * amount).rounded()) }
        return RGB(mix(pure.r), mix(pure.g), mix(pure.b))
    }

    /// Where this color sits on the wheel, ignoring how dark it is.
    public var wheelPosition: (turn: Double, saturation: Double) {
        let (red, green, blue) = (Double(r), Double(g), Double(b))
        let high = max(red, green, blue)
        let span = high - min(red, green, blue)
        guard span > 0 else { return (0, 0) }
        var sector: Double
        if high == red {
            sector = (green - blue) / span
        } else if high == green {
            sector = (blue - red) / span + 2
        } else {
            sector = (red - green) / span + 4
        }
        if sector < 0 { sector += 6 }
        return (sector / 6, span / high)
    }

    /// Fully saturated color at `turn` (0..<1, wraps) on the hue wheel.
    public static func hue(_ turn: Double) -> RGB {
        let h = (turn - turn.rounded(.down)) * 6
        func channel(_ offset: Double) -> UInt8 {
            let k = (offset + h).truncatingRemainder(dividingBy: 6)
            return UInt8((255 * (1 - max(0, min(k, 4 - k, 1)))).rounded())
        }
        return RGB(channel(5), channel(3), channel(1))
    }
}
