import AppKit
import AVFoundation
import Foundation

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let outputDir = root.appendingPathComponent("production_renders/final_delivery")
let clearVoiceURL = outputDir.appendingPathComponent("subject_awake_improved_clear_voice_30fps_subtitled.mp4")
let fallbackURL = outputDir.appendingPathComponent("subject_awake_improved_clear_30fps_subtitled.mp4")
let videoURL = FileManager.default.fileExists(atPath: clearVoiceURL.path) ? clearVoiceURL : fallbackURL
let qaDir = outputDir.appendingPathComponent("qa_improved_clear_first_minute")
let sheetURL = outputDir.appendingPathComponent("improved_clear_first_minute_sheet.png")

try? FileManager.default.removeItem(at: qaDir)
try FileManager.default.createDirectory(at: qaDir, withIntermediateDirectories: true)

func saveFrame(from generator: AVAssetImageGenerator, at seconds: Double, to url: URL) throws {
    let cg = try generator.copyCGImage(at: CMTime(seconds: seconds, preferredTimescale: 600), actualTime: nil)
    let rep = NSBitmapImageRep(cgImage: cg)
    guard let data = rep.representation(using: .png, properties: [:]) else { fatalError("Could not encode frame") }
    try data.write(to: url)
}

func makeSheet(files: [URL], labels: [String], output: URL) throws {
    let cols = 5
    let thumbW = 256
    let thumbH = 144
    let labelH = 24
    let rows = Int(ceil(Double(files.count) / Double(cols)))
    let width = cols * thumbW
    let height = rows * (thumbH + labelH)

    guard let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
        fatalError("Could not create sheet")
    }
    context.setFillColor(NSColor.white.cgColor)
    context.fill(CGRect(x: 0, y: 0, width: width, height: height))

    for (index, file) in files.enumerated() {
        guard let ns = NSImage(contentsOf: file),
              let image = ns.cgImage(forProposedRect: nil, context: nil, hints: nil) else { continue }
        let col = index % cols
        let row = index / cols
        let x = col * thumbW
        let y = height - ((row + 1) * (thumbH + labelH))
        context.draw(image, in: CGRect(x: x, y: y + labelH, width: thumbW, height: thumbH))
        let attrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 11, weight: .medium),
            .foregroundColor: NSColor(calibratedWhite: 0.12, alpha: 1)
        ]
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
        labels[index].draw(at: CGPoint(x: x + 8, y: y + 6), withAttributes: attrs)
        NSGraphicsContext.restoreGraphicsState()
    }

    guard let sheet = context.makeImage() else { fatalError("Could not make image") }
    let rep = NSBitmapImageRep(cgImage: sheet)
    guard let data = rep.representation(using: .png, properties: [:]) else { fatalError("Could not encode sheet") }
    try data.write(to: output)
}

let asset = AVURLAsset(url: videoURL)
let generator = AVAssetImageGenerator(asset: asset)
generator.appliesPreferredTrackTransform = true
generator.maximumSize = CGSize(width: 1280, height: 720)

var files: [URL] = []
var labels: [String] = []
for seconds in stride(from: 0.0, through: 60.0, by: 2.0) {
    let file = qaDir.appendingPathComponent(String(format: "first_minute_%05.2fs.png", seconds))
    try saveFrame(from: generator, at: seconds, to: file)
    files.append(file)
    labels.append(String(format: "%05.2f sec", seconds))
}
try makeSheet(files: files, labels: labels, output: sheetURL)
print("Wrote \(sheetURL.path)")
