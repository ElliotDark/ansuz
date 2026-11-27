import SwiftUI

/// Save status, power and quit, standing on a treeline.
struct PanelFooter: View {
    @ObservedObject var model: Model

    private var status: (text: String, color: Color) {
        switch model.saveState {
        case .idle: (model.lightsOn ? "Changes save by themselves" : "The lights sleep", Theme.faded)
        case .pending: ("Weaving…", Theme.amber)
        case .saving: ("Carving into the mic…", Theme.amber)
        case .saved: ("ᛉ  Kept in the mic", Theme.leaf)
        case .failed(let reason): (reason, Theme.flame)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            Text(status.text)
                .font(Theme.serif(11, .medium))
                .foregroundStyle(status.color)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 16)
                .padding(.top, 4)
            ZStack(alignment: .bottom) {
                Treeline().fill(Theme.night.opacity(0.85)).frame(height: 24)
                HStack(alignment: .bottom) {
                    Button(action: model.togglePower) {
                        Label {
                            Text(model.lightsOn ? "Douse" : "Kindle").font(Theme.serif(11))
                        } icon: {
                            Image(systemName: "flame.fill")
                        }
                        .foregroundStyle(model.lightsOn ? Theme.amber : Theme.faded)
                    }
                    .help(model.lightsOn ? "Turn the lights off" : "Turn the lights on")
                    .accessibilityLabel(model.lightsOn ? "Lights off" : "Lights on")
                    Spacer()
                    Button(action: model.quit) {
                        Text("ᚠᚨᚱᛖ →").font(.system(size: 12, weight: .semibold)).foregroundStyle(Theme.leaf)
                    }
                    .help("Quit")
                    .accessibilityLabel("Quit")
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 14)
                .padding(.bottom, 8)
                Circle()
                    .fill(Theme.ember)
                    .overlay(Circle().stroke(Theme.amber.opacity(0.5)))
                    .overlay(Text("🌲").font(.system(size: 13)))
                    .frame(width: 26, height: 26)
                    .padding(.bottom, 5)
                    .accessibilityHidden(true)
            }
            .frame(height: 38, alignment: .bottom)
        }
    }
}
