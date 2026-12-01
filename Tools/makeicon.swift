import AppKit

// Draws the app icon at 1024×1024.  The plate follows the macOS icon grid:
// an 824pt rounded square centred in a 1024pt canvas, leaving room for the
// drop shadow.  Run through icon.sh to produce AppIcon.icns.

let outputPath = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "AppIcon-1024.png"
let side = 1024

guard let bitmap = NSBitmapImageRep(
    bitmapDataPlanes: nil,
    pixelsWide: side,
    pixelsHigh: side,
    bitsPerSample: 8,
    samplesPerPixel: 4,
    hasAlpha: true,
    isPlanar: false,
    colorSpaceName: .deviceRGB,
    bytesPerRow: 0,
    bitsPerPixel: 0
) else {
    fatalError("could not create bitmap")
}
bitmap.size = NSSize(width: side, height: side)

guard let context = NSGraphicsContext(bitmapImageRep: bitmap) else {
    fatalError("could not create graphics context")
}

NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = context
context.cgContext.clear(CGRect(x: 0, y: 0, width: side, height: side))
context.cgContext.setAllowsAntialiasing(true)
context.cgContext.setShouldAntialias(true)
context.imageInterpolation = .high

func rgb(_ value: UInt32, alpha: CGFloat = 1) -> NSColor {
    NSColor(
        srgbRed: CGFloat((value >> 16) & 0xff) / 255,
        green: CGFloat((value >> 8) & 0xff) / 255,
        blue: CGFloat(value & 0xff) / 255,
        alpha: alpha
    )
}

func rounded(_ rect: NSRect, _ radius: CGFloat) -> NSBezierPath {
    NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius)
}

func fill(_ path: NSBezierPath, _ colors: [NSColor], angle: CGFloat) {
    NSGradient(colors: colors)!.draw(in: path, angle: angle)
}

// MARK: - Plate

let plateRect = NSRect(x: 100, y: 100, width: 824, height: 824)
let plate = rounded(plateRect, 186)

let plateShadow = NSShadow()
plateShadow.shadowColor = NSColor.black.withAlphaComponent(0.32)
plateShadow.shadowBlurRadius = 30
plateShadow.shadowOffset = NSSize(width: 0, height: -14)
NSGraphicsContext.saveGraphicsState()
plateShadow.set()
NSColor.black.setFill()
plate.fill()
NSGraphicsContext.restoreGraphicsState()

fill(plate, [rgb(0x4FA8FF), rgb(0x1D6BE8), rgb(0x0B4FC7)], angle: -90)

// A soft sheen keeps the flat gradient from looking dull.
NSGraphicsContext.saveGraphicsState()
plate.addClip()
let sheen = NSGradient(colors: [
    NSColor.white.withAlphaComponent(0.14),
    NSColor.white.withAlphaComponent(0),
])!
sheen.draw(
    in: NSRect(x: 100, y: 100, width: 824, height: 824),
    angle: -90
)
NSGraphicsContext.restoreGraphicsState()

let plateEdge = rounded(plateRect.insetBy(dx: 1.5, dy: 1.5), 184.5)
rgb(0xFFFFFF, alpha: 0.20).setStroke()
plateEdge.lineWidth = 3
plateEdge.stroke()

// MARK: - Book

let bodyRect = NSRect(x: 292, y: 236, width: 440, height: 552)
let body = rounded(bodyRect, 38)

let bodyShadow = NSShadow()
bodyShadow.shadowColor = NSColor.black.withAlphaComponent(0.26)
bodyShadow.shadowBlurRadius = 26
bodyShadow.shadowOffset = NSSize(width: 0, height: -10)
NSGraphicsContext.saveGraphicsState()
bodyShadow.set()
NSColor.white.setFill()
body.fill()
NSGraphicsContext.restoreGraphicsState()

fill(body, [rgb(0xFFFFFF), rgb(0xF2F7FF)], angle: -90)

NSGraphicsContext.saveGraphicsState()
body.addClip()

// Spine.
let spineRect = NSRect(x: 292, y: 236, width: 84, height: 552)
NSGradient(colors: [rgb(0xE7F1FF), rgb(0xC9DFFF)])!.draw(in: spineRect, angle: 0)

let spineLine = NSBezierPath()
spineLine.move(to: NSPoint(x: 376, y: 246))
spineLine.line(to: NSPoint(x: 376, y: 778))
spineLine.lineWidth = 7
spineLine.lineCapStyle = .round
rgb(0x9FC6FF).setStroke()
spineLine.stroke()

// A faint inset border gives the cover some depth without adding clutter.
let coverBorder = rounded(NSRect(x: 410, y: 276, width: 282, height: 472), 24)
coverBorder.lineWidth = 6
rgb(0xD7E8FF).setStroke()
coverBorder.stroke()

NSGraphicsContext.restoreGraphicsState()

// Bookmark ribbon.
let bookmark = NSBezierPath()
bookmark.move(to: NSPoint(x: 598, y: 788))
bookmark.line(to: NSPoint(x: 662, y: 788))
bookmark.line(to: NSPoint(x: 662, y: 620))
bookmark.line(to: NSPoint(x: 630, y: 658))
bookmark.line(to: NSPoint(x: 598, y: 620))
bookmark.close()

let bookmarkShadow = NSShadow()
bookmarkShadow.shadowColor = NSColor.black.withAlphaComponent(0.18)
bookmarkShadow.shadowBlurRadius = 12
bookmarkShadow.shadowOffset = NSSize(width: 0, height: -5)
NSGraphicsContext.saveGraphicsState()
bookmarkShadow.set()
fill(bookmark, [rgb(0x4FA8FF), rgb(0x1D6BE8)], angle: -90)
NSGraphicsContext.restoreGraphicsState()

NSGraphicsContext.restoreGraphicsState()

guard let png = bitmap.representation(using: .png, properties: [:]) else {
    fatalError("could not encode PNG")
}
try png.write(to: URL(fileURLWithPath: outputPath))
