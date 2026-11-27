/// Wire format of the QuadCast S lighting controller.
/// Every message is a 64-byte HID feature report (report ID 0).
public enum Wire {
    public static let reportLength = 64
    public static let framesPerReport = 8
    public static let maxFrames = 255

    public typealias Report = [UInt8]

    /// Up to eight frames, 8 bytes each: 81 R G B (top) 81 R G B (bottom).
    static func colors(_ frames: ArraySlice<Frame>) -> Report {
        precondition(frames.count <= framesPerReport)
        var r = Report(repeating: 0, count: reportLength)
        for (i, f) in frames.enumerated() {
            r.replaceSubrange(i * 8 ..< i * 8 + 8, with: [
                0x81, f.top.r, f.top.g, f.top.b,
                0x81, f.bottom.r, f.bottom.g, f.bottom.b,
            ])
        }
        return r
    }

    static func command(_ code: UInt8, _ p1: UInt8 = 0, _ p2: UInt8 = 0) -> Report {
        var r = Report(repeating: 0, count: reportLength)
        r[0] = 0x04
        r[1] = code
        r[7] = p1
        r[8] = p2
        return r
    }

    static let apply = command(0xF2, 0, 1)

    static func trailer(frameCount: UInt8) -> Report {
        var r = Report(repeating: 0, count: reportLength)
        r[0] = 0x08
        r[59] = 0x28
        r[60] = frameCount
        r[62] = 0xAA
        r[63] = 0x55
        return r
    }

    /// Shows one frame now. The mic reverts to its stored effect unless
    /// this is repeated at least every 50 ms.
    public static func live(_ frame: Frame) -> [Report] {
        [colors([frame][...]), apply]
    }

    /// Stores an animation in the microphone.
    public static func save(_ frames: [Frame]) -> [Report] {
        precondition(!frames.isEmpty && frames.count <= maxFrames)
        let chunks = stride(from: 0, to: frames.count, by: framesPerReport).map {
            frames[$0 ..< min($0 + framesPerReport, frames.count)]
        }
        return [command(0x53, UInt8(chunks.count))]
            + chunks.map(colors)
            + [command(0x02), command(0x23, 1), trailer(frameCount: UInt8(frames.count)), command(0x02)]
            + live(frames[0])
    }
}
