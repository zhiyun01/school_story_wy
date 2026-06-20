import AppKit
import Foundation

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let qaDir = root.appendingPathComponent("production_renders/full_short_animatic/qa_frames")
let outURL = root.appendingPathComponent("production_renders/full_short_animatic/full_short_animatic_contact_sheet.png")

let files = try FileManager.default.contentsOfDirectory(at: qaDir, includingPropertiesForKeys: nil)
    .filter { $0.pathExtension.lowercased() == "png" }
    .sorted { $0.lastPathComponent < $1.lastPathComponent }

let cols = 2
let thumbW = 640
let thumbH = 360
let labelH = 34
let rows = Int(ceil(Double(files.count) / Double(cols)))
let width = cols * thumbW
let height = rows * (thumbH + labelH)

guard let context = CGContext(
    data: nil,
    width: width,
    height: height,
    bitsPerComponent: 8,
    bytesPerRow: width * 4,
    space: CGColorSpaceCreateDeviceRGB(),
    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
) else {
    fatalError("Could not create context")
}

context.setFillColor(NSColor.white.cgColor)
context.fill(CGRect(x: 0, y: 0, width: width, height: height))

for (index, file) in files.enumerated() {
    guard let ns = NSImage(contentsOf: file),
          let image = ns.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
        continue
    }
    let col = index % cols
    let row = index / cols
    let x = col * thumbW
    let y = height - ((row + 1) * (thumbH + labelH))
    context.draw(image, in: CGRect(x: x, y: y + labelH, width: thumbW, height: thumbH))

    let frame = file.deletingPathExtension().lastPathComponent.replacingOccurrences(of: "full_short_animatic_", with: "frame ")
    let attrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: 16, weight: .medium),
        .foregroundColor: NSColor(calibratedWhite: 0.12, alpha: 1)
    ]
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
    frame.draw(at: CGPoint(x: x + 14, y: y + 9), withAttributes: attrs)
    NSGraphicsContext.restoreGraphicsState()
}

guard let image = context.makeImage() else { fatalError("Could not create image") }
let rep = NSBitmapImageRep(cgImage: image)
guard let data = rep.representation(using: .png, properties: [:]) else { fatalError("Could not encode PNG") }
try data.write(to: outURL)
print("Wrote \(outURL.path)")
