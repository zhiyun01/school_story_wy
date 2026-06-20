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
let outDir = root.appendingPathComponent("production_renders/scene07_08_science_lab")
let qaDir = outDir.appendingPathComponent("qa_frames")
let outputURL = outDir.appendingPathComponent("scene07_08_science_lab_clean_silent.mp4")
let includeProductionLabels = false
let includeSimpleCharacterOverlays = false
try? FileManager.default.removeItem(at: outputURL)
try? FileManager.default.removeItem(at: qaDir)
try FileManager.default.createDirectory(at: qaDir, withIntermediateDirectories: true)

let width = 1280
let height = 720
let fps: Int32 = 20
let totalFrames = 1300

func loadCG(_ path: String) -> CGImage {
    let url = root.appendingPathComponent(path)
    guard let ns = NSImage(contentsOf: url),
          let cg = ns.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
        fatalError("Could not load \(path)")
    }
    return cg
}

let scienceWing = loadCG("production_assets/backgrounds/science_wing_plate.png")
let lab = loadCG("production_assets/backgrounds/transformed_lab_plate.png")
let director = loadCG("scenes/scene_05_lab_reveal.png")

let shots: [Shot] = [
    Shot(id: "S07_SH01", start: 0, end: 79, label: "William runs down the science wing.", plate: scienceWing, zone: "run"),
    Shot(id: "S07_SH02", start: 80, end: 159, label: "The wing glows below.", plate: scienceWing, zone: "glow"),
    Shot(id: "S07_SH03", start: 160, end: 239, label: "The pulse stiffens his legs.", plate: scienceWing, zone: "stiffen"),
    Shot(id: "S07_SH04", start: 240, end: 299, label: "He braces against the wall.", plate: scienceWing, zone: "brace"),
    Shot(id: "S07_SH05", start: 300, end: 399, label: "He pushes through the science doors.", plate: scienceWing, zone: "door"),
    Shot(id: "S08_SH01", start: 400, end: 499, label: "The lab doors open to the machine.", plate: lab, zone: "labReveal"),
    Shot(id: "S08_SH02", start: 500, end: 579, label: "William steps in carefully.", plate: lab, zone: "labStep"),
    Shot(id: "S08_SH03", start: 580, end: 679, label: "Cables and machine reveal.", plate: lab, zone: "machine"),
    Shot(id: "S08_SH04", start: 680, end: 759, label: "The monitor flickers on.", plate: director, zone: "monitor"),
    Shot(id: "S08_SH05", start: 760, end: 859, label: "The Director appears.", plate: director, zone: "director"),
    Shot(id: "S08_SH06", start: 860, end: 959, label: "Hello, William.", plate: director, zone: "director"),
    Shot(id: "S08_SH07", start: 960, end: 1059, label: "William asks why everyone is frozen.", plate: lab, zone: "question"),
    Shot(id: "S08_SH08", start: 1060, end: 1199, label: "The Director explains the test.", plate: director, zone: "directorExplain"),
    Shot(id: "S08_SH09", start: 1200, end: 1299, label: "The lab doors slam shut.", plate: lab, zone: "slam")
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
    let push = 1.02 + 0.045 * t
    drawW *= push
    drawH *= push
    let pan = sin(CGFloat(frame) / 65.0) * 9.0
    context.draw(image, in: CGRect(x: (CGFloat(width) - drawW) / 2 + pan, y: (CGFloat(height) - drawH) / 2, width: drawW, height: drawH))
}

func drawWilliam(at point: CGPoint, scale: CGFloat, crouch: Bool, in context: CGContext) {
    context.saveGState()
    context.translateBy(x: point.x, y: point.y)
    context.scaleBy(x: scale, y: scale)
    context.setFillColor(NSColor(calibratedRed: 0.03, green: 0.13, blue: 0.34, alpha: 0.78).cgColor)
    context.fillEllipse(in: CGRect(x: -14, y: 50, width: 28, height: 28))
    if crouch {
        context.fill(CGRect(x: -22, y: 8, width: 44, height: 38))
    } else {
        context.fill(CGRect(x: -16, y: 6, width: 32, height: 50))
    }
    context.setStrokeColor(NSColor(calibratedRed: 0.74, green: 0.88, blue: 1.0, alpha: 0.58).cgColor)
    context.setLineWidth(5)
    context.move(to: CGPoint(x: -10, y: 10))
    context.addLine(to: CGPoint(x: -28, y: -34))
    context.move(to: CGPoint(x: 10, y: 10))
    context.addLine(to: CGPoint(x: 28, y: -34))
    context.strokePath()
    context.restoreGState()
}

