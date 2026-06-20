import AppKit
import AVFoundation
import Foundation

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let outputDir = root.appendingPathComponent("production_renders/final_delivery")
let clearVoiceURL = outputDir.appendingPathComponent("subject_awake_improved_clear_voice_30fps_subtitled.mp4")
let fallbackURL = outputDir.appendingPathComponent("subject_awake_improved_clear_30fps_subtitled.mp4")
let videoURL = FileManager.default.fileExists(atPath: clearVoiceURL.path) ? clearVoiceURL : fallbackURL
let qaDir = outputDir.appendingPathComponent("qa_improved_clear")
let denseDir = outputDir.appendingPathComponent("qa_improved_clear_dense")
let sheetURL = outputDir.appendingPathComponent("improved_clear_contact_sheet.png")
let denseSheetURL = outputDir.appendingPathComponent("improved_clear_dense_contact_sheet.png")

try? FileManager.default.removeItem(at: qaDir)
try? FileManager.default.removeItem(at: denseDir)
try FileManager.default.createDirectory(at: qaDir, withIntermediateDirectories: true)
try FileManager.default.createDirectory(at: denseDir, withIntermediateDirectories: true)

func saveFrame(from generator: AVAssetImageGenerator, at seconds: Double, to url: URL) throws {
    let cg = try generator.copyCGImage(at: CMTime(seconds: seconds, preferredTimescale: 600), actualTime: nil)
    let rep = NSBitmapImageRep(cgImage: cg)
    guard let data = rep.representation(using: .png, properties: [:]) else {
        fatalError("Could not encode \(url.lastPathComponent)")
    }
    try data.write(to: url)
}

func makeSheet(files: [URL], labels: [String], cols: Int, thumbW: Int, thumbH: Int, labelH: Int, output: URL) throws {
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
        fatalError("Could not create sheet context")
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

        let attrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: cols <= 3 ? 15 : 11, weight: .medium),
            .foregroundColor: NSColor(calibratedWhite: 0.12, alpha: 1)
        ]
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
        labels[index].draw(at: CGPoint(x: x + 8, y: y + 6), withAttributes: attrs)
        NSGraphicsContext.restoreGraphicsState()
    }

    guard let sheet = context.makeImage() else { fatalError("Could not make sheet") }
    let rep = NSBitmapImageRep(cgImage: sheet)
    guard let data = rep.representation(using: .png, properties: [:]) else { fatalError("Could not encode sheet") }
    try data.write(to: output)
}

let asset = AVURLAsset(url: videoURL)
let duration = try await asset.load(.duration)
let videoTracks = try await asset.loadTracks(withMediaType: .video)
let audioTracks = try await asset.loadTracks(withMediaType: .audio)
let frameRate = try await videoTracks.first?.load(.nominalFrameRate) ?? 0

let generator = AVAssetImageGenerator(asset: asset)
generator.appliesPreferredTrackTransform = true
generator.maximumSize = CGSize(width: 1280, height: 720)

let keyTimes: [(String, Double)] = [
    ("000 classroom caption", 5.0),
    ("001 william notices", 16.0),
    ("002 hallway movement", 92.0),
    ("003 cafeteria action", 133.0),
    ("004 gym run", 166.0),
    ("005 catwalk", 186.0),
    ("006 science wing", 205.0),
    ("007 lab reveal", 236.0),
    ("008 lab fight", 275.0),
    ("009 final pull", 319.0),
    ("010 school wakes", 329.0),
    ("011 ending caption", 339.0)
]

var keyFiles: [URL] = []
var keyLabels: [String] = []
for (label, seconds) in keyTimes {
    let file = qaDir.appendingPathComponent(label.replacingOccurrences(of: " ", with: "_") + ".png")
    try saveFrame(from: generator, at: seconds, to: file)
    keyFiles.append(file)
    keyLabels.append(label)
}
try makeSheet(files: keyFiles, labels: keyLabels, cols: 3, thumbW: 426, thumbH: 240, labelH: 32, output: sheetURL)

var denseFiles: [URL] = []
var denseLabels: [String] = []
for seconds in stride(from: 0.0, through: 340.0, by: 10.0) {
    let file = denseDir.appendingPathComponent(String(format: "movie_%06.2fs.png", seconds))
    try saveFrame(from: generator, at: seconds, to: file)
    denseFiles.append(file)
    denseLabels.append(String(format: "%06.2f sec", seconds))
}
try makeSheet(files: denseFiles, labels: denseLabels, cols: 5, thumbW: 256, thumbH: 144, labelH: 24, output: denseSheetURL)

print("Wrote \(sheetURL.path)")
print("Wrote \(denseSheetURL.path)")
print("Duration: \(String(format: "%.1f", CMTimeGetSeconds(duration))) seconds")
print("Frame rate: \(String(format: "%.1f", frameRate)) fps")
print("Tracks: \(videoTracks.count) video, \(audioTracks.count) audio")
