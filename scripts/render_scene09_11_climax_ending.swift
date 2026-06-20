import AppKit
import AVFoundation
import Foundation

struct Shot {
    let id: String
    let start: Int
    let end: Int
    let label: String
    let plate: CGImage
    let zone: String
}

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let outDir = root.appendingPathComponent("production_renders/scene09_11_climax_ending")
let qaDir = outDir.appendingPathComponent("qa_frames")
let outputURL = outDir.appendingPathComponent("scene09_11_climax_ending_clean_silent.mp4")
let includeProductionLabels = false
let includeSimpleCharacterOverlays = false
try? FileManager.default.removeItem(at: outputURL)
try? FileManager.default.removeItem(at: qaDir)
try FileManager.default.createDirectory(at: qaDir, withIntermediateDirectories: true)

let width = 1280
let height = 720
let fps: Int32 = 20
let totalFrames = 1600

func loadCG(_ path: String) -> CGImage {
    let url = root.appendingPathComponent(path)
    guard let ns = NSImage(contentsOf: url),
          let cg = ns.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
        fatalError("Could not load \(path)")
    }
    return cg
}

let lab = loadCG("production_assets/backgrounds/transformed_lab_plate.png")
let ending = loadCG("production_assets/backgrounds/locker_ending_plate.png")
let wake = loadCG("scenes/scene_06_locker_note.png")

let shots: [Shot] = [
    Shot(id: "S09_SH01", start: 0, end: 79, label: "Agents enter the lab.", plate: lab, zone: "agents"),
    Shot(id: "S09_SH02", start: 80, end: 159, label: "William spots the cables.", plate: lab, zone: "spot"),
    Shot(id: "S09_SH03", start: 160, end: 239, label: "Step away from the core.", plate: lab, zone: "agentOrder"),
    Shot(id: "S09_SH04", start: 240, end: 339, label: "William throws the stool.", plate: lab, zone: "throw"),
    Shot(id: "S09_SH05", start: 340, end: 419, label: "Glass breaks. Agents flinch.", plate: lab, zone: "glass"),
    Shot(id: "S09_SH06", start: 420, end: 519, label: "William dives and grabs cable.", plate: lab, zone: "dive"),
    Shot(id: "S09_SH07", start: 520, end: 599, label: "Cable wraps around the pipe.", plate: lab, zone: "cable"),
    Shot(id: "S09_SH08", start: 600, end: 699, label: "The machine sparks.", plate: lab, zone: "sparks"),
    Shot(id: "S10_SH01", start: 700, end: 779, label: "A huge pulse explodes.", plate: lab, zone: "pulse"),
    Shot(id: "S10_SH02", start: 780, end: 859, label: "William drops to his knees.", plate: lab, zone: "knees"),
    Shot(id: "S10_SH03", start: 860, end: 959, label: "One finger moves.", plate: lab, zone: "finger"),
    Shot(id: "S10_SH04", start: 960, end: 1039, label: "He lunges forward.", plate: lab, zone: "lunge"),
    Shot(id: "S10_SH05", start: 1040, end: 1119, label: "An agent grabs his backpack.", plate: lab, zone: "grab"),
    Shot(id: "S10_SH06", start: 1120, end: 1219, label: "William reaches the handle.", plate: lab, zone: "handle"),
    Shot(id: "S10_SH07", start: 1220, end: 1259, label: "He pulls.", plate: lab, zone: "pull"),
    Shot(id: "S10_SH08", start: 1260, end: 1299, label: "Blue flash fills the screen.", plate: lab, zone: "flash"),
    Shot(id: "S11_SH01", start: 1300, end: 1359, label: "The school wakes all at once.", plate: wake, zone: "wake"),
    Shot(id: "S11_SH02", start: 1360, end: 1439, label: "Papers fall. A basketball bounces.", plate: wake, zone: "wake"),
    Shot(id: "S11_SH03", start: 1440, end: 1499, label: "William sits up in the dark lab.", plate: lab, zone: "aftermath"),
    Shot(id: "S11_SH04", start: 1500, end: 1539, label: "Next morning. Locker opens.", plate: ending, zone: "locker"),
    Shot(id: "S11_SH05", start: 1540, end: 1579, label: "The note falls.", plate: ending, zone: "note"),
    Shot(id: "S11_SH06", start: 1580, end: 1599, label: "You were not the first one awake.", plate: ending, zone: "message")
]

