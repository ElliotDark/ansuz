import AppKit

/// Ansuz (ᚨ), the rune of breath and speech: the app's mark. It is drawn as
/// strokes, not taken from a font, so it stays sharp and identical at any size.
enum RuneMark {
    /// Adds the rune to `rect`, in coordinates where y grows upward.
    static func path(in rect: NSRect) -> NSBezierPath {
        func point(_ x: CGFloat, _ y: CGFloat) -> NSPoint {
            NSPoint(x: rect.minX + rect.width * x, y: rect.maxY - rect.height * y)
        }
        let path = NSBezierPath()
        // Stave, then two twigs falling to the right.
        for (from, to) in [((0.30, 0.04), (0.30, 0.96)), ((0.30, 0.06), (0.72, 0.34)), ((0.30, 0.36), (0.72, 0.64))] {
            path.move(to: point(from.0, from.1))
            path.line(to: point(to.0, to.1))
        }
        path.lineCapStyle = .round
        path.lineJoinStyle = .round
        return path
    }

    /// Menu bar image. As a template, macOS tints it to suit the bar. When
    /// muted, a stroke crosses the rune with a clear gap on both sides.
    static func menuBarImage(muted: Bool) -> NSImage {
        let image = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { bounds in
            let rune = path(in: bounds.insetBy(dx: 1, dy: 1.5))
            rune.lineWidth = 2
            NSColor.black.setStroke()
            rune.stroke()
            guard muted else { return true }

            let strike = NSBezierPath()
            strike.move(to: NSPoint(x: 2.5, y: 3))
            strike.line(to: NSPoint(x: 15.5, y: 14))
            strike.lineCapStyle = .round
            NSGraphicsContext.current?.compositingOperation = .clear
            strike.lineWidth = 3.8
            strike.stroke()
            NSGraphicsContext.current?.compositingOperation = .sourceOver
            strike.lineWidth = 1.5
            strike.stroke()
            return true
        }
        image.isTemplate = true
        image.accessibilityDescription = muted ? "QuadCast, microphone muted" : "QuadCast"
        return image
    }
}
