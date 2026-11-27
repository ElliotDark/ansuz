// Draws the app icon. Run through scripts/make-icon.sh.
import AppKit

func color(_ value: UInt32, _ alpha: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: CGFloat(value >> 16 & 0xFF) / 255, green: CGFloat(value >> 8 & 0xFF) / 255,
            blue: CGFloat(value & 0xFF) / 255, alpha: alpha)
}

/// Draws on a 1024 point canvas scaled to `pixels`.
func render(_ pixels: Int) -> Data {
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels, bitsPerSample: 8, samplesPerPixel: 4,
        hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let context = NSGraphicsContext.current!.cgContext
    context.scaleBy(x: CGFloat(pixels) / 1024, y: CGFloat(pixels) / 1024)

    let center = NSPoint(x: 512, y: 520)
    let tile = NSRect(x: 100, y: 100, width: 824, height: 824)  // Apple's icon grid
    let shape = NSBezierPath(roundedRect: tile, xRadius: 186, yRadius: 186)

    context.saveGState()
    context.setShadow(offset: CGSize(width: 0, height: -12 * CGFloat(pixels) / 1024), blur: 28 * CGFloat(pixels) / 1024,
                      color: NSColor.black.withAlphaComponent(0.4).cgColor)
    color(0x1E221A).setFill()
    shape.fill()
    context.restoreGState()

    context.saveGState()
    shape.addClip()
    NSGradient(colors: [color(0x37503E), color(0x1E221A), color(0x3A1D0C)])!.draw(in: tile, angle: -90)
    NSGradient(starting: color(0xE27A32, 0.36), ending: color(0xE27A32, 0))!
        .draw(fromCenter: center, radius: 0, toCenter: center, radius: 360, options: [])

    // Small sizes keep only the rune; fine detail would turn to noise.
    let detailed = pixels >= 128
    if detailed {
        // Thin spectrum ring: this app is about the lights.
        for degree in 0 ..< 360 {
            let arc = NSBezierPath()
            arc.appendArc(withCenter: center, radius: 262, startAngle: CGFloat(degree), endAngle: CGFloat(degree) + 1.6)
            arc.lineWidth = 16
            NSColor(hue: CGFloat(degree) / 360, saturation: 0.72, brightness: 0.95, alpha: 1).setStroke()
            arc.stroke()
        }
        let runes = Array("ᚠᚢᚦᚨᚱᚲᚷᚹᚺᚾᛁᛃᛇᛈᛉᛊᛏᛒᛖᛗᛚᛜᛞᛟ")
        let attributes: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 40, weight: .semibold), .foregroundColor: color(0xE8963C, 0.75),
        ]
        for (index, rune) in runes.enumerated() {
            context.saveGState()
            context.translateBy(x: center.x, y: center.y)
            context.rotate(by: -CGFloat(index) / CGFloat(runes.count) * 2 * .pi)
            let text = String(rune) as NSString
            text.draw(at: NSPoint(x: -text.size(withAttributes: attributes).width / 2, y: 294), withAttributes: attributes)
            context.restoreGState()
        }
    }

    // Treeline along the foot of the tile.
    let peaks: [CGFloat] = [0.5, 0.8, 0.4, 0.95, 0.55, 0.7, 0.3, 0.45, 0.25, 0.3, 0.6, 0.4, 0.85, 0.55, 1, 0.5]
    let step = tile.width / CGFloat(peaks.count)
    let trees = NSBezierPath()
    trees.move(to: NSPoint(x: tile.minX, y: tile.minY))
    for (i, peak) in peaks.enumerated() {
        let x = tile.minX + step * CGFloat(i)
        trees.line(to: NSPoint(x: x, y: tile.minY + 130 * peak * 0.4))
        trees.line(to: NSPoint(x: x + step / 2, y: tile.minY + 130 * peak))
    }
    trees.line(to: NSPoint(x: tile.maxX, y: tile.minY + 40))
    trees.line(to: NSPoint(x: tile.maxX, y: tile.minY))
    trees.close()
    color(0x0D0805, 0.9).setFill()
    trees.fill()

    // The rune, glowing like an ember.
    let side: CGFloat = detailed ? 340 : 560
    let rune = RuneMark.path(in: NSRect(x: center.x - side / 2 + side * 0.01, y: center.y - side / 2, width: side, height: side))
    rune.lineWidth = side * 0.13
    context.saveGState()
    context.setShadow(offset: .zero, blur: 46 * CGFloat(pixels) / 1024, color: color(0xFF8A2A, 0.95).cgColor)
    color(0xF3E6C8).setStroke()
    rune.stroke()
    context.restoreGState()
    color(0xF3E6C8).setStroke()
    rune.stroke()
    context.restoreGState()

    color(0xE8963C, 0.4).setStroke()
    shape.lineWidth = 4
    shape.stroke()

    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}

let iconset = URL(fileURLWithPath: CommandLine.arguments[1])
try FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)
for size in [16, 32, 128, 256, 512] {
    try render(size).write(to: iconset.appendingPathComponent("icon_\(size)x\(size).png"))
    try render(size * 2).write(to: iconset.appendingPathComponent("icon_\(size)x\(size)@2x.png"))
}
