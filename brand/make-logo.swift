// Draws the Grabwell Utilities logo. Usage: swift make-logo.swift <out.png> [pixels] [G|B]
//   G (default, the logo in use): a pointer picking up an app tile, on yellow.
//   B (kept as the alternative): four app tiles, one being picked up, on navy.
import AppKit
import CoreText

let args = CommandLine.arguments
let out = args.count > 1 ? args[1] : "logo.png"
let px = args.count > 2 ? Int(args[2])! : 1024
let which = args.count > 3 ? args[3] : "G"
let s = CGFloat(px)

func c(_ hex: UInt32, _ a: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: CGFloat(hex >> 16 & 255) / 255, green: CGFloat(hex >> 8 & 255) / 255, blue: CGFloat(hex & 255) / 255, alpha: a)
}
func P(_ x: CGFloat, _ y: CGFloat) -> NSPoint { NSPoint(x: x * s, y: y * s) }
func R(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) -> NSRect { NSRect(x: x * s, y: y * s, width: w * s, height: h * s) }
func background(_ colors: [UInt32], angle: CGFloat) {
    NSGradient(colors: colors.map { c($0) })!.draw(in: R(0, 0, 1, 1), angle: angle)
}
func glow(_ x: CGFloat, _ y: CGFloat, _ alpha: CGFloat, _ radius: CGFloat) {
    NSGradient(colors: [c(0xFFFFFF, alpha), c(0xFFFFFF, 0)])!
        .draw(fromCenter: P(x, y), radius: 0, toCenter: P(x, y), radius: radius * s, options: [])
}
func withShadow(_ color: NSColor, blur: CGFloat, dy: CGFloat, _ body: () -> Void) {
    NSGraphicsContext.saveGraphicsState()
    let sh = NSShadow(); sh.shadowColor = color; sh.shadowBlurRadius = blur * s; sh.shadowOffset = NSSize(width: 0, height: -dy * s)
    sh.set(); body()
    NSGraphicsContext.restoreGraphicsState()
}
func tile(_ rect: NSRect, radius: CGFloat, _ colors: [UInt32], angle: CGFloat = -60) {
    NSGradient(colors: colors.map { c($0) })!.draw(in: NSBezierPath(roundedRect: rect, xRadius: radius * s, yRadius: radius * s), angle: angle)
}
func roundedFont(_ size: CGFloat, _ weight: NSFont.Weight) -> NSFont {
    let base = NSFont.systemFont(ofSize: size, weight: weight)
    return NSFont(descriptor: base.fontDescriptor.withDesign(.rounded) ?? base.fontDescriptor, size: size) ?? base
}
/// Draws text with its visible glyphs centred on (x, y).
func drawCentered(_ text: String, font: NSFont, color: NSColor, x: CGFloat, y: CGFloat) {
    let str = NSAttributedString(string: text, attributes: [.font: font, .foregroundColor: color])
    let line = CTLineCreateWithAttributedString(str)
    let ctx = NSGraphicsContext.current!.cgContext
    let b = CTLineGetImageBounds(line, ctx)
    ctx.textPosition = CGPoint(x: x * s - b.midX, y: y * s - b.midY)
    CTLineDraw(line, ctx)
}

let options: [String: () -> Void] = [
    "G": {
        background([0xFDE047, 0xF59E0B], angle: -60); glow(0.25, 0.85, 0.3, 0.7)
        withShadow(c(0x78350F, 0.3), blur: 0.035, dy: 0.018) {
            NSColor.white.setFill()
            NSBezierPath(roundedRect: R(0.2, 0.36, 0.4, 0.4), xRadius: 0.09 * s, yRadius: 0.09 * s).fill()
        }
        tile(R(0.29, 0.45, 0.22, 0.22), radius: 0.05, [0xFB923C, 0xEA580C])
        let pts: [(CGFloat, CGFloat)] = [(0, 0), (0, -0.62), (0.15, -0.48), (0.26, -0.72), (0.37, -0.67), (0.26, -0.44), (0.46, -0.44)]
        let k: CGFloat = 0.5, tip = (0.47, 0.6)
        let arrow = NSBezierPath()
        for (i, p) in pts.enumerated() {
            let q = P(tip.0 + p.0 * k, tip.1 + p.1 * k)
            if i == 0 { arrow.move(to: q) } else { arrow.line(to: q) }
        }
        arrow.close(); arrow.lineJoinStyle = .round
        withShadow(c(0x000000, 0.3), blur: 0.02, dy: 0.01) {
            c(0x111111).setFill(); arrow.fill()
        }
        arrow.lineWidth = 0.028 * s; NSColor.white.setStroke(); arrow.stroke()
        c(0x111111).setFill(); arrow.fill()
    },
    "B": {
        background([0x0F172A, 0x1E293B], angle: -70); glow(0.3, 0.8, 0.08, 0.7)
        let t: CGFloat = 0.25, gap: CGFloat = 0.06, x0 = 0.5 - t - gap / 2, y0 = 0.5 - t - gap / 2
        tile(R(x0, y0, t, t), radius: 0.06, [0x34D399, 0x059669])
        tile(R(x0 + t + gap, y0, t, t), radius: 0.06, [0x60A5FA, 0x2563EB])
        tile(R(x0, y0 + t + gap, t, t), radius: 0.06, [0xFDBA74, 0xF97316])
        // The lifted tile: raised, turned and casting a shadow.
        withShadow(c(0x000000, 0.45), blur: 0.04, dy: 0.025) {
            let ctx = NSGraphicsContext.current!.cgContext
            ctx.saveGState()
            let cx = (x0 + t + gap + t / 2 + 0.045) * s, cy = (y0 + t + gap + t / 2 + 0.045) * s
            ctx.translateBy(x: cx, y: cy); ctx.rotate(by: 12 * .pi / 180); ctx.translateBy(x: -cx, y: -cy)
            tile(NSRect(x: cx - t * s / 2, y: cy - t * s / 2, width: t * s, height: t * s), radius: 0.06, [0xF472B6, 0xDB2777])
            ctx.restoreGState()
        }
    },
]

guard let draw = options[which] else { fatalError("unknown option \(which): use G or B") }
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px, bitsPerSample: 8, samplesPerPixel: 4,
                           hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
draw()
NSGraphicsContext.restoreGraphicsState()
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out))
print("wrote \(out) (\(which), \(px)×\(px))")
