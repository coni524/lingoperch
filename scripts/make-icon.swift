// Draws the app icon master image (1024×1024 PNG). No external images or tools are needed.
//
//   swift scripts/make-icon.swift <output PNG>
//
// Artwork: a small bird perched on a line of selected text (the yellow bar).
// Following the macOS icon grid, an 824×824 rounded square sits in the center of the 1024
// canvas with a shadow in the margin. The artwork is drawn in 120×120 coordinates and scaled to 824.
// scripts/make-icon.sh builds assets/AppIcon.icns from the PNG.
import AppKit

func color(_ hex: UInt32, _ alpha: CGFloat = 1) -> CGColor {
    CGColor(red: CGFloat((hex >> 16) & 0xff) / 255, green: CGFloat((hex >> 8) & 0xff) / 255, blue: CGFloat(hex & 0xff) / 255, alpha: alpha)
}

let size = 1024
let space = CGColorSpace(name: CGColorSpace.sRGB)!
let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0, space: space,
                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
// Origin at the top left (same orientation as SVG).
ctx.translateBy(x: 0, y: CGFloat(size))
ctx.scaleBy(x: 1, y: -1)
ctx.translateBy(x: 100, y: 100)
ctx.scaleBy(x: 824.0 / 120.0, y: 824.0 / 120.0)

let tile = CGPath(roundedRect: CGRect(x: 0, y: 0, width: 120, height: 120), cornerWidth: 27, cornerHeight: 27, transform: nil)

// Base tile with a shadow.
ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: -10), blur: 24, color: color(0x000000, 0.30))
ctx.addPath(tile)
ctx.setFillColor(color(0x0e6b62))
ctx.fillPath()
ctx.restoreGState()

// Base color (teal, slightly lighter at the top).
ctx.saveGState()
ctx.addPath(tile)
ctx.clip()
let gradient = CGGradient(colorsSpace: space, colors: [color(0x16857a), color(0x0a574f)] as CFArray, locations: [0, 1])!
ctx.drawLinearGradient(gradient, start: CGPoint(x: 0, y: 0), end: CGPoint(x: 0, y: 120), options: [])
ctx.restoreGState()

func fill(_ hex: UInt32, _ build: (CGMutablePath) -> Void) {
    let path = CGMutablePath()
    build(path)
    ctx.addPath(path)
    ctx.setFillColor(color(hex))
    ctx.fillPath()
}

let bird: UInt32 = 0xfdf8ec, beak: UInt32 = 0xf2794b
// The lower line (unselected text) and the selected line that serves as the perch.
fill(0x0a4f48) { $0.addRoundedRect(in: CGRect(x: 20, y: 92, width: 52, height: 6), cornerWidth: 3, cornerHeight: 3) }
fill(0xf2b84b) { $0.addRoundedRect(in: CGRect(x: 20, y: 78, width: 80, height: 9), cornerWidth: 4.5, cornerHeight: 4.5) }
// Legs
fill(beak) { $0.addRect(CGRect(x: 52, y: 73, width: 3, height: 6)); $0.addRect(CGRect(x: 63, y: 73, width: 3, height: 6)) }
// Tail and body
fill(bird) { $0.move(to: CGPoint(x: 38, y: 50)); $0.addLine(to: CGPoint(x: 20, y: 42)); $0.addLine(to: CGPoint(x: 34, y: 62)); $0.closeSubpath() }
fill(bird) { $0.addEllipse(in: CGRect(x: 35, y: 32, width: 50, height: 44)) }
// Wing
fill(0xcfe9e3) {
    $0.move(to: CGPoint(x: 48, y: 52))
    $0.addQuadCurve(to: CGPoint(x: 70, y: 60), control: CGPoint(x: 62, y: 46))
    $0.addQuadCurve(to: CGPoint(x: 48, y: 52), control: CGPoint(x: 56, y: 68))
}
// Beak and eye
fill(beak) { $0.move(to: CGPoint(x: 83, y: 48)); $0.addLine(to: CGPoint(x: 97, y: 53)); $0.addLine(to: CGPoint(x: 83, y: 58)); $0.closeSubpath() }
fill(0x1c2422) { $0.addEllipse(in: CGRect(x: 68.6, y: 42.6, width: 6.8, height: 6.8)) }

let image = ctx.makeImage()!
let png = NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])!
try! png.write(to: URL(fileURLWithPath: CommandLine.arguments[1]))
