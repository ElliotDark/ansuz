import AppKit
import QuadCastKit

enum Zone { case top, bottom }

enum SaveState: Equatable {
    case idle, pending, saving, saved
    case failed(String)
}

/// Every lighting change is streamed to the mic at once, then stored in its
/// memory after the user has been still for a moment. Waiting avoids wearing
/// out that memory with a write for every pixel of a drag.
@MainActor
final class Model: ObservableObject {
    private static let settleTime: Duration = .milliseconds(900)

    private let engine = LightEngine()
    private let store = UserDefaults.standard
    private var saveTask: Task<Void, Never>?
    private var streaming = false
    private var revision = 0
    private var held = false

    @Published var effect: Effect { didSet { if effect != oldValue { lightingChanged() } } }
    @Published var speed: Speed { didSet { if speed != oldValue { lightingChanged() } } }
    @Published var brightness: Double { didSet { if brightness != oldValue { lightingChanged() } } }
    @Published private(set) var top: String
    @Published private(set) var bottom: String
    /// Both zones share one color.
    @Published private(set) var bound: Bool
    @Published private(set) var lightsOn: Bool
    @Published var zone = Zone.top
    @Published private(set) var saveState = SaveState.idle

    @Published private(set) var startsAtLogin = LoginItem.status

    /// nil while the mic is missing or macOS hides the control.
    @Published private(set) var gain: Int?
    @Published private(set) var muted: Bool?

    init() {
        let store = UserDefaults.standard
        effect = Effect(rawValue: store.string(forKey: "effect") ?? "") ?? .solid
        speed = Speed(rawValue: store.string(forKey: "speed") ?? "") ?? .normal
        brightness = store.object(forKey: "brightness") as? Double ?? 100
        let first = store.string(forKey: "top") ?? "8000ff"
        let second = store.string(forKey: "bottom") ?? first
        top = first
        bottom = second
        bound = store.object(forKey: "bound") as? Bool ?? (first == second)
        lightsOn = store.object(forKey: "lightsOn") as? Bool ?? true
        refreshMic()
        // Keeps the menu bar icon right while the panel is closed.
        let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.refreshMic() }
        }
        RunLoop.main.add(timer, forMode: .common)
    }

    // MARK: Lighting

    var usesColors: Bool { effect != .cycle && effect != .wave }

    var activeHex: String { zone == .top || bound ? top : bottom }

    func setColor(_ hex: String) {
        guard hex != activeHex else { return }
        if bound {
            top = hex
            bottom = hex
        } else if zone == .top {
            top = hex
        } else {
            bottom = hex
        }
        lightingChanged()
    }

    func toggleBound() {
        bound.toggle()
        // Binding copies the zone being edited onto the other one.
        if bound, top != bottom {
            if zone == .top { bottom = top } else { top = bottom }
            lightingChanged()
        } else {
            persist()
        }
    }

    func togglePower() {
        lightsOn.toggle()
        persist()
        applyToMic()
    }

    /// Call while a drag is in progress, so nothing is stored mid-gesture.
    func hold(_ active: Bool) {
        held = active
        if !active, saveState == .pending { scheduleSave() }
    }

    private var frames: [Frame] {
        guard lightsOn else { return [Frame(top: .off, bottom: .off)] }
        return effect.frames(
            top: RGB(top) ?? .off, bottom: RGB(bottom) ?? .off,
            length: speed.length, brightness: brightness / 100)
    }

    private func persist() {
        store.set(effect.rawValue, forKey: "effect")
        store.set(speed.rawValue, forKey: "speed")
        store.set(brightness, forKey: "brightness")
        store.set(top, forKey: "top")
        store.set(bottom, forKey: "bottom")
        store.set(bound, forKey: "bound")
        store.set(lightsOn, forKey: "lightsOn")
    }

    /// Any edit to the lighting also switches the lights back on.
    private func lightingChanged() {
        lightsOn = true
        persist()
        applyToMic()
    }

    private func applyToMic() {
        revision += 1
        saveState = .pending
        if streaming {
            engine.update(frames)
        } else {
            streaming = true
            engine.preview(frames) { [weak self] error in
                self?.saveTask?.cancel()
                self?.streaming = false
                self?.saveState = .failed(error)
            }
        }
        scheduleSave()
    }

    private func scheduleSave() {
        saveTask?.cancel()
        saveTask = Task { [weak self] in
            try? await Task.sleep(for: Model.settleTime)
            guard !Task.isCancelled, let self, !self.held else { return }
            self.commit()
        }
    }

    private func commit() {
        saveTask?.cancel()
        streaming = false
        saveState = .saving
        let saving = revision
        engine.save(frames) { [weak self] error in
            // A newer edit has its own save coming.
            guard let self, self.revision == saving else { return }
            self.saveState = error.map(SaveState.failed) ?? .saved
        }
    }

    /// Stores any unsaved change before leaving.
    func quit() {
        if saveState == .pending { commit() } else { engine.stop() }
        engine.drain { NSApplication.shared.terminate(nil) }
    }

    // MARK: Login

    func refreshLogin() {
        let status = LoginItem.status
        if startsAtLogin != status { startsAtLogin = status }
    }

    func toggleStartAtLogin() {
        // Registered but not yet allowed: only the user can approve it.
        if LoginItem.status == .requiresApproval {
            LoginItem.openSettings()
            return
        }
        do {
            try LoginItem.set(LoginItem.status != .enabled)
        } catch {
            saveState = .failed("Start at login: \(error.localizedDescription)")
        }
        refreshLogin()
    }

    // MARK: Audio

    func refreshMic() {
        let mic = try? Mic()
        let newGain = mic?.gain
        let newMuted = mic?.muted
        // Publish only real changes, to avoid redrawing every second.
        if gain != newGain { gain = newGain }
        if muted != newMuted { muted = newMuted }
    }

    func setGain(_ percent: Int) {
        do { try Mic().setGain(percent) } catch { saveState = .failed("\(error)") }
        refreshMic()
    }

    func toggleMute() {
        guard let muted else { return }
        do { try Mic().setMuted(!muted) } catch { saveState = .failed("\(error)") }
        refreshMic()
    }
}
