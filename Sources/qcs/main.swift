import Foundation
import QuadCastKit

let help = """
qcs - HyperX QuadCast S control for macOS

LIGHTS
  qcs color <top> [bottom]
  qcs blink|breathe [top] [bottom]
  qcs cycle|wave
  qcs off

  Options:
    --live [seconds]       preview only, nothing stored (Ctrl+C to stop)
    --brightness 0-100     default 100
    --speed slow|normal|fast
    --dry-run              print the USB reports, send nothing

  Without --live the lighting is stored on the mic and keeps running by itself.
  Colors: red green blue white yellow cyan pink orange purple, or hex (ff8800).

MIC
  qcs status
  qcs gain <0-100>
  qcs mute on|off|toggle
"""

func fail(_ message: String) -> Never {
    FileHandle.standardError.write(Data("error: \(message)\n".utf8))
    exit(1)
}

var args = Array(CommandLine.arguments.dropFirst())

/// Removes `name` and, if one follows, its value. nil means the option is absent.
func option(_ name: String) -> String?? {
    guard let i = args.firstIndex(of: name) else { return nil }
    args.remove(at: i)
    if i < args.count, !args[i].hasPrefix("--") { return .some(args.remove(at: i)) }
    return .some(nil)
}

func percent(_ text: String?) -> Int {
    guard let text, let v = Int(text), (0 ... 100).contains(v) else { fail("expected a number from 0 to 100") }
    return v
}

var brightness = 100
if let value = option("--brightness") { brightness = percent(value) }

var length = Speed.normal.length
if let value = option("--speed") {
    guard let speed = Speed(rawValue: value ?? "") else { fail("speed is slow, normal or fast") }
    length = speed.length
}

var liveSeconds: Double?  // 0 = until interrupted
if let value = option("--live") {
    if let value {
        guard let s = Double(value), s > 0 else { fail("--live takes a positive number of seconds") }
        liveSeconds = s
    } else {
        liveSeconds = 0
    }
}
let dryRun = option("--dry-run") != nil

if let unknown = args.first(where: { $0.hasPrefix("--") }) { fail("unknown option \(unknown)") }
let command = args.isEmpty ? "help" : args.removeFirst()

func lights(_ effect: Effect, _ colors: [String]) throws {
    guard colors.count <= 2 else { fail("at most two colors: top and bottom") }
    let parsed = colors.map { text in RGB(text) ?? { fail("unknown color '\(text)'") }() }
    let top = parsed.first ?? RGB(255, 0, 0)
    let frames = effect.frames(
        top: top, bottom: parsed.count > 1 ? parsed[1] : top,
        length: length, brightness: Double(brightness) / 100)

    if dryRun {
        let reports = liveSeconds == nil ? Wire.save(frames) : frames.flatMap(Wire.live)
        for r in reports { print(r.map { String(format: "%02X", $0) }.joined()) }
        return
    }

    let light = try Light()
    guard let seconds = liveSeconds else {
        try light.send(Wire.save(frames))
        print("stored on the mic (\(frames.count) frame\(frames.count == 1 ? "" : "s"))")
        return
    }
    print("live preview, " + (seconds == 0 ? "Ctrl+C to stop" : "\(seconds) s"))
    let end = seconds == 0 ? Date.distantFuture : Date(timeIntervalSinceNow: seconds)
    var i = 0
    while Date() < end {
        try light.send(Wire.live(frames[i % frames.count]))
        i += 1
    }
}

func status() {
    do {
        _ = try Light()
        print("lights   connected")
    } catch {
        print("lights   \(error)")
    }
    do {
        let mic = try Mic()
        print("gain     \(mic.gain.map { "\($0)%" } ?? "not available")")
        print("muted    \(mic.muted.map { $0 ? "yes" : "no" } ?? "not available")")
    } catch {
        print("audio    \(error)")
    }
}

do {
    switch command {
    case "help", "-h": print(help)
    case "status": status()
    case "color":
        guard !args.isEmpty else { fail("color needs at least one color") }
        try lights(.solid, args)
    case "off": try lights(.solid, ["off"])
    case "gain":
        let value = percent(args.first)
        try Mic().setGain(value)
        print("gain \(value)%")
    case "mute":
        let mic = try Mic()
        let on: Bool
        switch args.first {
        case "on": on = true
        case "off": on = false
        case "toggle":
            guard let now = mic.muted else { fail("cannot read mute state") }
            on = !now
        default: fail("use: mute on|off|toggle")
        }
        try mic.setMuted(on)
        print(on ? "muted" : "unmuted")
    default:
        guard let effect = Effect(rawValue: command), effect != .solid else { fail("unknown command '\(command)', see qcs help") }
        if [.cycle, .wave].contains(effect), !args.isEmpty { fail("\(command) takes no colors") }
        try lights(effect, args)
    }
} catch {
    fail("\(error)")
}
