import AppKit
import AVFoundation
import Foundation

struct Shot {
    let id: String
    let scene: Int
    let sceneTitle: String
    let description: String
    let startFrame: Int
    let endFrame: Int
    let durationFrames: Int
    let assetPath: String
    let priority: String
}

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let manifestURL = root.appendingPathComponent("production_timeline/full_short_shot_manifest.csv")
let outputURL = root.appendingPathComponent("production_renders/full_short_animatic/subject_awake_full_short_animatic_silent.mp4")
let qaDir = root.appendingPathComponent("production_renders/full_short_animatic/qa_frames")
try? FileManager.default.removeItem(at: outputURL)
try? FileManager.default.removeItem(at: qaDir)
try FileManager.default.createDirectory(at: qaDir, withIntermediateDirectories: true)

let width = 1280
let height = 720
let fps: Int32 = 20

func parseCSVLine(_ line: String) -> [String] {
    var fields: [String] = []
    var current = ""
    var inQuotes = false
    var iterator = line.makeIterator()
    while let char = iterator.next() {
        if char == "\"" {
            if inQuotes, let next = iterator.next() {
                if next == "\"" {
                    current.append("\"")
                } else {
                    inQuotes = false
                    if next == "," {
                        fields.append(current)
                        current = ""
                    } else {
                        current.append(next)
                    }
                }
            } else {
                inQuotes.toggle()
            }
        } else if char == "," && !inQuotes {
            fields.append(current)
            current = ""
        } else {
            current.append(char)
        }
    }
    fields.append(current)
    return fields
}

let lines = try String(contentsOf: manifestURL, encoding: .utf8)
    .split(separator: "\n", omittingEmptySubsequences: true)
    .map(String.init)
let header = parseCSVLine(lines[0])
let rows = lines.dropFirst().map(parseCSVLine)
func value(_ row: [String], _ name: String) -> String {
    guard let index = header.firstIndex(of: name), index < row.count else { return "" }
    return row[index]
}

let shots = rows.map { row in
    Shot(
        id: value(row, "shot_id"),
        scene: Int(value(row, "scene")) ?? 0,
        sceneTitle: value(row, "scene_title"),
        description: value(row, "description"),
        startFrame: Int(value(row, "start_frame")) ?? 0,
        endFrame: Int(value(row, "end_frame")) ?? 0,
        durationFrames: Int(value(row, "duration_frames")) ?? 1,
        assetPath: value(row, "visual_asset"),
        priority: value(row, "animation_priority")
    )
}

let totalFrames = shots.map(\.durationFrames).reduce(0, +)
let qaFrames = [0, 600, 1100, 1600, 2400, 3200, 4300, 5200, 6200, 6799]

func loadImage(_ path: String) -> CGImage {
    let url = root.appendingPathComponent(path)
    guard let image = NSImage(contentsOf: url),
          let cg = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
        fatalError("Could not load \(path)")
    }
    return cg
}

var imageCache: [String: CGImage] = [:]
func imageForShot(_ shot: Shot) -> CGImage {
    if let cached = imageCache[shot.assetPath] { return cached }
    let image = loadImage(shot.assetPath)
    imageCache[shot.assetPath] = image
    return image
}

func shotForFrame(_ frame: Int) -> Shot {
    var low = 0
    var high = shots.count - 1
    while low <= high {
        let mid = (low + high) / 2
        let shot = shots[mid]
        if frame < shot.startFrame {
            high = mid - 1
        } else if frame > shot.endFrame {
            low = mid + 1
        } else {
            return shot
        }
    }
    return shots.last!
}

