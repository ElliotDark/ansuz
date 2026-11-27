import XCTest
@testable import QuadCastKit

final class ProtocolTests: XCTestCase {
    private let frame = Frame(top: RGB(1, 2, 3), bottom: RGB(4, 5, 6))

    /// A report with the given bytes set and zeros elsewhere.
    private func report(_ bytes: [Int: UInt8]) -> Wire.Report {
        var r = Wire.Report(repeating: 0, count: 64)
        for (index, value) in bytes { r[index] = value }
        return r
    }

    func testLiveFrameIsColorsThenApply() {
        let colors = report([0: 0x81, 1: 1, 2: 2, 3: 3, 4: 0x81, 5: 4, 6: 5, 7: 6])
        let apply = report([0: 0x04, 1: 0xF2, 8: 1])
        XCTAssertEqual(Wire.live(frame), [colors, apply])
    }

    func testSaveSequenceForOneFrame() {
        let reports = Wire.save([frame])
        XCTAssertEqual(reports, [
            report([0: 0x04, 1: 0x53, 7: 1]),
            Wire.live(frame)[0],
            report([0: 0x04, 1: 0x02]),
            report([0: 0x04, 1: 0x23, 7: 1]),
            report([0: 0x08, 59: 0x28, 60: 1, 62: 0xAA, 63: 0x55]),
            report([0: 0x04, 1: 0x02]),
        ] + Wire.live(frame))
    }

    func testEightFramesShareAPacket() {
        let eight = Wire.save(Array(repeating: frame, count: 8))
        let nine = Wire.save(Array(repeating: frame, count: 9))
        XCTAssertEqual(eight[0][7], 1)
        XCTAssertEqual(nine[0][7], 2)
        XCTAssertEqual(nine.count, eight.count + 1)
        XCTAssertEqual(Array(eight[1][56...]), [0x81, 1, 2, 3, 0x81, 4, 5, 6])
    }

    func testLongestAnimationFits() {
        let reports = Wire.save(Array(repeating: frame, count: Wire.maxFrames))
        XCTAssertTrue(reports.allSatisfy { $0.count == Wire.reportLength })
        XCTAssertEqual(reports[0][7], 32)
    }
}
