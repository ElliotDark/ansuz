import SwiftUI

/// Start-at-login switch.
struct LoginRow: View {
    @ObservedObject var model: Model

    var body: some View {
        let on = model.startsAtLogin == .enabled
        let waiting = model.startsAtLogin == .requiresApproval
        return Button(action: model.toggleStartAtLogin) {
            HStack(spacing: 10) {
                Text("ᛟ")  // othala, home
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(on ? Theme.amber : Theme.faded)
                    .frame(width: 18)
                Text("Wake with the Mac").font(Theme.serif(12)).foregroundStyle(on ? Theme.cream : Theme.faded)
                Spacer()
                Text(waiting ? "APPROVE…" : on ? "ON" : "OFF")
                    .font(Theme.serif(9, .bold)).tracking(1)
                    .foregroundStyle(waiting ? Theme.flame : on ? Theme.leaf : Theme.faded)
                    .padding(.horizontal, 8).padding(.vertical, 3)
                    .background((on ? Theme.leaf : Theme.faded).opacity(0.18), in: Capsule())
            }
            .padding(.horizontal, 10)
            .frame(height: 28)
            .plate(on)
        }
        .buttonStyle(.plain)
        .help(waiting ? "Open System Settings to allow it" : "Start QuadCast at login")
        .accessibilityLabel("Start at login")
        .accessibilityValue(waiting ? "waiting for approval" : on ? "on" : "off")
    }
}