func drawMotion(frame: Int, shot: Shot, in context: CGContext) {
    let local = CGFloat(frame - shot.start)
    switch shot.zone {
    case "run":
        drawWilliam(at: CGPoint(x: 160 + local * 8.0, y: 300 + sin(local / 3) * 10), scale: 0.9, crouch: false, in: context)
    case "stiffen":
        drawWilliam(at: CGPoint(x: 650, y: 300), scale: 0.92, crouch: false, in: context)
        context.setStrokeColor(NSColor(calibratedRed: 0.4, green: 0.82, blue: 1.0, alpha: 0.45).cgColor)
        context.setLineWidth(3)
        for offset in stride(from: -42, through: 42, by: 21) {
            context.move(to: CGPoint(x: 650 + offset, y: 210))
            context.addLine(to: CGPoint(x: 650 + offset + 16, y: 390))
        }
        context.strokePath()
    case "brace", "door":
        drawWilliam(at: CGPoint(x: 820, y: 310), scale: 0.88, crouch: true, in: context)
    case "labStep", "question":
        drawWilliam(at: CGPoint(x: 320 + local * 1.8, y: 270), scale: 0.82, crouch: false, in: context)
    default:
        break
    }
}

func drawCoreEffects(frame: Int, shot: Shot, in context: CGContext) {
    let base: CGFloat
    switch shot.zone {
    case "glow", "door":
        base = 0.22
    case "labReveal", "machine", "monitor", "director", "directorExplain", "slam":
        base = 0.18
    default:
        base = 0.10
    }
    let pulse = base + 0.08 * sin(CGFloat(frame) / 7.0)
    context.setFillColor(NSColor(calibratedRed: 0.02, green: 0.30, blue: 1.0, alpha: max(0.04, pulse)).cgColor)
    context.fill(CGRect(x: 0, y: 0, width: width, height: height))

    if shot.zone.contains("director") || shot.zone == "monitor" {
        let flicker = 0.25 + 0.20 * sin(CGFloat(frame) / 3.0)
        context.setFillColor(NSColor(calibratedRed: 0.28, green: 0.78, blue: 1.0, alpha: flicker).cgColor)
        context.fill(CGRect(x: 760, y: 155, width: 420, height: 300))
    }

    if shot.zone == "slam" {
        let local = CGFloat(frame - shot.start) / CGFloat(max(1, shot.end - shot.start))
        context.setFillColor(NSColor.black.withAlphaComponent(0.50 * local).cgColor)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        context.setFillColor(NSColor(calibratedRed: 0.1, green: 0.55, blue: 1.0, alpha: 0.55).cgColor)
        context.fill(CGRect(x: 0, y: 0, width: CGFloat(width) * local, height: 10))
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
    drawCoreEffects(frame: frame, shot: shot, in: context)
    if includeSimpleCharacterOverlays {
        drawMotion(frame: frame, shot: shot, in: context)
    }

    if includeProductionLabels {
        context.setFillColor(NSColor.black.withAlphaComponent(0.42).cgColor)
        context.fill(CGRect(x: 0, y: 634, width: width, height: 86))
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
        drawText(shot.id, at: CGPoint(x: 28, y: 684), size: 16, weight: .semibold, color: .white)
        drawText(shot.label, at: CGPoint(x: 28, y: 656), size: 14, weight: .medium, color: NSColor(calibratedWhite: 0.9, alpha: 1), maxWidth: 780)
        drawText(String(format: "Scene 7-8 replacement / %04d-%04d", frame, totalFrames - 1), at: CGPoint(x: 1010, y: 684), size: 12, weight: .medium, color: NSColor(calibratedWhite: 0.9, alpha: 1))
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

for frame in [20, 120, 220, 340, 430, 600, 720, 840, 1010, 1140, 1260] {
    let rep = NSBitmapImageRep(cgImage: renderStill(frame: frame))
    if let data = rep.representation(using: .png, properties: [:]) {
        try data.write(to: qaDir.appendingPathComponent(String(format: "scene07_08_%04d.png", frame)))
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
