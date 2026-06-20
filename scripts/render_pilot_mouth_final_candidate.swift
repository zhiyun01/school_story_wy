import AppKit
import AVFoundation
import Foundation

struct SourceFrame {
    let id: String
    let image: CGImage
}

struct Segment {
    let start: Int
    let end: Int
    let sourceIDs: [String]
}

struct MouthPlacement {
    let point: CGPoint
    let scale: CGFloat
    let skin: NSColor
    let angle: CGFloat
}

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let mouthURL = root.appendingPathComponent("pilot_scene/lipsync/pilot_frame_mouth_map.csv")
let outURL = root.appendingPathComponent("pilot_scene/mouth_animation/render/classroom_freeze_mouth_final_candidate_silent.mp4")
let qaDir = root.appendingPathComponent("pilot_scene/mouth_animation/final_candidate_qa")
try? FileManager.default.removeItem(at: outURL)
try? FileManager.default.removeItem(at: qaDir)
try FileManager.default.createDirectory(at: qaDir, withIntermediateDirectories: true)

let width = 1280
let height = 720
let fps: Int32 = 20
let totalFrames = 1100
let qaFrames = [64, 140, 240, 360, 460, 620, 760, 900, 990]
let drawGeneratedMouthOverlays = true

func loadCG(_ path: String) -> CGImage {
    let url = root.appendingPathComponent(path)
    guard let ns = NSImage(contentsOf: url),
          let cg = ns.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
        fatalError("Could not load \(path)")
    }
    return cg
}

func cropPanels(_ path: String, prefix: String) -> [SourceFrame] {
    let sheet = loadCG(path)
    let panelW = sheet.width / 3
    let panelH = sheet.height / 2
    var result: [SourceFrame] = []
    for row in 0..<2 {
        for col in 0..<3 {
            let index = row * 3 + col + 1
            let rect = CGRect(x: col * panelW, y: row * panelH, width: panelW, height: panelH)
            if let crop = sheet.cropping(to: rect) {
                result.append(SourceFrame(id: "\(prefix)_\(index)", image: crop))
            }
        }
    }
    return result
}

var sources: [String: SourceFrame] = [:]
func add(_ frame: SourceFrame) { sources[frame.id] = frame }

[
    ("P01", "pilot_scene/final_keyframes/P01_normal_classroom_tables_fixed.png"),
    ("P02", "pilot_scene/final_keyframes/P02_william_notices_silence_orientation_fixed.png"),
    ("P03", "pilot_scene/final_keyframes/P03_jordan_maya_react_orientation_fixed.png"),
    ("P04", "pilot_scene/final_keyframes/P04_reyes_pauses_orientation_fixed.png"),
    ("P05", "pilot_scene/final_keyframes/P05_reyes_frozen_william_calls_orientation_fixed.png"),
    ("P06", "pilot_scene/final_keyframes/P06_blue_pulse_enters_orientation_fixed.png"),
    ("P07", "pilot_scene/final_keyframes/P07_jordan_maya_freeze_orientation_fixed.png"),
    ("P08", "pilot_scene/final_keyframes/P08_william_resists_pulse_orientation_fixed.png"),
    ("P09", "pilot_scene/final_keyframes/P09_william_runs_to_door_orientation_fixed.png")
].forEach { add(SourceFrame(id: $0.0, image: loadCG($0.1))) }

[
    ("IB01", "pilot_scene/inbetweens/IB01_william_looks_up_tables_fixed.png"),
    ("IB02", "pilot_scene/inbetweens/IB02_reyes_freezes_orientation_fixed.png"),
    ("IB03", "pilot_scene/inbetweens/IB03_blue_pulse_crosses_room_orientation_fixed.png"),
    ("IB04", "pilot_scene/inbetweens/IB04_jordan_maya_freeze_action_orientation_fixed.png"),
    ("IB05", "pilot_scene/inbetweens/IB05_william_resists_pulse_orientation_fixed.png"),
    ("IB06", "pilot_scene/inbetweens/IB06_william_runs_to_door_orientation_fixed.png")
].forEach { cropPanels($0.1, prefix: $0.0).forEach(add) }

