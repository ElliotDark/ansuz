import XCTest
@testable import QuadCastKit

final class ColorTests: XCTestCase {
    func testParsesNamesAndHex() {
        XCTAssertEqual(RGB("blue"), RGB(0, 0, 255))
        XCTAssertEqual(RGB("#FF8800"), RGB(255, 136, 0))
        XCTAssertEqual(RGB("0a0b0c"), RGB(10, 11, 12))
    }

    func testRejectsBadText() {
        for text in ["", "nope", "ff88", "ff88001", "gg0000", "+12345"] {
            XCTAssertNil(RGB(text), text)
        }
    }

    func testHexRoundTrip() {
        XCTAssertEqual(RGB(10, 0, 255).hex, "0a00ff")
        XCTAssertEqual(RGB(RGB(10, 0, 255).hex), RGB(10, 0, 255))
    }

    func testHueCorners() {
        XCTAssertEqual(RGB.hue(0), RGB(255, 0, 0))
        XCTAssertEqual(RGB.hue(1.0 / 3), RGB(0, 255, 0))
        XCTAssertEqual(RGB.hue(2.0 / 3), RGB(0, 0, 255))
        XCTAssertEqual(RGB.hue(1), RGB(255, 0, 0))
    }

    func testWheelPositionRoundTrip() {
        for step in 0 ..< 12 {
            let turn = Double(step) / 12
            let position = RGB.wheel(turn: turn, saturation: 0.5).wheelPosition
            XCTAssertEqual(position.turn, turn, accuracy: 0.01)
            XCTAssertEqual(position.saturation, 0.5, accuracy: 0.01)
        }
    }

    func testWheelCenterIsWhite() {
        XCTAssertEqual(RGB.wheel(turn: 0.4, saturation: 0), RGB(255, 255, 255))
        XCTAssertEqual(RGB(255, 255, 255).wheelPosition.saturation, 0)
    }
}

final class EffectTests: XCTestCase {
    private func frames(_ effect: Effect, length: Int = 64, brightness: Double = 1) -> [Frame] {
        effect.frames(top: RGB(200, 0, 0), bottom: RGB(0, 0, 200), length: length, brightness: brightness)
    }

    func testEveryEffectFitsTheDevice() {
        for effect in Effect.allCases {
            for length in [0, 1, 32, 64, 128, 10_000] {
                let count = frames(effect, length: length).count
                XCTAssertTrue((1 ... Wire.maxFrames).contains(count), "\(effect) \(length)")
            }
        }
    }

    func testSolidIsOneFrameWithBothColors() {
        XCTAssertEqual(frames(.solid), [Frame(top: RGB(200, 0, 0), bottom: RGB(0, 0, 200))])
    }

    func testBrightnessScales() {
        XCTAssertEqual(frames(.solid, brightness: 0.5)[0].top, RGB(100, 0, 0))
        XCTAssertEqual(frames(.solid, brightness: 0)[0].top, .off)
    }

    func testBreatheStartsDarkAndPeaksHalfway() {
        let loop = frames(.breathe)
        XCTAssertEqual(loop[0].top, .off)
        XCTAssertEqual(loop[32].top, RGB(200, 0, 0))
    }

    func testBlinkIsHalfDark() {
        XCTAssertEqual(frames(.blink).filter { $0.top == .off }.count, 32)
    }
}
