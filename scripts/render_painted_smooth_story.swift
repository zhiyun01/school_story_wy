import AppKit
import AVFoundation
import Foundation

struct Beat {
    let start: Double
    let end: Double
    let image: String
    let subtitle: String
    let motion: String
}

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let outDir = root.appendingPathComponent("production_renders/painted_smooth_rebuild")
try FileManager.default.createDirectory(at: outDir, withIntermediateDirectories: true)
let outputURL = outDir.appendingPathComponent("subject_awake_painted_smooth_silent.mp4")
try? FileManager.default.removeItem(at: outputURL)

let width = 1280
let height = 720
let fps: Int32 = 30
let duration = 76.0
let totalFrames = Int(duration * Double(fps))

let beats: [Beat] = [
    Beat(start: 0, end: 4, image: "production_renders/final_candidate/qa_final_candidate/000_classroom.png", subtitle: "SUBJECT AWAKE", motion: "title"),
    Beat(start: 4, end: 7, image: "production_renders/final_candidate/qa_final_candidate/000_classroom.png", subtitle: "The room goes quiet before anyone understands.", motion: "opening_tension"),
    Beat(start: 7, end: 10, image: "production_renders/final_candidate/qa_final_candidate/000_classroom.png", subtitle: "William hears the buzz before anyone else.", motion: "william_notice"),
    Beat(start: 10, end: 13, image: "production_renders/final_candidate/qa_final_candidate/000_classroom.png", subtitle: "His friends notice something is wrong too.", motion: "friends_notice"),
    Beat(start: 13, end: 16, image: "production_renders/final_candidate/qa_final_candidate/001_pulse.png", subtitle: "A blue pulse slips into the room.", motion: "pulse"),
    Beat(start: 16, end: 19, image: "production_renders/final_candidate/qa_final_candidate/001_pulse.png", subtitle: "Mr. Reyes freezes mid-lesson.", motion: "teacher_freeze"),
    Beat(start: 19, end: 22, image: "production_renders/final_candidate/qa_final_candidate/001_pulse.png", subtitle: "Everyone stops. William still moves.", motion: "william_moves"),
    Beat(start: 22, end: 25, image: "production_renders/final_candidate/qa_final_candidate/002_hallway_agents.png", subtitle: "The hallway is frozen like a photo.", motion: "hallway_walk"),
    Beat(start: 25, end: 28, image: "production_renders/final_candidate/qa_final_candidate/002_hallway_agents.png", subtitle: "The intercom names him: Subject Awake.", motion: "intercom"),
    Beat(start: 28, end: 31, image: "production_renders/final_candidate/qa_final_candidate/002_hallway_agents.png", subtitle: "Agents arrive before he can understand why.", motion: "agents_arrive"),
    Beat(start: 31, end: 34, image: "production_renders/final_candidate/qa_final_candidate/003_cafeteria.png", subtitle: "William runs because nobody else can.", motion: "hero_card"),
    Beat(start: 34, end: 37, image: "production_renders/final_candidate/qa_final_candidate/003_cafeteria.png", subtitle: "The cafeteria is full of frozen faces.", motion: "cafeteria_hide"),
    Beat(start: 37, end: 40, image: "production_renders/final_candidate/qa_final_candidate/003_cafeteria.png", subtitle: "A tray crash gives him one tiny chance.", motion: "cafeteria_chase"),
    Beat(start: 40, end: 43, image: "production_renders/final_candidate/qa_final_candidate/004_catwalk.png", subtitle: "He climbs above the gym with agents below.", motion: "catwalk_climb"),
    Beat(start: 43, end: 46, image: "production_renders/final_candidate/qa_final_candidate/004_catwalk.png", subtitle: "A beam nearly knocks him off the catwalk.", motion: "catwalk_beam"),
    Beat(start: 46, end: 49, image: "production_renders/final_candidate/qa_final_candidate/005_science_wing.png", subtitle: "The blue hum pulls him toward science wing.", motion: "science_pull"),
    Beat(start: 49, end: 52, image: "production_renders/final_candidate/qa_final_candidate/005_science_wing.png", subtitle: "Every step hurts, but he keeps going.", motion: "science_push"),
    Beat(start: 52, end: 55, image: "production_renders/final_candidate/qa_final_candidate/006_lab_reveal.png", subtitle: "In the lab, the machine explains everything.", motion: "lab_machine"),
    Beat(start: 55, end: 58, image: "production_renders/final_candidate/qa_final_candidate/006_lab_reveal.png", subtitle: "The director knew William would wake up.", motion: "lab_director"),
    Beat(start: 58, end: 61, image: "production_renders/final_candidate/qa_final_candidate/007_lab_fight.png", subtitle: "They want to control him, not save the school.", motion: "lab_threat"),
    Beat(start: 61, end: 64, image: "production_renders/final_candidate/qa_final_candidate/008_final_pull.png", subtitle: "William chooses everyone else anyway.", motion: "choice"),
    Beat(start: 64, end: 67, image: "production_renders/final_candidate/qa_final_candidate/008_final_pull.png", subtitle: "One pull breaks the freeze field.", motion: "final_pull"),
    Beat(start: 67, end: 70, image: "production_renders/final_candidate/qa_final_candidate/010_school_wakes.png", subtitle: "The whole school breathes again.", motion: "wake"),
    Beat(start: 70, end: 73, image: "production_renders/final_candidate/qa_final_candidate/010_school_wakes.png", subtitle: "No one saw the fight. He saved them anyway.", motion: "wake"),
    Beat(start: 73, end: 76, image: "production_renders/final_candidate/qa_final_candidate/011_note_ending.png", subtitle: "Then the note proves it is not over.", motion: "ending")
]

