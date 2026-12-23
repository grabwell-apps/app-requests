// Draws the Grabwell Utilities logo: a "G" whose arm holds an app tile, on a deep blue-violet square.
// Usage: swift make-logo.swift <out.png> [pixels]   (default 1024)
import AppKit

let out = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "logo.png"
let px = CommandLine.arguments.count > 2 ? Int(CommandLine.arguments[2])! : 1024
let s = CGFloat(px)
func c(_ hex: UInt32, _ a: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: CGFloat(hex >> 16 & 255) / 255, green: CGFloat(hex >> 8 & 255) / 255, blue: CGFloat(hex & 255) / 255, alpha: a)
}
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px, bitsPerSample: 8, samplesPerPixel: 4,
                           hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
NSGraphicsContext.current!.imageInterpolation = .high

// Background: full square (GitHub rounds the corners itself), indigo to violet, with a soft light at the top left.
let bg = NSRect(x: 0, y: 0, width: s, height: s)
NSGradient(colors: [c(0x3B2FD9), c(0x6D35E8), c(0x9B3FE0)])!.draw(in: bg, angle: -50)
NSGradient(colors: [c(0xFFFFFF, 0.22), c(0xFFFFFF, 0)])!
    .draw(fromCenter: NSPoint(x: s * 0.22, y: s * 0.86), radius: 0, toCenter: NSPoint(x: s * 0.22, y: s * 0.86), radius: s * 0.75, options: [])

let center = NSPoint(x: s * 0.5, y: s * 0.5)
let r = s * 0.285, lw = s * 0.118

// The G: an open ring from the top right, round the left, to the right-hand middle.
let shadow = NSShadow()
shadow.shadowColor = c(0x1A0F6B, 0.35); shadow.shadowBlurRadius = s * 0.03; shadow.shadowOffset = NSSize(width: 0, height: -s * 0.012)
NSGraphicsContext.saveGraphicsState()
shadow.set()
let g = NSBezierPath()
g.appendArc(withCenter: center, radius: r, startAngle: 48, endAngle: 0, clockwise: false)
g.line(to: NSPoint(x: center.x + s * 0.13, y: center.y))   // the arm, reaching in
g.lineWidth = lw; g.lineCapStyle = .round; g.lineJoinStyle = .round
NSColor.white.setStroke()
g.stroke()

// The app tile the arm holds: warm, like the apps' own icons.
let t = s * 0.165
let tile = NSBezierPath(roundedRect: NSRect(x: center.x - t * 0.62, y: center.y - t * 0.5, width: t, height: t), xRadius: t * 0.28, yRadius: t * 0.28)
NSGradient(colors: [c(0xFFB347), c(0xFF5E7A)])!.draw(in: tile, angle: -60)
NSGraphicsContext.restoreGraphicsState()

NSGraphicsContext.restoreGraphicsState()
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out))
print("wrote \(out) (\(px)×\(px))")