func shotForFrame(_ frame: Int) -> Shot {
    shots.first { frame >= $0.start && frame <= $0.end } ?? shots.last!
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

func drawPlate(_ image: CGImage, frame: Int, shot: Shot, in context: CGContext) {
    let local = frame - shot.start
    let span = max(1, shot.end - shot.start)
    let t = CGFloat(local) / CGFloat(span)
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
    let push = 1.02 + 0.05 * t
    drawW *= push
    drawH *= push
    let shake = ["sparks", "pulse", "flash", "pull"].contains(shot.zone) ? sin(CGFloat(frame) * 1.7) * 8 : sin(CGFloat(frame) / 70) * 7
    context.draw(image, in: CGRect(x: (CGFloat(width) - drawW) / 2 + shake, y: (CGFloat(height) - drawH) / 2, width: drawW, height: drawH))
}

func drawWilliam(at point: CGPoint, scale: CGFloat, crouch: Bool, in context: CGContext) {
    context.saveGState()
    context.translateBy(x: point.x, y: point.y)
    context.scaleBy(x: scale, y: scale)
    context.setFillColor(NSColor(calibratedRed: 0.03, green: 0.13, blue: 0.34, alpha: 0.82).cgColor)
    context.fillEllipse(in: CGRect(x: -14, y: 48, width: 28, height: 28))
    context.fill(CGRect(x: -18, y: crouch ? -2 : 5, width: 36, height: crouch ? 40 : 50))
    context.setStrokeColor(NSColor(calibratedRed: 0.74, green: 0.88, blue: 1.0, alpha: 0.60).cgColor)
    context.setLineWidth(5)
    context.move(to: CGPoint(x: -12, y: 8))
    context.addLine(to: CGPoint(x: -30, y: -36))
    context.move(to: CGPoint(x: 12, y: 8))
    context.addLine(to: CGPoint(x: 30, y: -36))
    context.strokePath()
    context.restoreGState()
}

func drawAgent(at point: CGPoint, scale: CGFloat, in context: CGContext) {
    context.saveGState()
    context.translateBy(x: point.x, y: point.y)
    context.scaleBy(x: scale, y: scale)
    context.setFillColor(NSColor(calibratedWhite: 0.02, alpha: 0.78).cgColor)
    context.fillEllipse(in: CGRect(x: -14, y: 52, width: 28, height: 28))
    context.fill(CGRect(x: -18, y: 4, width: 36, height: 52))
    context.restoreGState()
}

func drawAction(frame: Int, shot: Shot, in context: CGContext) {
    let local = CGFloat(frame - shot.start)
    switch shot.zone {
    case "agents", "agentOrder":
        drawAgent(at: CGPoint(x: 260 + local * 3, y: 260), scale: 0.85, in: context)
        drawWilliam(at: CGPoint(x: 820, y: 260), scale: 0.82, crouch: false, in: context)
    case "spot":
        drawWilliam(at: CGPoint(x: 430, y: 245), scale: 0.84, crouch: true, in: context)
    case "throw":
        drawWilliam(at: CGPoint(x: 340 + local * 3, y: 250), scale: 0.85, crouch: false, in: context)
        context.setFillColor(NSColor(calibratedWhite: 0.88, alpha: 0.88).cgColor)
        context.fillEllipse(in: CGRect(x: 430 + local * 5, y: 390 + local * 0.8, width: 34, height: 18))
    case "dive", "cable":
        drawWilliam(at: CGPoint(x: 390 + local * 2.7, y: 200), scale: 0.86, crouch: true, in: context)
        context.setStrokeColor(NSColor(calibratedRed: 0.1, green: 0.65, blue: 1.0, alpha: 0.65).cgColor)
        context.setLineWidth(6)
        context.move(to: CGPoint(x: 500, y: 300))
        context.addLine(to: CGPoint(x: 850, y: 180))
        context.strokePath()
    case "knees", "finger":
        drawWilliam(at: CGPoint(x: 620, y: 210), scale: 0.9, crouch: true, in: context)
    case "lunge", "grab", "handle", "pull":
        drawWilliam(at: CGPoint(x: 400 + local * 4.5, y: 230 + sin(local / 4) * 8), scale: 0.88, crouch: false, in: context)
        if shot.zone == "grab" { drawAgent(at: CGPoint(x: 360, y: 240), scale: 0.9, in: context) }
    case "aftermath":
        drawWilliam(at: CGPoint(x: 600, y: 215), scale: 0.86, crouch: true, in: context)
    default:
        break
    }
}

func drawEffects(frame: Int, shot: Shot, in context: CGContext) {
    let base: CGFloat
    switch shot.zone {
    case "sparks", "pulse", "flash", "pull":
        base = 0.32
    case "wake":
        base = 0.08
    case "locker", "note", "message":
        base = 0.02
    default:
        base = 0.16
    }
    let alpha = max(0.0, base + 0.12 * sin(CGFloat(frame) / 5.0))
    context.setFillColor(NSColor(calibratedRed: 0.02, green: 0.30, blue: 1.0, alpha: alpha).cgColor)
    context.fill(CGRect(x: 0, y: 0, width: width, height: height))

    if ["glass", "sparks"].contains(shot.zone) {
        for i in 0..<10 {
            let x = CGFloat((frame * (i + 3) * 37) % width)
            let y = CGFloat((frame * (i + 5) * 29) % height)
            context.setFillColor(NSColor(calibratedRed: 0.7, green: 0.9, blue: 1.0, alpha: 0.5).cgColor)
            context.fillEllipse(in: CGRect(x: x, y: y, width: 5, height: 5))
        }
    }

    if shot.zone == "flash" {
        let local = CGFloat(frame - shot.start) / CGFloat(max(1, shot.end - shot.start))
        context.setFillColor(NSColor(calibratedRed: 0.65, green: 0.9, blue: 1.0, alpha: local).cgColor)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
    }

    if shot.zone == "note" || shot.zone == "message" {
        context.setFillColor(NSColor(calibratedWhite: 0.98, alpha: 0.92).cgColor)
        let y = shot.zone == "note" ? 360 - CGFloat(frame - shot.start) * 2.3 : 315
        let noteRect = CGRect(x: 490, y: y, width: 300, height: 120)
        context.fill(noteRect)
        context.setStrokeColor(NSColor(calibratedWhite: 0.75, alpha: 0.65).cgColor)
        context.setLineWidth(2)
        for offset in [28, 54, 80] {
            context.move(to: CGPoint(x: noteRect.minX + 28, y: noteRect.minY + CGFloat(offset)))
            context.addLine(to: CGPoint(x: noteRect.maxX - 28, y: noteRect.minY + CGFloat(offset)))
        }
        context.strokePath()
        if shot.zone == "message" {
            NSGraphicsContext.saveGraphicsState()
            NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
            let attrs: [NSAttributedString.Key: Any] = [
                .font: NSFont.systemFont(ofSize: 27, weight: .semibold),
                .foregroundColor: NSColor(calibratedWhite: 0.08, alpha: 1)
            ]
            "You were not the first one awake.".draw(in: CGRect(x: 520, y: 360, width: 250, height: 80), withAttributes: attrs)
            NSGraphicsContext.restoreGraphicsState()
        }
    }
}

func drawText(_ text: String, at point: CGPoint, size: CGFloat, weight: NSFont.Weight, color: NSColor, maxWidth: CGFloat? = nil) {
    let attrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: size, weight: weight),
        .foregroundColor: color
    ]
    if let maxWidth {
        text.draw(in: CGRect(x: point.x, y: point.y, width: maxWidth, height: size * 1.7), withAttributes: attrs)
    } else {
        text.draw(at: point, withAttributes: attrs)
    }
}