let segments: [Segment] = [
    Segment(start: 0, end: 99, sourceIDs: ["P01", "IB01_1", "IB01_2"]),
    Segment(start: 100, end: 199, sourceIDs: ["IB01_3", "IB01_4", "IB01_5", "IB01_6", "P02"]),
    Segment(start: 200, end: 319, sourceIDs: ["P03"]),
    Segment(start: 320, end: 419, sourceIDs: ["P04", "IB02_1", "IB02_2", "IB02_3"]),
    Segment(start: 420, end: 539, sourceIDs: ["IB02_4", "IB02_5", "IB02_6", "P05"]),
    Segment(start: 540, end: 679, sourceIDs: ["P06", "IB03_1", "IB03_2", "IB03_3", "IB03_4", "IB03_5", "IB03_6"]),
    Segment(start: 680, end: 819, sourceIDs: ["P07"]),
    Segment(start: 820, end: 959, sourceIDs: ["P08"]),
    Segment(start: 960, end: 1099, sourceIDs: ["IB06_1", "IB06_2", "IB06_3", "IB06_4", "IB06_5", "IB06_6", "P09"])
]

func segmentForFrame(_ frame: Int) -> Segment {
    segments.first { frame >= $0.start && frame <= $0.end } ?? segments.last!
}

func sourceForFrame(_ frame: Int) -> (SourceFrame, Double) {
    let segment = segmentForFrame(frame)
    let span = max(1, segment.end - segment.start + 1)
    let local = frame - segment.start
    let index = min(segment.sourceIDs.count - 1, local * segment.sourceIDs.count / span)
    let id = segment.sourceIDs[index]
    guard let source = sources[id] else { fatalError("Missing source \(id)") }
    return (source, Double(local) / Double(span))
}

