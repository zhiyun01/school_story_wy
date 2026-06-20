import AppKit
import AVFoundation
import Foundation

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let videoURL = root.appendingPathComponent("production_renders/full_short_hybrid/subject_awake_hybrid_scene01_02_temp_voiced.mp4")
let qaDir = root.appendingPathComponent("production_renders/full_short_hybrid/qa_frames")
let sheetURL = root.appendingPathComponent("production_renders/full_short_hybrid/hybrid_scene01_02_contact_sheet.png")
try? FileManager.default.removeItem(at: qaDir)
try FileManager.default.createDirectory(at: qaDir, withIntermediateDirectories: true)

let times: [(String, Double)] = [
    ("000_start_pilot_classroom", 2.0),
    ("001_pilot_pulse", 32.0),
    ("002_join_hallway", 56.0),
    ("003_agents", 95.0),
    ("004_cafeteria", 125.0),
    ("005_gym", 165.0),
    ("006_lab", 235.0),
    ("007_final", 338.0)
]

let asset = AVURLAsset(url: videoURL)
let generator = AVAssetImageGenerator(asset: asset)
generator.appliesPreferredTrackTransform = true
generator.maximumSize = CGSize(width: 1280, height: 720)

var qaFiles: [URL] = []
for (label, seconds) in times {
    let time = CMTime(seconds: seconds, preferredTimescale: 600)
    let image = try generator.copyCGImage(at: time, actualTime: nil)
    let rep = NSBitmapImageRep(cgImage: image)
    guard let data = rep.representation(using: .png, properties: [:]) else { continue }
    let url = qaDir.appendingPathComponent("\(label).png")
    try data.write(to: url)
    qaFiles.append(url)
}

let cols = 2
let thumbW = 640
let thumbH = 360
let labelH = 32
let rows = Int(ceil(Double(qaFiles.count) / Double(cols)))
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

for (index, file) in qaFiles.enumerated() {
    guard let ns = NSImage(contentsOf: file),
          let cg = ns.cgImage(forProposedRect: nil, context: nil, hints: nil) else { continue }
    let col = index % cols
    let row = index / cols
    let x = col * thumbW
    let y = height - ((row + 1) * (thumbH + labelH))
    context.draw(cg, in: CGRect(x: x, y: y + labelH, width: thumbW, height: thumbH))

    let label = file.deletingPathExtension().lastPathComponent.replacingOccurrences(of: "_", with: " ")
    let attrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: 15, weight: .medium),
        .foregroundColor: NSColor(calibratedWhite: 0.12, alpha: 1)
    ]
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
    label.draw(at: CGPoint(x: x + 14, y: y + 8), withAttributes: attrs)
    NSGraphicsContext.restoreGraphicsState()
}

guard let sheet = context.makeImage() else { fatalError("Could not create contact sheet") }
let sheetRep = NSBitmapImageRep(cgImage: sheet)
guard let sheetData = sheetRep.representation(using: .png, properties: [:]) else { fatalError("Could not encode sheet") }
try sheetData.write(to: sheetURL)

print("Wrote \(qaFiles.count) QA frames")
print("Wrote \(sheetURL.path)")
