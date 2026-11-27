public struct Frame: Equatable {
    public var top, bottom: RGB

    public init(top: RGB, bottom: RGB) {
        (self.top, self.bottom) = (top, bottom)
    }
}

public enum Speed: String, CaseIterable {
    case slow, normal, fast

    /// Frames per loop of an animated effect.
    public var length: Int {
        switch self {
        case .slow: 128
        case .normal: 64
        case .fast: 32
        }
    }
}

public enum Effect: String, CaseIterable {
    case solid, blink, breathe, cycle, wave

    /// One loop of the animation. `length` is ignored for `solid`.
    public func frames(top: RGB, bottom: RGB, length: Int, brightness: Double) -> [Frame] {
        let n = self == .solid ? 1 : min(max(length, 2), Wire.maxFrames)
        return (0 ..< n).map { i in
            let t = Double(i) / Double(n)
            var f = Frame(top: top, bottom: bottom)
            var level = 1.0
            switch self {
            case .solid: break
            case .blink: level = i < n / 2 ? 1 : 0
            case .breathe:
                let ramp = 1 - abs(2 * t - 1)
                level = ramp * ramp
            case .cycle: f = Frame(top: .hue(t), bottom: .hue(t))
            case .wave: f = Frame(top: .hue(t), bottom: .hue(t + 1.0 / 6))
            }
            return Frame(top: f.top.scaled(level * brightness), bottom: f.bottom.scaled(level * brightness))
        }
    }
}