func parseCSVLine(_ line: String) -> [String] {
    var fields: [String] = []
    var current = ""
    var inQuotes = false
    for char in line {
        if char == "\"" {
            inQuotes.toggle()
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

let mouthRows = try String(contentsOf: mouthURL, encoding: .utf8)
    .split(separator: "\n")
    .dropFirst()
    .map { parseCSVLine(String($0)) }

func mouthShape(frame: Int, character: String) -> String {
    guard frame >= 0 && frame < mouthRows.count else { return "REST" }
    let row = mouthRows[frame]
    switch character {
    case "William": return row[2]
    case "Mr. Reyes": return row[3]
    case "Jordan": return row[4]
    case "Maya": return row[5]
    default: return "REST"
    }
}

func placement(frame: Int, character: String) -> MouthPlacement? {
    let williamSkin = NSColor(calibratedRed: 0.78, green: 0.55, blue: 0.44, alpha: 0.68)
    let reyesSkin = NSColor(calibratedRed: 0.60, green: 0.42, blue: 0.33, alpha: 0.66)
    let jordanSkin = NSColor(calibratedRed: 0.70, green: 0.49, blue: 0.39, alpha: 0.66)
    let mayaSkin = NSColor(calibratedRed: 0.64, green: 0.45, blue: 0.36, alpha: 0.66)

    switch character {
    case "Mr. Reyes":
        if frame < 33 { return MouthPlacement(point: CGPoint(x: 760, y: 575), scale: 0.42, skin: reyesSkin, angle: -0.02) }
        if frame >= 320 && frame < 420 { return MouthPlacement(point: CGPoint(x: 805, y: 300), scale: 0.92, skin: reyesSkin, angle: -0.02) }
        return nil
    case "William":
        if frame >= 100 && frame < 200 { return MouthPlacement(point: CGPoint(x: 635, y: 338), scale: 0.76, skin: williamSkin, angle: 0.02) }
        if frame >= 420 && frame < 540 { return MouthPlacement(point: CGPoint(x: 455, y: 372), scale: 0.88, skin: williamSkin, angle: -0.03) }
        if frame >= 820 && frame < 1060 { return MouthPlacement(point: CGPoint(x: 545, y: 354), scale: 0.94, skin: williamSkin, angle: 0.01) }
        return nil
    case "Jordan":
        if frame >= 200 && frame < 320 { return MouthPlacement(point: CGPoint(x: 460, y: 342), scale: 0.78, skin: jordanSkin, angle: -0.02) }
        if frame >= 420 && frame < 540 { return MouthPlacement(point: CGPoint(x: 730, y: 348), scale: 0.76, skin: jordanSkin, angle: 0.03) }
        return nil
    case "Maya":
        if frame >= 200 && frame < 320 { return MouthPlacement(point: CGPoint(x: 745, y: 346), scale: 0.76, skin: mayaSkin, angle: 0.01) }
        if frame >= 600 && frame < 820 { return MouthPlacement(point: CGPoint(x: 745, y: 338), scale: 0.80, skin: mayaSkin, angle: 0.02) }
        return nil
    default:
        return nil
    }
}

func bluePulseAlpha(_ frame: Int) -> CGFloat {
    if frame < 540 { return 0 }
    if frame <= 679 { return CGFloat(frame - 540) / 139.0 * 0.22 }
    if frame <= 819 { return 0.22 + CGFloat(frame - 680) / 139.0 * 0.18 }
    if frame <= 959 { return 0.42 + (0.5 + 0.5 * sin(CGFloat(frame) / 9.0)) * 0.16 }
    return max(0.08, 0.28 - CGFloat(frame - 960) / 139.0 * 0.20)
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

func drawBackground(frame: Int, in context: CGContext) {
    let (source, localT) = sourceForFrame(frame)
    context.setFillColor(NSColor.black.cgColor)
    context.fill(CGRect(x: 0, y: 0, width: width, height: height))

    let image = source.image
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
    let push = 1.01 + CGFloat(localT) * 0.025
    drawW *= push
    drawH *= push
    let drift = sin(CGFloat(frame) / 45.0) * 2.0
    context.draw(image, in: CGRect(x: (CGFloat(width) - drawW) / 2 + drift, y: (CGFloat(height) - drawH) / 2, width: drawW, height: drawH))

    let pulse = bluePulseAlpha(frame)
    if pulse > 0 {
        context.setFillColor(NSColor(calibratedRed: 0.07, green: 0.46, blue: 1.0, alpha: pulse).cgColor)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
    }
}

func shapeSize(_ shape: String, scale: CGFloat) -> CGSize {
    let base: CGSize
    switch shape {
    case "MBP": base = CGSize(width: 26, height: 5)
    case "O": base = CGSize(width: 18, height: 20)
    case "U": base = CGSize(width: 17, height: 13)
    case "FV": base = CGSize(width: 26, height: 8)
    case "SHOUT": base = CGSize(width: 31, height: 24)
    case "WIDE": base = CGSize(width: 31, height: 11)
    case "EE": base = CGSize(width: 29, height: 7)
    default: base = CGSize(width: 25, height: 12)
    }
    return CGSize(width: base.width * scale, height: base.height * scale)
}

func drawMouth(_ shape: String, placement: MouthPlacement, in context: CGContext) {
    guard shape != "REST" else { return }
    let size = shapeSize(shape, scale: placement.scale)
    let patch = CGRect(
        x: placement.point.x - size.width * 0.72,
        y: placement.point.y - size.height * 0.90,
        width: size.width * 1.44,
        height: max(14, size.height * 1.85)
    )

    context.saveGState()
    context.translateBy(x: placement.point.x, y: placement.point.y)
    context.rotate(by: placement.angle)
    context.translateBy(x: -placement.point.x, y: -placement.point.y)

    context.setFillColor(placement.skin.cgColor)
    context.fillEllipse(in: patch)

    let shadow = CGRect(
        x: placement.point.x - size.width * 0.56,
        y: placement.point.y - size.height * 0.18,
        width: size.width * 1.12,
        height: max(3, size.height * 0.38)
    )
    context.setFillColor(NSColor(calibratedRed: 0.20, green: 0.10, blue: 0.09, alpha: 0.22).cgColor)
    context.fillEllipse(in: shadow)

    let mouth = CGRect(x: placement.point.x - size.width / 2, y: placement.point.y - size.height / 2, width: size.width, height: size.height)
    context.setFillColor(NSColor(calibratedRed: 0.14, green: 0.035, blue: 0.045, alpha: 0.96).cgColor)

    switch shape {
    case "MBP":
        let line = CGRect(x: mouth.minX, y: placement.point.y - 1.4, width: mouth.width, height: 2.8)
        context.fillEllipse(in: line)
    case "FV":
        context.fillEllipse(in: mouth)
        context.setFillColor(NSColor(calibratedWhite: 0.92, alpha: 0.92).cgColor)
        context.fill(CGRect(x: mouth.minX + 3, y: mouth.midY, width: mouth.width - 6, height: 3.2))
    case "EE":
        context.fillEllipse(in: CGRect(x: mouth.minX, y: mouth.midY - 2.5, width: mouth.width, height: 5.0))
        context.setFillColor(NSColor(calibratedWhite: 0.95, alpha: 0.88).cgColor)
        context.fill(CGRect(x: mouth.minX + 5, y: mouth.midY - 0.5, width: mouth.width - 10, height: 2.2))
    case "O", "U":
        context.fillEllipse(in: mouth)
        context.setFillColor(NSColor(calibratedRed: 0.64, green: 0.16, blue: 0.20, alpha: 0.70).cgColor)
        context.fillEllipse(in: mouth.insetBy(dx: mouth.width * 0.28, dy: mouth.height * 0.62))
    case "SHOUT":
        context.fillEllipse(in: mouth)
        context.setFillColor(NSColor(calibratedWhite: 0.95, alpha: 0.90).cgColor)
        context.fill(CGRect(x: mouth.minX + 5, y: mouth.maxY - mouth.height * 0.30, width: mouth.width - 10, height: 3.4))
        context.setFillColor(NSColor(calibratedRed: 0.65, green: 0.15, blue: 0.19, alpha: 0.72).cgColor)
        context.fillEllipse(in: CGRect(x: mouth.minX + 7, y: mouth.minY + 4, width: mouth.width - 14, height: mouth.height * 0.30))
    default:
        context.fillEllipse(in: mouth)
        context.setFillColor(NSColor(calibratedWhite: 0.96, alpha: 0.86).cgColor)
        context.fill(CGRect(x: mouth.minX + 4, y: mouth.maxY - 4.5, width: mouth.width - 8, height: 2.6))
    }

    context.restoreGState()
}

func drawFrame(_ frame: Int, in context: CGContext) {
    drawBackground(frame: frame, in: context)
    if drawGeneratedMouthOverlays {
        for character in ["William", "Mr. Reyes", "Jordan", "Maya"] {
            if let p = placement(frame: frame, character: character) {
                drawMouth(mouthShape(frame: frame, character: character), placement: p, in: context)
            }
        }
    }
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
    guard let bitmap = CGContext(
        data: nil,
        width: width,
        height: height,
        bitsPerComponent: 8,
        bytesPerRow: width * 4,
        space: CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else {
        fatalError("No still context")
    }
    drawFrame(frame, in: bitmap)
    guard let image = bitmap.makeImage() else { fatalError("No still image") }
    return image
}

let writer = try AVAssetWriter(outputURL: outURL, fileType: .mp4)
let settings: [String: Any] = [
    AVVideoCodecKey: AVVideoCodecType.h264,
    AVVideoWidthKey: width,
    AVVideoHeightKey: height,
    AVVideoCompressionPropertiesKey: [
        AVVideoAverageBitRateKey: 6_500_000,
        AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel
    ]
]
let input = AVAssetWriterInput(mediaType: .video, outputSettings: settings)
let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input, sourcePixelBufferAttributes: attrs)
guard writer.canAdd(input) else { fatalError("Cannot add input") }
writer.add(input)
writer.startWriting()
writer.startSession(atSourceTime: .zero)

for frame in 0..<totalFrames {
    while !input.isReadyForMoreMediaData {
        Thread.sleep(forTimeInterval: 0.005)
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
    let bitmap = NSBitmapImageRep(cgImage: renderStill(frame: frame))
    if let data = bitmap.representation(using: .png, properties: [:]) {
        try data.write(to: qaDir.appendingPathComponent(String(format: "mouth_final_candidate_%04d.png", frame)))
    }
}

input.markAsFinished()
writer.finishWriting {
    if writer.status == .completed {
        print("Wrote \(outURL.path)")
        print("QA frames: \(qaFrames.count)")
    } else {
        print("Failed: \(writer.error?.localizedDescription ?? "unknown")")
        exit(1)
    }
    exit(0)
}
RunLoop.main.run()