let attrs: [String: Any] = [
    kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32ARGB,
    kCVPixelBufferWidthKey as String: width,
    kCVPixelBufferHeightKey as String: height,
    kCVPixelBufferCGImageCompatibilityKey as String: true,
    kCVPixelBufferCGBitmapContextCompatibilityKey as String: true
]

var imageCache: [String: CGImage] = [:]

func loadImage(_ path: String) -> CGImage {
    if let cached = imageCache[path] { return cached }
    let url = root.appendingPathComponent(path)
    guard let ns = NSImage(contentsOf: url),
          let cg = ns.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
        fatalError("Could not load \(path)")
    }
    imageCache[path] = cg
    return cg
}

func beat(at time: Double) -> Beat {
    beats.first { time >= $0.start && time < $0.end } ?? beats.last!
}

func beatIndex(at time: Double) -> Int {
    beats.firstIndex { time >= $0.start && time < $0.end } ?? beats.count - 1
}

func ease(_ x: CGFloat) -> CGFloat {
    let t = max(0, min(1, x))
    return t * t * (3 - 2 * t)
}

func localT(_ time: Double, _ beat: Beat) -> CGFloat {
    ease(CGFloat((time - beat.start) / (beat.end - beat.start)))
}

func drawText(_ text: String, rect: CGRect, size: CGFloat, weight: NSFont.Weight = .bold, color: NSColor = .white, align: NSTextAlignment = .center) {
    let style = NSMutableParagraphStyle()
    style.alignment = align
    style.lineBreakMode = .byWordWrapping
    let attrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: size, weight: weight),
        .foregroundColor: color,
        .paragraphStyle: style
    ]
    text.draw(in: rect, withAttributes: attrs)
}

func strokeLine(_ context: CGContext, _ a: CGPoint, _ b: CGPoint, width: CGFloat, color: NSColor) {
    context.setStrokeColor(color.cgColor)
    context.setLineWidth(width)
    context.setLineCap(.round)
    context.move(to: a)
    context.addLine(to: b)
    context.strokePath()
}

