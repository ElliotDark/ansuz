import SwiftUI

/// Boxed section title: "ᛚᛁᚷᚺᛏ · LIGHT".
struct SectionTag: View {
    let runes: String
    let title: String

    var body: some View {
        HStack(spacing: 6) {
            (Text(runes.prefix(1)).foregroundColor(Theme.amber) + Text(runes.dropFirst()).foregroundColor(Theme.cream))
                .accessibilityHidden(true)
            Text("·").foregroundStyle(Theme.faded)
            Text(title).tracking(2.5).foregroundStyle(Theme.cream)
        }
        .font(Theme.serif(11, .bold))
        .padding(.horizontal, 9)
        .padding(.vertical, 4)
        .background(Theme.night.opacity(0.55), in: RoundedRectangle(cornerRadius: 3))
        .overlay(RoundedRectangle(cornerRadius: 3).stroke(Theme.amber.opacity(0.28)))
    }
}

/// Amber-edged plate behind the selected row or chip.
struct Plate: ViewModifier {
    let active: Bool
    var radius: CGFloat = 8

    func body(content: Content) -> some View {
        content
            .background(Theme.cream.opacity(active ? 0.08 : 0), in: RoundedRectangle(cornerRadius: radius))
            .overlay(RoundedRectangle(cornerRadius: radius).stroke(Theme.amber.opacity(active ? 0.42 : 0)))
            .contentShape(RoundedRectangle(cornerRadius: radius))
    }
}

extension View {
    func plate(_ active: Bool, radius: CGFloat = 8) -> some View { modifier(Plate(active: active, radius: radius)) }
}

/// Ember track with a cream rune stone for a knob.
struct RuneSlider: View {
    let label: String
    let symbol: String
    @Binding var value: Double  // 0...100
    var onDrag: (Bool) -> Void = { _ in }

    private let knob: CGFloat = 18

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: symbol)
                .font(.system(size: 11))
                .foregroundStyle(Theme.amber.opacity(0.85))
                .frame(width: 16)
                .help(label)
            GeometryReader { geometry in
                let travel = geometry.size.width - knob
                let x = travel * value / 100
                ZStack(alignment: .leading) {
                    Capsule().fill(Theme.night.opacity(0.7)).frame(height: 6)
                    Capsule()
                        .fill(LinearGradient(colors: [Theme.blood, Theme.flame], startPoint: .leading, endPoint: .trailing))
                        .frame(width: x + knob / 2, height: 6)
                    Circle()
                        .fill(Theme.cream)
                        .shadow(color: .black.opacity(0.5), radius: 3, y: 1)
                        .overlay(Text("ᚲ").font(.system(size: 10, weight: .bold)).foregroundStyle(Theme.ember))
                        .frame(width: knob, height: knob)
                        .offset(x: x)
                }
                .frame(maxHeight: .infinity)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged {
                            onDrag(true)
                            value = (min(max(($0.location.x - knob / 2) / travel, 0), 1) * 100).rounded()
                        }
                        .onEnded { _ in onDrag(false) })
            }
            .frame(height: 20)
            Text("\(Int(value))%")
                .font(Theme.serif(11)).monospacedDigit()
                .foregroundStyle(Theme.faded)
                .frame(width: 36, alignment: .trailing)
        }
        .accessibilityElement()
        .accessibilityLabel(label)
        .accessibilityValue("\(Int(value)) percent")
        .accessibilityAdjustableAction { value = min(max(value + ($0 == .increment ? 5 : -5), 0), 100) }
    }
}

/// A faint line of runes between groups.
struct RuneRule: View {
    let runes: String

    var body: some View {
        Text(runes)
            .font(.system(size: 9))
            .tracking(5)
            .foregroundStyle(Theme.amber.opacity(0.3))
            .frame(maxWidth: .infinity)
            .accessibilityHidden(true)
    }
}

/// Jagged treeline along the bottom edge.
struct Treeline: Shape {
    func path(in rect: CGRect) -> Path {
        let peaks: [CGFloat] = [0.45, 0.75, 0.35, 0.9, 0.55, 0.7, 0.3, 0.6, 0.2, 0.2, 0.65, 0.35, 0.8, 0.5, 0.95, 0.4, 0.7, 0.5]
        let step = rect.width / CGFloat(peaks.count)
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
        for (i, peak) in peaks.enumerated() {
            let x = rect.minX + step * CGFloat(i)
            path.addLine(to: CGPoint(x: x, y: rect.maxY - rect.height * peak * 0.35))
            path.addLine(to: CGPoint(x: x + step / 2, y: rect.maxY - rect.height * peak))
        }
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - rect.height * 0.2))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}