func sceneTint(scene: Int, frame: Int) -> NSColor? {
    switch scene {
    case 2:
        let pulse = 0.12 + 0.08 * sin(CGFloat(frame) / 11.0)
        return NSColor(calibratedRed: 0.05, green: 0.36, blue: 1.0, alpha: pulse)
    case 3, 4:
        return NSColor(calibratedRed: 0.03, green: 0.18, blue: 0.32, alpha: 0.08)
    case 7, 8, 9, 10:
        let pulse = 0.10 + 0.07 * sin(CGFloat(frame) / 9.0)
        return NSColor(calibratedRed: 0.02, green: 0.32, blue: 1.0, alpha: pulse)
    default:
        return nil
    }
}

let attrs: [String: Any] = [
    kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32ARGB,
    kCVPixelBufferWidthKey as String: width,
    kCVPixelBufferHeightKey as String: height,
    kCVPixelBufferCGImageCompatibilityKey as String: true,
    kCVPixelBufferCGBitmapContextCompatibilityKey as String: true
]

func makeBuffer() -> CVPixelBuffer {
    var buffer: CVPixelBuffer?
    let status = CVPixelBufferCreate(kCFAllocatorDefault, width, height, kCVPixelFormatType_32ARGB, attrs as CFDictionary, &buffer)
    guard status == kCVReturnSuccess, let buffer else { fatalError("Could not make buffer") }
    return buffer
}

func drawText(_ text: String, at point: CGPoint, size: CGFloat, weight: NSFont.Weight, color: NSColor, maxWidth: CGFloat? = nil) {
    let paragraph = NSMutableParagraphStyle()
    paragraph.lineBreakMode = .byTruncatingTail
    let attributes: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: size, weight: weight),
        .foregroundColor: color,
        .paragraphStyle: paragraph
    ]
    if let maxWidth {
        text.draw(in: CGRect(x: point.x, y: point.y, width: maxWidth, height: size * 1.6), withAttributes: attributes)
    } else {
        text.draw(at: point, withAttributes: attributes)
    }
}

func drawFrame(_ frame: Int, in context: CGContext) {
    let shot = shotForFrame(frame)
    let image = imageForShot(shot)
    let local = frame - shot.startFrame
    let t = CGFloat(local) / CGFloat(max(1, shot.durationFrames - 1))

    context.setFillColor(NSColor.black.cgColor)
    context.fill(CGRect(x: 0, y: 0, width: width, height: height))

    let imageAspect = CGFloat(image.width) / CGFloat(image.height)
    let canvasAspect = CGFloat(width) / CGFloat(height)
    var drawW: CGFloat
    var drawH: CGFloat
    if imageAspect > canvasAspect {
        drawH = CGFloat(height)
        drawW = drawH * imageAspect
    } else {
        drawW = CGFloat(width)
        drawH = drawW / imageAspect
    }

    let sceneDrift = CGFloat((shot.scene % 3) - 1) * 16.0
    let push = 1.015 + 0.025 * t
    drawW *= push
    drawH *= push
    let panX = sceneDrift * (t - 0.5)
    let panY = sin((CGFloat(frame) / 80.0) + CGFloat(shot.scene)) * 2.0
    context.draw(image, in: CGRect(x: (CGFloat(width) - drawW) / 2 + panX, y: (CGFloat(height) - drawH) / 2 + panY, width: drawW, height: drawH))

    if let tint = sceneTint(scene: shot.scene, frame: frame) {
        context.setFillColor(tint.cgColor)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
    }

    if local < 10 {
        let alpha = CGFloat(10 - local) / 10.0 * 0.18
        context.setFillColor(NSColor.black.withAlphaComponent(alpha).cgColor)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
    }

    context.setFillColor(NSColor.black.withAlphaComponent(0.42).cgColor)
    context.fill(CGRect(x: 0, y: 632, width: width, height: 88))

    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
    drawText(shot.id, at: CGPoint(x: 28, y: 684), size: 16, weight: .semibold, color: .white)
    drawText("Scene \(String(format: "%02d", shot.scene)) - \(shot.sceneTitle)", at: CGPoint(x: 28, y: 658), size: 15, weight: .medium, color: NSColor(calibratedWhite: 0.92, alpha: 1), maxWidth: 500)
    drawText(shot.description, at: CGPoint(x: 28, y: 636), size: 13, weight: .regular, color: NSColor(calibratedWhite: 0.84, alpha: 1), maxWidth: 920)
    drawText("\(String(format: "%05d", frame))/\(String(format: "%05d", totalFrames - 1))", at: CGPoint(x: 1136, y: 684), size: 14, weight: .medium, color: NSColor(calibratedWhite: 0.9, alpha: 1))
    NSGraphicsContext.restoreGraphicsState()

    let progressW = CGFloat(width) * CGFloat(frame + 1) / CGFloat(totalFrames)
    context.setFillColor(NSColor(calibratedRed: 0.10, green: 0.55, blue: 1.0, alpha: 0.86).cgColor)
    context.fill(CGRect(x: 0, y: 0, width: progressW, height: 5))
}

