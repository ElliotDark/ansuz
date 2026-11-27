import SwiftUI

/// Microphone mute and gain.
struct VoiceSection: View {
    @ObservedObject var model: Model

    @ViewBuilder var body: some View {
        if let muted = model.muted {
            Button(action: model.toggleMute) {
                HStack(spacing: 10) {
                    Image(systemName: muted ? "mic.slash.fill" : "mic.fill")
                        .foregroundStyle(muted ? Theme.blood : Theme.leaf)
                        .frame(width: 18)
                    Text("HyperX QuadCast S").font(Theme.serif(13)).foregroundStyle(Theme.cream)
                    Spacer()
                    Text(muted ? "HUSHED" : "LIVE")
                        .font(Theme.serif(9, .bold)).tracking(1)
                        .foregroundStyle(muted ? Theme.flame : Theme.leaf)
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background((muted ? Theme.blood : Theme.leaf).opacity(0.18), in: Capsule())
                }
                .padding(.horizontal, 10)
                .frame(height: 32)
                .plate(true)
            }
            .buttonStyle(.plain)
            .help(muted ? "Click to unmute" : "Click to mute")
            .accessibilityLabel(muted ? "Unmute microphone" : "Mute microphone")
        }
        if let gain = model.gain {
            RuneSlider(label: "Microphone gain", symbol: "waveform", value: Binding(get: { Double(gain) }, set: { model.setGain(Int($0)) }))
        }
        if model.gain == nil, model.muted == nil {
            Text("The microphone is silent: not found").font(Theme.serif(12)).foregroundStyle(Theme.faded)
        }
    }
}