func drawFrame(_ frame: Int, in context: CGContext) {
    let shot = shotForFrame(frame)
    context.setFillColor(NSColor.black.cgColor)
    context.fill(CGRect(x: 0, y: 0, width: width, height: height))
    drawPlate(shot.plate, frame: frame, shot: shot, in: context)
    drawEffects(frame: frame, shot: shot, in: context)
    if includeSimpleCharacterOverlays {
        drawAction(frame: frame, shot: shot, in: context)
    }

    if includeProductionLabels {
        context.setFillColor(NSColor.black.withAlphaComponent(0.42).cgColor)
        context.fill(CGRect(x: 0, y: 634, width: width, height: 86))
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
        drawText(shot.id, at: CGPoint(x: 28, y: 684), size: 16, weight: .semibold, color: .white)
        drawText(shot.label, at: CGPoint(x: 28, y: 656), size: 14, weight: .medium, color: NSColor(calibratedWhite: 0.9, alpha: 1), maxWidth: 780)
        drawText(String(format: "Scene 9-11 replacement / %04d-%04d", frame, totalFrames - 1), at: CGPoint(x: 1004, y: 684), size: 12, weight: .medium, color: NSColor(calibratedWhite: 0.9, alpha: 1))
        NSGraphicsContext.restoreGraphicsState()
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
    guard let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { fatalError("No still context") }
    drawFrame(frame, in: context)
    guard let image = context.makeImage() else { fatalError("No still image") }
    return image
}

let writer = try AVAssetWriter(outputURL: outputURL, fileType: .mp4)
let settings: [String: Any] = [
    AVVideoCodecKey: AVVideoCodecType.h264,
    AVVideoWidthKey: width,
    AVVideoHeightKey: height,
    AVVideoCompressionPropertiesKey: [AVVideoAverageBitRateKey: 5_500_000]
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

for frame in [20, 260, 460, 640, 740, 900, 1040, 1200, 1280, 1340, 1460, 1545, 1590] {
    let rep = NSBitmapImageRep(cgImage: renderStill(frame: frame))
    if let data = rep.representation(using: .png, properties: [:]) {
        try data.write(to: qaDir.appendingPathComponent(String(format: "scene09_11_%04d.png", frame)))
    }
}

input.markAsFinished()
writer.finishWriting {
    if writer.status == .completed {
        print("Wrote \(outputURL.path)")
        print("Frames: \(totalFrames)")
        print("Duration: \(String(format: "%.1f", Double(totalFrames) / Double(fps))) seconds")
    } else {
        print("Failed: \(writer.error?.localizedDescription ?? "unknown")")
        exit(1)
    }
    exit(0)
}
RunLoop.main.run()
