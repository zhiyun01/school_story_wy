import AppKit
import AVFoundation
import Foundation

struct SourceFrame {
    let id: String
    let image: CGImage
}

struct Beat {
    let start: Double
    let end: Double
    let ids: [String]
}

struct DialogueCue {
    let start: Double
    let character: String
    let text: String
}

struct FacePlacement {
    let mouth: CGPoint
    let scale: CGFloat
    let skin: NSColor
    let angle: CGFloat
}

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let outDir = root.appendingPathComponent("production_renders/final_delivery/humanized_opening")
let outURL = outDir.appendingPathComponent("subject_awake_humanized_classroom_opening_30fps_silent.mp4")
let qaDir = outDir.appendingPathComponent("qa_frames")
let cueURL = root.appendingPathComponent("production_audio/full_short_temp_mix/full_short_dialogue_cues.csv")

try? FileManager.default.removeItem(at: outURL)
try? FileManager.default.removeItem(at: qaDir)
try FileManager.default.createDirectory(at: qaDir, withIntermediateDirectories: true)

let width = 1280
let height = 720
let fps: Int32 = 30
let durationSeconds = 55.0
let totalFrames = Int(durationSeconds * Double(fps))
let qaFrames = [0, 120, 360, 540, 690, 840, 1020, 1260, 1500, 1640]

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

for frame in 1...25 {
    let path = String(format: "production_renders/frame_interpolation/head_raise/frames/head_raise_%03d.png", frame)
    if FileManager.default.fileExists(atPath: root.appendingPathComponent(path).path) {
        add(SourceFrame(id: String(format: "HR_%03d", frame), image: loadCG(path)))
    }
}

let headRaiseIDs = (1...25).map { String(format: "HR_%03d", $0) }.filter { sources[$0] != nil }

let beats: [Beat] = [
    Beat(start: 0.0, end: 7.0, ids: ["P01"]),
    Beat(start: 7.0, end: 8.2, ids: headRaiseIDs.isEmpty ? ["IB01_1", "IB01_2", "IB01_3", "IB01_4", "IB01_5", "IB01_6"] : headRaiseIDs),
    Beat(start: 8.2, end: 18.2, ids: ["IB01_6", "P02"]),
    Beat(start: 18.2, end: 24.0, ids: ["P03", "IB02_1"]),
    Beat(start: 24.0, end: 31.5, ids: ["P04", "IB02_2", "IB02_3", "IB02_4"]),
    Beat(start: 31.5, end: 43.5, ids: ["P06", "IB03_1", "IB03_2", "IB03_3", "IB03_4", "IB03_5", "IB03_6", "P07"]),
    Beat(start: 43.5, end: 55.0, ids: ["P08", "IB05_1", "IB05_2", "IB05_3", "IB06_1", "IB06_2", "P09"])
]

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

func seconds(_ time: String) -> Double {
    let parts = time.split(separator: ":")
    guard parts.count == 2, let minutes = Double(parts[0]), let seconds = Double(parts[1]) else {
        return 0
    }
    return minutes * 60 + seconds
}

let cues: [DialogueCue] = try String(contentsOf: cueURL, encoding: .utf8)
    .split(separator: "\n")
    .dropFirst()
    .compactMap { rawLine in
        let fields = parseCSVLine(String(rawLine))
        guard fields.count >= 6 else { return nil }
        let start = seconds(fields[1])
        guard start < durationSeconds else { return nil }
        return DialogueCue(start: start, character: fields[2], text: fields[5])
    }
    .sorted { $0.start < $1.start }

func cueEnd(index: Int) -> Double {
    let cue = cues[index]
    let nextStart = index + 1 < cues.count ? cues[index + 1].start : durationSeconds
    let readTime = min(4.4, max(1.3, Double(cue.text.count) / 17.5))
    return min(durationSeconds, max(cue.start + 0.85, min(nextStart - 0.08, cue.start + readTime)))
}

func activeCue(at time: Double, character: String) -> DialogueCue? {
    for (index, cue) in cues.enumerated() where cue.character == character {
        let speechEnd = min(cueEnd(index: index), cue.start + max(1.2, Double(cue.text.count) / 11.0))
        if time >= cue.start && time <= speechEnd {
            return cue
        }
    }
    return nil
}

func subtitle(at time: Double) -> String? {
    for (index, cue) in cues.enumerated() {
        if time >= cue.start && time <= cueEnd(index: index) {
            return cue.character == "Narrator" ? cue.text : "\(cue.character): \(cue.text)"
        }
    }
    return nil
}