func camera(for beat: Beat, time: Double) -> (scale: CGFloat, x: CGFloat, y: CGFloat) {
    let t = localT(time, beat)
    let sway = CGFloat(sin(time * 2.4)) * 5
    switch beat.motion {
    case "title":
        return (1.04, 0, -6)
    case "classroom", "classroom_wide", "opening_tension":
        return (1.06 + t * 0.055, -36 * t, 4 + sway * 0.25)
    case "william_notice":
        return (1.28 + t * 0.14, -250 - 75 * t, -58 + sway * 0.2)
    case "friends_notice":
        return (1.24 + t * 0.08, 150 - 75 * t, -48 + sway * 0.2)
    case "cold_open":
        return (1.32 - t * 0.08, -210 + sway * 1.5, -58)
    case "pulse":
        return (1.16 + t * 0.055, -50 + sway, -4)
    case "freeze", "teacher_freeze":
        return (1.24 + t * 0.08, 120 - 140 * t, -36 + sway * 0.25)
    case "william_moves":
        return (1.32 + t * 0.06, -260 + 120 * t, -70 + sway * 0.25)
    case "hallway_walk":
        return (1.18, -180 + 250 * t, -18 + sway * 0.2)
    case "hallway_alert", "intercom":
        return (1.13 + t * 0.05, 40 - 150 * t, -8)
    case "agents_arrive":
        return (1.20 + t * 0.05, 190 - 260 * t, -30)
    case "cafeteria_hide":
        return (1.18 + t * 0.04, -180 + 120 * t, -18)
    case "cafeteria_chase", "cold_chase":
        return (1.22, -220 + 360 * t + sway * 1.6, -34)
    case "catwalk", "catwalk_climb":
        return (1.16, -250 + 420 * t + sway, -24)
    case "catwalk_beam":
        return (1.28, 120 - 360 * t + sway, -50)
    case "science", "science_pull":
        return (1.10 + t * 0.04, -60 + 120 * t, 0)
    case "science_push":
        return (1.22 + t * 0.04, 130 - 220 * t, -36)
    case "lab_reveal", "lab_machine":
        return (1.10 + t * 0.08, -85 + 85 * t, -12)
    case "lab_director":
        return (1.20 + t * 0.06, -230 + 130 * t, -42)
    case "lab_threat":
        return (1.16 + t * 0.06, 40 - 160 * t, -22)
    case "final_pull", "choice":
        return (1.16 + t * 0.08, -130 + 180 * t, -18)
    case "wake":
        return (1.08, -85 + 160 * t, -8)
    case "ending":
        return (1.12 + t * 0.03, 70 * t, -4)
    default:
        return (1.08, 0, 0)
    }
}

func drawImage(_ image: CGImage, in context: CGContext, scale: CGFloat, x: CGFloat, y: CGFloat, alpha: CGFloat = 1) {
    context.saveGState()
    context.setAlpha(alpha)
    let drawW = CGFloat(width) * scale
    let drawH = CGFloat(height) * scale
    context.draw(image, in: CGRect(x: (CGFloat(width) - drawW) / 2 + x, y: (CGFloat(height) - drawH) / 2 + y, width: drawW, height: drawH))
    context.restoreGState()
}

func drawSubtitle(_ context: CGContext, _ text: String) {
    let box = CGRect(x: 70, y: 14, width: 1140, height: 116)
    context.setFillColor(NSColor.black.withAlphaComponent(0.62).cgColor)
    context.fill(box)
    context.setStrokeColor(NSColor.white.withAlphaComponent(0.85).cgColor)
    context.setLineWidth(3)
    context.stroke(box)
    drawText(text, rect: CGRect(x: 105, y: 28, width: 1070, height: 82), size: 34, weight: .heavy)
}

func drawTitle(_ context: CGContext, time: Double) {
    context.setFillColor(NSColor.black.cgColor)
    context.fill(CGRect(x: 0, y: 0, width: width, height: height))
    let reveal = min(1, CGFloat(time / 0.75))
    let endFade = time > 3.35 ? max(0.0, 1.0 - CGFloat((time - 3.35) / 0.65)) : 1.0
    let alpha = reveal * max(0.32, endFade)
    let lift = CGFloat(1.0 - reveal) * -18

    strokeLine(context, CGPoint(x: 315, y: 280), CGPoint(x: 965, y: 280), width: 4, color: NSColor.systemBlue.withAlphaComponent(0.65 * alpha))
    strokeLine(context, CGPoint(x: 406, y: 548), CGPoint(x: 874, y: 548), width: 2, color: NSColor.white.withAlphaComponent(0.42 * alpha))

    drawText("SUBJECT", rect: CGRect(x: 150, y: 406 + lift, width: 980, height: 110), size: 100, weight: .heavy, color: NSColor.white.withAlphaComponent(alpha))
    drawText("AWAKE", rect: CGRect(x: 150, y: 286 + lift, width: 980, height: 124), size: 124, weight: .heavy, color: NSColor.systemBlue.withAlphaComponent(alpha))
}

