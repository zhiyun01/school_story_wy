import AppKit
import AVFoundation
import Foundation

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let videoURL = root.appendingPathComponent("production_renders/full_short_hybrid/subject_awake_clean_full_movie_candidate.mp4")
let qaDir = root.appendingPathComponent("production_renders/full_short_hybrid/qa_clean_candidate")
let sheetURL = root.appendingPathComponent("production_renders/full_short_hybrid/clean_full_movie_candidate_contact_sheet.png")
try? FileManager.default.removeItem(at: qaDir)
try FileManager.default.createDirectory(at: qaDir, withIntermediateDirectories: true)

let times: [(String, Double)] = [
    ("000_classroom", 2.0),
    ("001_pulse", 35.0),
    ("002_hallway_agents", 92.0),
    ("003_cafeteria", 133.0),
    ("004_catwalk", 186.0),
    ("005_science_wing", 205.0),
    ("006_lab_reveal", 236.0),
    ("007_lab_fight", 275.0),
    ("008_final_pull", 319.0),
    ("009_blue_flash", 324.0),
    ("010_school_wakes", 329.0),
    ("011_note_ending", 338.0)
]

let asset = AVURLAsset(url: videoURL)
let generator = AVAssetImageGenerator(asset: asset)
generator.appliesPreferredTrackTransform = true
generator.maximumSize = CGSize(width: 1280, height: 720)

var files: [URL] = []
for (label, seconds) in times {
    let cg = try generator.copyCGImage(at: CMTime(seconds: seconds, preferredTimescale: 600), actualTime: nil)
    let rep = NSBitmapImageRep(cgImage: cg)
    guard let data = rep.representation(using: .png, properties: [:]) else { continue }
    let url = qaDir.appendingPathComponent("\(label).png")
    try data.write(to: url)
    files.append(url)
}

let cols = 3
let thumbW = 426
let thumbH = 240
let labelH = 32
let rows = Int(ceil(Double(files.count) / Double(cols)))
let width = cols * thumbW
let height = rows * (thumbH + labelH)

guard let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
    fatalError("Could not create context")
}
context.setFillColor(NSColor.white.cgColor)
context.fill(CGRect(x: 0, y: 0, width: width, height: height))

for (index, file) in files.enumerated() {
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
    label.draw(at: CGPoint(x: x + 12, y: y + 8), withAttributes: attrs)
    NSGraphicsContext.restoreGraphicsState()
}

guard let sheet = context.makeImage() else { fatalError("Could not make sheet") }
let rep = NSBitmapImageRep(cgImage: sheet)
guard let data = rep.representation(using: .png, properties: [:]) else { fatalError("Could not encode sheet") }
try data.write(to: sheetURL)
print("Wrote \(files.count) QA frames")
print("Wrote \(sheetURL.path)")
