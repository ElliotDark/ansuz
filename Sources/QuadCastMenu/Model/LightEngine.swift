import Foundation
import QuadCastKit

/// Runs all USB lighting traffic on one serial queue, so preview and save
/// never touch the controller at the same time.
final class LightEngine: @unchecked Sendable {
    private let queue = DispatchQueue(label: "quadcast.light", qos: .userInitiated)
    private let lock = NSLock()
    private var frames: [Frame] = []
    private var session = 0

    private func locked<T>(_ body: () -> T) -> T {
        lock.lock()
        defer { lock.unlock() }
        return body()
    }

    /// Ends any running preview. The mic then returns to its stored lighting.
    func stop() {
        locked { session += 1 }
    }

    /// Swaps the animation of a running preview.
    func update(_ new: [Frame]) {
        locked { frames = new }
    }

    func preview(_ new: [Frame], onError: @escaping @MainActor @Sendable (String) -> Void) {
        let mine = locked {
            session += 1
            frames = new
            return session
        }
        queue.async { [self] in
            do {
                let light = try Light()
                var i = 0
                while true {
                    let (current, loop) = locked { (session, frames) }
                    if current != mine { return }
                    try light.send(Wire.live(loop[i % loop.count]))
                    i += 1
                }
            } catch {
                let message = "\(error)"
                Task { @MainActor in onError(message) }
            }
        }
    }

    /// Calls `done` once all queued USB work has finished.
    func drain(_ done: @escaping @MainActor @Sendable () -> Void) {
        queue.async { Task { @MainActor in done() } }
    }

    /// Stops any preview and stores the animation on the mic.
    func save(_ frames: [Frame], done: @escaping @MainActor @Sendable (String?) -> Void) {
        stop()
        queue.async {
            var failure: String?
            do { try Light().send(Wire.save(frames)) } catch { failure = "\(error)" }
            Task { @MainActor [failure] in done(failure) }
        }
    }
}