func beatFor(time: Double) -> Beat {
    beats.first { time >= $0.start && time < $0.end } ?? beats.last!
}

func drawImage(_ image: CGImage, time: Double, localT: Double, in context: CGContext, alpha: CGFloat) {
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
    let push = CGFloat(1.012 + 0.018 * localT)
    drawW *= push
    drawH *= push
    let driftX = CGFloat(sin(time * 0.74) * 2.4 + sin(time * 1.9) * 0.8)
    let driftY = CGFloat(sin(time * 0.51) * 1.6)
    context.saveGState()
    context.setAlpha(alpha)
    context.draw(image, in: CGRect(x: (CGFloat(width) - drawW) / 2 + driftX, y: (CGFloat(height) - drawH) / 2 + driftY, width: drawW, height: drawH))
    context.restoreGState()
}

func drawBackground(frame: Int, in context: CGContext) {
    let time = Double(frame) / Double(fps)
    let beat = beatFor(time: time)
    let span = max(0.01, beat.end - beat.start)
    let localT = min(0.999, max(0.0, (time - beat.start) / span))
    let exact = localT * Double(beat.ids.count - 1)
    let index = min(beat.ids.count - 1, Int(floor(exact)))
    let nextIndex = min(beat.ids.count - 1, index + 1)
    let isFrameSequence = beat.ids.first?.hasPrefix("HR_") == true
    let blend = isFrameSequence ? 0 : CGFloat(exact - Double(index))

    context.setFillColor(NSColor.black.cgColor)
    context.fill(CGRect(x: 0, y: 0, width: width, height: height))

    let current = sources[beat.ids[index]]!.image
    let next = sources[beat.ids[nextIndex]]!.image
    drawImage(current, time: time, localT: localT, in: context, alpha: 1.0)
    if nextIndex != index {
        drawImage(next, time: time, localT: localT, in: context, alpha: blend)
    }

    if time >= 31.0 {
        let ramp = min(1.0, max(0.0, (time - 31.0) / 10.0))
        let pulse = CGFloat(0.08 + ramp * 0.28 + 0.05 * sin(time * 7.5))
        context.setFillColor(NSColor(calibratedRed: 0.05, green: 0.42, blue: 1.0, alpha: pulse).cgColor)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
    }

    if time >= 34.0 && time <= 43.0 {
        let x = CGFloat((time - 34.0) / 9.0) * CGFloat(width + 220) - 110
        context.setFillColor(NSColor(calibratedRed: 0.58, green: 0.86, blue: 1.0, alpha: 0.18).cgColor)
        context.fill(CGRect(x: x, y: 0, width: 44, height: CGFloat(height)))
    }
}

func placement(time: Double, character: String) -> FacePlacement? {
    let williamSkin = NSColor(calibratedRed: 0.78, green: 0.55, blue: 0.44, alpha: 0.62)

    switch character {
    case "William":
        if time >= 43.5 { return FacePlacement(mouth: CGPoint(x: 396, y: 438), scale: 0.42, skin: williamSkin, angle: 0.01) }
    default:
        return nil
    }
    return nil
}

func viseme(for cue: DialogueCue?, time: Double) -> String {
    guard let cue else { return "REST" }
    let letters = Array(cue.text.lowercased())
    guard !letters.isEmpty else { return "REST" }
    let progress = max(0.0, time - cue.start)
    let index = min(letters.count - 1, Int(progress * 12.0) % letters.count)
    let char = letters[index]
    if "bmp".contains(char) { return "MBP" }
    if "fv".contains(char) { return "FV" }
    if "oquw".contains(char) { return "O" }
    if "eeiy".contains(char) { return "EE" }
    if "a".contains(char) { return "AE" }
    if "?!".contains(char) { return "SHOUT" }
    if char == " " { return "REST" }
    return "WIDE"
}