func renderBuffer(frame: Int) -> CVPixelBuffer {
    let buffer = makeBuffer()
    CVPixelBufferLockBaseAddress(buffer, [])
    defer { CVPixelBufferUnlockBaseAddress(buffer, []) }
    guard let base = CVPixelBufferGetBaseAddress(buffer) else { fatalError("No base") }
    let bytesPerRow = CVPixelBufferGetBytesPerRow(buffer)
    guard let context = CGContext(data: base, width: width, height: height, bitsPerComponent: 8, bytesPerRow: bytesPerRow, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue) else {
        fatalError("No context")
    }
    drawFrame(frame, in: context)
    return buffer
}

func renderStill(frame: Int) -> CGImage {
    guard let context = CGContext(
        data: nil,
        width: width,
        height: height,
        bitsPerComponent: 8,
        bytesPerRow: width * 4,
        space: CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else {
        fatalError("Could not make still context")
    }
    drawFrame(frame, in: context)
    guard let image = context.makeImage() else { fatalError("Could not make still") }
    return image
}

let writer = try AVAssetWriter(outputURL: outputURL, fileType: .mp4)
let settings: [String: Any] = [
    AVVideoCodecKey: AVVideoCodecType.h264,
    AVVideoWidthKey: width,
    AVVideoHeightKey: height,
    AVVideoCompressionPropertiesKey: [
        AVVideoAverageBitRateKey: 4_500_000,
        AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel
    ]
]
let input = AVAssetWriterInput(mediaType: .video, outputSettings: settings)
let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input, sourcePixelBufferAttributes: attrs)
guard writer.canAdd(input) else { fatalError("Cannot add writer input") }
writer.add(input)
writer.startWriting()
writer.startSession(atSourceTime: .zero)

for frame in 0..<totalFrames {
    while !input.isReadyForMoreMediaData {
        Thread.sleep(forTimeInterval: 0.004)
    }
    autoreleasepool {
        let buffer = renderBuffer(frame: frame)
        let time = CMTime(value: Int64(frame), timescale: fps)
        if !adaptor.append(buffer, withPresentationTime: time) {
            fatalError("Failed frame \(frame): \(writer.error?.localizedDescription ?? "unknown")")
        }
    }
}

for frame in qaFrames {
    let rep = NSBitmapImageRep(cgImage: renderStill(frame: min(frame, totalFrames - 1)))
    if let data = rep.representation(using: .png, properties: [:]) {
        try data.write(to: qaDir.appendingPathComponent(String(format: "full_short_animatic_%05d.png", frame)))
    }
}

input.markAsFinished()
writer.finishWriting {
    if writer.status == .completed {
        print("Wrote \(outputURL.path)")
        print("Frames: \(totalFrames)")
        print("Duration: \(String(format: "%.1f", Double(totalFrames) / Double(fps))) seconds")
        print("QA frames: \(qaFrames.count)")
    } else {
        print("Failed: \(writer.error?.localizedDescription ?? "unknown")")
        exit(1)
    }
    exit(0)
}
RunLoop.main.run()