func drawPulseOverlay(_ context: CGContext, time: Double, strong: Bool) {
    let alpha: CGFloat = strong ? 0.18 : 0.11
    let offset = CGFloat((time * 320).truncatingRemainder(dividingBy: 520)) - 160
    for i in 0..<3 {
        let y = CGFloat(145 + i * 160)
        strokeLine(context, CGPoint(x: offset - 180, y: y), CGPoint(x: offset + 1420, y: y + 160), width: strong ? 9 : 6, color: NSColor.systemBlue.withAlphaComponent(alpha))
    }
    context.setFillColor(NSColor.systemBlue.withAlphaComponent(strong ? 0.06 : 0.035).cgColor)
    context.fill(CGRect(x: 0, y: 0, width: width, height: height))
}

func drawRunLines(_ context: CGContext, time: Double, color: NSColor = .white) {
    let phase = CGFloat((time * 360).truncatingRemainder(dividingBy: 300))
    for i in 0..<4 {
        let y = CGFloat(150 + i * 105)
        strokeLine(context, CGPoint(x: -180 + phase, y: y), CGPoint(x: -50 + phase, y: y + 10), width: 3, color: color.withAlphaComponent(0.12))
        strokeLine(context, CGPoint(x: 640 + phase, y: y + 22), CGPoint(x: 735 + phase, y: y + 30), width: 2, color: color.withAlphaComponent(0.09))
    }
}

func drawSoftFlash(_ context: CGContext, time: Double, color: NSColor = .systemBlue) {
    let a = max(0, 0.18 - CGFloat((time.truncatingRemainder(dividingBy: 0.8)) / 0.8) * 0.14)
    context.setFillColor(color.withAlphaComponent(a).cgColor)
    context.fill(CGRect(x: 0, y: 0, width: width, height: height))
}

func drawFocusPulse(_ context: CGContext, time: Double, center: CGPoint, color: NSColor = .systemBlue) {
    let r = 72 + CGFloat(sin(time * 5.5)) * 9
    context.setStrokeColor(color.withAlphaComponent(0.22).cgColor)
    context.setLineWidth(5)
    context.strokeEllipse(in: CGRect(x: center.x - r / 2, y: center.y - r / 2, width: r, height: r))
}

func drawCard(_ context: CGContext, _ text: String, time: Double) {
    context.setFillColor(NSColor.black.withAlphaComponent(0.52).cgColor)
    context.fill(CGRect(x: 0, y: 0, width: width, height: height))
    drawText(text, rect: CGRect(x: 150, y: 270 + CGFloat(sin(time * 4)) * 3, width: 980, height: 180), size: 52, weight: .heavy, color: .white)
}

func drawEffects(_ context: CGContext, beat: Beat, time: Double) {
    switch beat.motion {
    case "title":
        drawTitle(context, time: time)
    case "cold_open":
        drawPulseOverlay(context, time: time, strong: true)
        drawSoftFlash(context, time: time)
    case "pulse":
        drawPulseOverlay(context, time: time, strong: false)
    case "freeze", "teacher_freeze", "william_moves":
        drawPulseOverlay(context, time: time, strong: true)
    case "opening_tension":
        drawSoftFlash(context, time: time, color: .systemBlue)
    case "william_notice":
        context.setFillColor(NSColor.black.withAlphaComponent(0.08).cgColor)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
    case "friends_notice":
        context.setFillColor(NSColor.black.withAlphaComponent(0.06).cgColor)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
    case "hallway_alert", "intercom":
        drawSoftFlash(context, time: time, color: .white)
    case "cafeteria_chase", "catwalk", "cold_chase", "catwalk_climb", "catwalk_beam", "agents_arrive":
        drawRunLines(context, time: time, color: beat.motion == "cafeteria_chase" ? .systemBlue : .white)
    case "science", "science_pull", "science_push":
        drawPulseOverlay(context, time: time, strong: false)
    case "lab_reveal", "lab_machine", "lab_director", "lab_threat":
        drawPulseOverlay(context, time: time, strong: false)
        let r = 90 + CGFloat(sin(time * 5)) * 18
        context.setStrokeColor(NSColor.systemBlue.withAlphaComponent(0.55).cgColor)
        context.setLineWidth(8)
        context.strokeEllipse(in: CGRect(x: 604 - r / 2, y: 354 - r / 2, width: r, height: r))
    case "final_pull", "choice":
        drawPulseOverlay(context, time: time, strong: true)
        drawText("PULL", rect: CGRect(x: 820, y: 224, width: 170, height: 70), size: 48, weight: .heavy, color: .systemRed)
    case "wake":
        context.setFillColor(NSColor.white.withAlphaComponent(max(0, 0.28 - CGFloat(time - beat.start) * 0.09)).cgColor)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
    case "card", "hero_card":
        drawCard(context, beat.subtitle, time: time)
    default:
        break
    }
}