func drawFace(character: String, time: Double, in context: CGContext) {
    guard let p = placement(time: time, character: character) else { return }
    let cue = activeCue(at: time, character: character)
    let shape = viseme(for: cue, time: time)
    let breathe = CGFloat(sin(time * 5.4 + Double(character.count)) * 1.8)
    let mouthPoint = CGPoint(x: p.mouth.x, y: p.mouth.y + breathe * (character == "William" ? 1.0 : 0.45))

    context.saveGState()
    context.translateBy(x: mouthPoint.x, y: mouthPoint.y)
    context.rotate(by: p.angle + CGFloat(sin(time * 2.1) * 0.008))
    context.translateBy(x: -mouthPoint.x, y: -mouthPoint.y)

    guard shape != "REST" else {
        context.setFillColor(NSColor(calibratedRed: 0.13, green: 0.04, blue: 0.045, alpha: 0.58).cgColor)
        context.fillEllipse(in: CGRect(x: mouthPoint.x - 10 * p.scale, y: mouthPoint.y - 2 * p.scale, width: 20 * p.scale, height: 4 * p.scale))
        context.restoreGState()
        return
    }

    let size: CGSize
    switch shape {
    case "MBP": size = CGSize(width: 28 * p.scale, height: 4 * p.scale)
    case "O": size = CGSize(width: 18 * p.scale, height: 20 * p.scale)
    case "EE": size = CGSize(width: 31 * p.scale, height: 7 * p.scale)
    case "SHOUT": size = CGSize(width: 34 * p.scale, height: 24 * p.scale)
    default: size = CGSize(width: 29 * p.scale, height: 12 * p.scale)
    }
    let mouth = CGRect(x: mouthPoint.x - size.width / 2, y: mouthPoint.y - size.height / 2, width: size.width, height: size.height)
    context.setFillColor(NSColor(calibratedRed: 0.13, green: 0.035, blue: 0.045, alpha: 0.74).cgColor)
    context.fillEllipse(in: mouth)
    if shape != "O" {
        context.setFillColor(NSColor(calibratedWhite: 0.96, alpha: 0.86).cgColor)
        context.fill(CGRect(x: mouth.minX + 4 * p.scale, y: mouth.maxY - 4.0 * p.scale, width: mouth.width - 8 * p.scale, height: 2.5 * p.scale))
    }

    context.restoreGState()
}

func drawHumanLife(frame: Int, in context: CGContext) {
    // Keep the clean pass free of pasted-on facial patches. The source plates
    // already contain William's drawn face; extra overlays looked distracting.
}

func drawSubtitle(_ text: String, in context: CGContext) {
    let rect = CGRect(x: 60, y: 42, width: CGFloat(width - 120), height: 116)
    let path = NSBezierPath(roundedRect: rect, xRadius: 12, yRadius: 12)
    context.setFillColor(NSColor.black.withAlphaComponent(0.70).cgColor)
    context.addPath(path.cgPath)
    context.fillPath()

    let style = NSMutableParagraphStyle()
    style.alignment = .center
    style.lineBreakMode = .byWordWrapping
    let attrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: 31, weight: .semibold),
        .foregroundColor: NSColor.white,
        .paragraphStyle: style
    ]

    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
    text.draw(in: rect.insetBy(dx: 28, dy: 24), withAttributes: attrs)
    NSGraphicsContext.restoreGraphicsState()
}

extension NSBezierPath {
    var cgPath: CGPath {
        let path = CGMutablePath()
        var points = [NSPoint](repeating: .zero, count: 3)
        for i in 0..<elementCount {
            switch element(at: i, associatedPoints: &points) {
            case .moveTo: path.move(to: points[0])
            case .lineTo: path.addLine(to: points[0])
            case .curveTo: path.addCurve(to: points[2], control1: points[0], control2: points[1])
            case .closePath: path.closeSubpath()
            @unknown default: break
            }
        }
        return path
    }
}

func drawFrame(_ frame: Int, in context: CGContext) {
    let time = Double(frame) / Double(fps)
    drawBackground(frame: frame, in: context)
    drawHumanLife(frame: frame, in: context)
    if let sub = subtitle(at: time) {
        drawSubtitle(sub, in: context)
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
        AVVideoAverageBitRateKey: 7_000_000,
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
    let bitmap = NSBitmapImageRep(cgImage: renderStill(frame: min(frame, totalFrames - 1)))
    if let data = bitmap.representation(using: .png, properties: [:]) {
        try data.write(to: qaDir.appendingPathComponent(String(format: "humanized_opening_%04d.png", frame)))
    }
}

input.markAsFinished()
writer.finishWriting {
    if writer.status == .completed {
        print("Wrote \(outURL.path)")
        print("Duration: \(durationSeconds)s at \(fps)fps")
        print("QA frames: \(qaFrames.count)")
    } else {
        print("Failed: \(writer.error?.localizedDescription ?? "unknown")")
        exit(1)
    }
    exit(0)
}
RunLoop.main.run()
