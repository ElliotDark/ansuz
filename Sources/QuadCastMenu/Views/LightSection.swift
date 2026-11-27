import QuadCastKit
import SwiftUI

private extension Effect {
    var rune: String {
        switch self {
        case .solid: "ᛁ"    // isa, ice: stillness
        case .blink: "ᛊ"    // sowilo, the spark
        case .breathe: "ᚨ"  // ansuz, breath
        case .cycle: "ᛃ"    // jera, the turning year
        case .wave: "ᛚ"     // laguz, water
        }
    }
}

/// Zones, palette, effect, speed and brightness.
struct LightSection: View {
    @ObservedObject var model: Model

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            zones
            palette
            RuneRule(runes: "ᚦᚨᚱᚲᚷᚹᚺᚾᛁᛃ")
            effects
            if model.effect != .solid { speeds }
            RuneSlider(label: "Brightness", symbol: "sun.max.fill", value: $model.brightness, onDrag: model.hold)
        }
    }

    private var zones: some View {
        HStack(spacing: 6) {
            VStack(spacing: 4) {
                zoneRow(.top, rune: "ᚢ", name: "Crown", detail: "top", hex: model.top)
                zoneRow(.bottom, rune: "ᚱ", name: "Root", detail: "bottom", hex: model.bottom)
            }
            Button(action: model.toggleBound) {
                VStack(spacing: 3) {
                    Text("ᚷ").font(.system(size: 18))
                    Text(model.bound ? "BOUND" : "FREE").font(Theme.serif(8, .bold)).tracking(1)
                }
                .foregroundStyle(model.bound ? Theme.amber : Theme.faded)
                .frame(width: 48, height: 64)
                .background(Theme.night.opacity(0.4), in: RoundedRectangle(cornerRadius: 8))
                .plate(model.bound)
            }
            .buttonStyle(.plain)
            .help(model.bound ? "Both zones share one color. Click to color them apart." : "Click to give both zones one color.")
            .accessibilityLabel("Bind zones")
            .accessibilityValue(model.bound ? "on" : "off")
        }
        .opacity(model.usesColors ? 1 : 0.4)
        .disabled(!model.usesColors)
    }

    private func zoneRow(_ zone: Zone, rune: String, name: String, detail: String, hex: String) -> some View {
        let active = model.bound || model.zone == zone
        return Button { model.zone = zone } label: {
            HStack(spacing: 9) {
                Text(rune).font(.system(size: 15, weight: .bold)).foregroundStyle(Theme.amber).frame(width: 16)
                Text(name).font(Theme.serif(13)).foregroundStyle(active ? Theme.cream : Theme.faded)
                Text(detail).font(Theme.serif(10, .regular)).foregroundStyle(Theme.faded.opacity(0.8))
                Spacer()
                Text("#" + hex).font(.system(size: 10, design: .monospaced)).foregroundStyle(Theme.faded)
                Circle()
                    .fill(Color(RGB(hex) ?? .off))
                    .overlay(Circle().stroke(Theme.cream.opacity(0.7)))
                    .frame(width: 14, height: 14)
            }
            .padding(.horizontal, 10)
            .frame(height: 30)
            .plate(active)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(name), \(detail) light, \(hex)")
        .accessibilityAddTraits(active ? .isSelected : [])
    }

    private var palette: some View {
        ZStack {
            ColorWheel(
                hex: model.activeHex,
                otherHex: model.bound ? nil : (model.zone == .top ? model.bottom : model.top),
                pick: model.setColor,
                onDrag: model.hold)
                .saturation(model.usesColors && model.lightsOn ? 1 : 0.15)
                .opacity(model.usesColors ? 1 : 0.35)
                .disabled(!model.usesColors)
                .allowsHitTesting(model.usesColors)
            if !model.usesColors {
                Text("The rainbow\nweaves itself")
                    .multilineTextAlignment(.center)
                    .font(Theme.serif(13))
                    .foregroundStyle(Theme.cream)
                    .shadow(color: .black, radius: 4)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var effects: some View {
        HStack(spacing: 4) {
            ForEach(Effect.allCases, id: \.self) { effect in
                let active = model.effect == effect
                Button { model.effect = effect } label: {
                    VStack(spacing: 2) {
                        Text(effect.rune).font(.system(size: 17)).foregroundStyle(active ? Theme.amber : Theme.faded)
                        Text(effect.rawValue.capitalized).font(Theme.serif(10)).foregroundStyle(active ? Theme.cream : Theme.faded)
                    }
                    .frame(maxWidth: .infinity, minHeight: 42)
                    .plate(active)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(effect.rawValue.capitalized)
                .accessibilityAddTraits(active ? .isSelected : [])
            }
        }
    }

    private var speeds: some View {
        HStack(spacing: 4) {
            ForEach(Speed.allCases, id: \.self) { speed in
                let active = model.speed == speed
                Button { model.speed = speed } label: {
                    Text(speed.rawValue.capitalized)
                        .font(Theme.serif(11))
                        .foregroundStyle(active ? Theme.cream : Theme.faded)
                        .frame(maxWidth: .infinity, minHeight: 22)
                        .plate(active, radius: 6)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(active ? .isSelected : [])
            }
        }
        .background(Theme.night.opacity(0.4), in: RoundedRectangle(cornerRadius: 6))
    }
}
