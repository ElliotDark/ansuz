import QuadCastKit
import SwiftUI

/// Round palette inside a ring of runes. The large marker is the zone being
/// edited; the small one shows where the other zone sits.
struct ColorWheel: View {
    let hex: String
    let otherHex: String?
    let pick: (String) -> Void
    let onDrag: (Bool) -> Void

    private let size: CGFloat = 196
    private let radius: CGFloat = 74
    private static let ring = Array("ᚠᚢᚦᚨᚱᚲᚷᚹᚺᚾᛁᛃᛇᛈᛉᛊᛏᛒᛖᛗᛚᛜᛞᛟ")

    var body: some View {
        ZStack {
            Circle().stroke(Theme.amber.opacity(0.18)).frame(width: size - 2)
            ForEach(Array(Self.ring.enumerated()), id: \.offset) { index, rune in
                Text(String(rune))
                    .font(.system(size: 10))
                    .foregroundStyle(Theme.amber.opacity(0.6))
                    .offset(y: -(radius + 14))
                    .rotationEffect(.degrees(Double(index) / Double(Self.ring.count) * 360))
            }
            .accessibilityHidden(true)

            disc
            if let otherHex { marker(otherHex, diameter: 10, line: 1.5) }
            marker(hex, diameter: 20, line: 2.5)
        }
        .frame(width: size, height: size)
        .contentShape(Circle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { drag in
                    onDrag(true)
                    let dx = drag.location.x - size / 2
                    let dy = drag.location.y - size / 2
                    // Screen y grows downward, so angles run clockwise like the gradient.
                    let turn = (atan2(dy, dx) / (2 * .pi) + 1).truncatingRemainder(dividingBy: 1)
                    pick(RGB.wheel(turn: turn, saturation: min(hypot(dx, dy) / radius, 1)).hex)
                }
                .onEnded { _ in onDrag(false) })
        .accessibilityElement()
        .accessibilityLabel("Color wheel")
        .accessibilityValue(hex)
        .accessibilityAdjustableAction { direction in
            let position = (RGB(hex) ?? .off).wheelPosition
            let step = direction == .increment ? 1.0 / 24 : -1.0 / 24
            pick(RGB.wheel(turn: position.turn + step, saturation: max(position.saturation, 1)).hex)
        }
    }

    private var disc: some View {
        Circle()
            .fill(AngularGradient(colors: (0 ... 6).map { Color(RGB.hue(Double($0) / 6)) }, center: .center))
            .overlay(Circle().fill(RadialGradient(colors: [.white, .white.opacity(0)], center: .center, startRadius: 0, endRadius: radius)))
            .overlay(Circle().stroke(Theme.night, lineWidth: 3))
            .overlay(Circle().inset(by: -2.5).stroke(Theme.amber.opacity(0.55)))
            .frame(width: radius * 2, height: radius * 2)
    }

    private func marker(_ hex: String, diameter: CGFloat, line: CGFloat) -> some View {
        let rgb = RGB(hex) ?? .off
        let position = rgb.wheelPosition
        let angle = position.turn * 2 * .pi
        return Circle()
            .fill(Color(rgb))
            .overlay(Circle().stroke(Theme.cream, lineWidth: line))
            .shadow(color: .black.opacity(0.6), radius: 3)
            .frame(width: diameter, height: diameter)
            .offset(x: cos(angle) * radius * position.saturation, y: sin(angle) * radius * position.saturation)
            .allowsHitTesting(false)
    }
}
