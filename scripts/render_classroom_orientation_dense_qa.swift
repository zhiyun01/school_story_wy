import AppKit
import AVFoundation
import Foundation

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let videoURL = root.appendingPathComponent("production_renders/full_short_hybrid/subject_awake_clean_full_movie_candidate.mp4")
let qaDir = root.appendingPathComponent("production_renders/full_short_hybrid/qa_classroom_orientation_dense")
let sheetURL = root.appendingPathComponent("production_renders/full_short_hybrid/classroom_orientation_dense_contact_sheet.png")

try? FileManager.default.removeItem(at: qaDir)
try FileManager.default.createDirectory(at: qaDir, withIntermediateDirectories: true)

let sampleTimes = stride(from: 0.0, through: 54.0, by: 3.0).map { $0 }
let asset = AVURLAsset(url: videoURL)
let generator = AVAssetImageGenerator(asset: asset)
generator.appliesPreferredTrackTransform = true
generator.maximumSize = CGSize(width: 1280, height: 720)

var files: [URL] = []
for seconds in sampleTimes {
    let cg = try generator.copyCGImage(at: CMTime(seconds: seconds, preferredTimescale: 600), actualTime: nil)
    let rep = NSBitmapImageRep(cgImage: cg)
    guard let data = rep.representation(using: .png, properties: [:]) else { continue }
    let url = qaDir.appendingPathComponent(String(format: "classroom_%05.2fs.png", seconds))
    try data.write(to: url)
    files.append(url)
}

let cols = 4
let thumbW = 320
let thumbH = 180
let labelH = 28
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
    fatalError("Could not create contact sheet context")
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

    let label = file.deletingPathExtension().lastPathComponent
        .replacingOccurrences(of: "classroom_", with: "")
        .replacingOccurrences(of: "s", with: " sec")
    let attrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: 13, weight: .medium),
        .foregroundColor: NSColor(calibratedWhite: 0.12, alpha: 1)
    ]
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
    label.draw(at: CGPoint(x: x + 10, y: y + 7), withAttributes: attrs)
    NSGraphicsContext.restoreGraphicsState()
}

guard let sheet = context.makeImage() else { fatalError("Could not make contact sheet") }
let rep = NSBitmapImageRep(cgImage: sheet)
guard let data = rep.representation(using: .png, properties: [:]) else { fatalError("Could not encode PNG") }
try data.write(to: sheetURL)

print("Wrote \(files.count) dense classroom QA frames")
print("Wrote \(sheetURL.path)")