func makeBuffer() -> CVPixelBuffer {
    var buffer: CVPixelBuffer?
    let status = CVPixelBufferCreate(kCFAllocatorDefault, width, height, kCVPixelFormatType_32ARGB, attrs as CFDictionary, &buffer)
    guard status == kCVReturnSuccess, let buffer else { fatalError("Could not make buffer") }
    return buffer
}

func drawFrame(_ frame: Int, in context: CGContext) {
    let time = Double(frame) / Double(fps)
    let b = beat(at: time)

    if b.motion == "title" {
        drawTitle(context, time: time)
        return
    }

    let img = loadImage(b.image)
    let cam = camera(for: b, time: time)

    context.setFillColor(NSColor.black.cgColor)
    context.fill(CGRect(x: 0, y: 0, width: width, height: height))
    drawImage(img, in: context, scale: cam.scale, x: cam.x, y: cam.y)

    let idx = beatIndex(at: time)
    let local = time - b.start
    if local < 0.28, idx > 0, beats[idx - 1].image != b.image {
        let previous = beats[idx - 1]
        let prevImg = loadImage(previous.image)
        let fade = CGFloat(1.0 - local / 0.28)
        let prevCam = camera(for: previous, time: previous.end - 0.01)
        drawImage(prevImg, in: context, scale: prevCam.scale, x: prevCam.x, y: prevCam.y, alpha: fade)
    }

    drawEffects(context, beat: b, time: time)

    if b.motion != "title" && b.motion != "card" && b.motion != "hero_card" {
        drawSubtitle(context, b.subtitle)
    }
}

func renderBuffer(frame: Int) -> CVPixelBuffer {
    let buffer = makeBuffer()
    CVPixelBufferLockBaseAddress(buffer, [])
    defer { CVPixelBufferUnlockBaseAddress(buffer, []) }
    guard let base = CVPixelBufferGetBaseAddress(buffer) else { fatalError("No base") }
    let bytesPerRow = CVPixelBufferGetBytesPerRow(buffer)
    guard let context = CGContext(data: base, width: width, height: height, bitsPerComponent: 8, bytesPerRow: bytesPerRow, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue) else {
        fatalError("Could not create context")
    }
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
    drawFrame(frame, in: context)
    NSGraphicsContext.restoreGraphicsState()
    return buffer
}

let writer = try AVAssetWriter(outputURL: outputURL, fileType: .mp4)
let settings: [String: Any] = [
    AVVideoCodecKey: AVVideoCodecType.h264,
    AVVideoWidthKey: width,
    AVVideoHeightKey: height,
    AVVideoCompressionPropertiesKey: [AVVideoAverageBitRateKey: 6_500_000]
]
let input = AVAssetWriterInput(mediaType: .video, outputSettings: settings)
let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input, sourcePixelBufferAttributes: attrs)
guard writer.canAdd(input) else { fatalError("Could not add input") }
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
            fatalError("Failed to append frame \(frame): \(writer.error?.localizedDescription ?? "unknown")")
        }
    }
}

input.markAsFinished()
writer.finishWriting {
    if writer.status == .completed {
        print("Wrote \(outputURL.path)")
        print("Duration: \(duration) seconds")
        print("Frames: \(totalFrames)")
    } else {
        print("Failed: \(writer.error?.localizedDescription ?? "unknown")")
        exit(1)
    }
    exit(0)
}
RunLoop.main.run()
