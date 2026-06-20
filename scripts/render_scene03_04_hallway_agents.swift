import AppKit
import AVFoundation
import Foundation

struct Shot {
    let id: String
    let start: Int
    let end: Int
    let label: String
    let plate: CGImage
}

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let outDir = root.appendingPathComponent("production_renders/scene03_04_hallway_agents")
let qaDir = outDir.appendingPathComponent("qa_frames")
let outputURL = outDir.appendingPathComponent("scene03_04_hallway_agents_clean_silent.mp4")
let includeProductionLabels = false
let includeSimpleCharacterOverlays = false
try? FileManager.default.removeItem(at: outputURL)
try? FileManager.default.removeItem(at: qaDir)
try FileManager.default.createDirectory(at: qaDir, withIntermediateDirectories: true)

let width = 1280
let height = 720
let fps: Int32 = 20
let totalFrames = 1000

func loadCG(_ path: String) -> CGImage {
    let url = root.appendingPathComponent(path)
    guard let ns = NSImage(contentsOf: url),
          let cg = ns.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
        fatalError("Could not load \(path)")
    }
    return cg
}

let hallway = loadCG("production_assets/backgrounds/school_hallway_plate.png")
let agents = loadCG("scenes/scene_02_hallway_agents.png")

let shots: [Shot] = [
    Shot(id: "S03_SH01", start: 0, end: 119, label: "William steps into an empty hallway.", plate: hallway),
    Shot(id: "S03_SH02", start: 120, end: 259, label: "The school is silent.", plate: hallway),
    Shot(id: "S03_SH03", start: 260, end: 399, label: "The blue pulse reaches the hall.", plate: hallway),
    Shot(id: "S03_SH04", start: 400, end: 559, label: "The lights flicker into emergency blue.", plate: hallway),
    Shot(id: "S03_SH05", start: 560, end: 699, label: "William hears the intercom.", plate: hallway),
    Shot(id: "S04_SH01", start: 700, end: 759, label: "The front doors open in the distance.", plate: hallway),
    Shot(id: "S04_SH02", start: 760, end: 859, label: "The agent voices get closer.", plate: hallway),
    Shot(id: "S04_SH03", start: 860, end: 939, label: "William sees shadows at the far doors.", plate: hallway),
    Shot(id: "S04_SH04", start: 940, end: 999, label: "William runs from the search.", plate: hallway)
]

func shotForFrame(_ frame: Int) -> Shot {
    shots.first { frame >= $0.start && frame <= $0.end } ?? shots.last!
}

func drawText(_ text: String, at point: CGPoint, size: CGFloat, weight: NSFont.Weight, color: NSColor, maxWidth: CGFloat? = nil) {
    let attrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: size, weight: weight),
        .foregroundColor: color
    ]
    NSGraphicsContext.current?.cgContext.saveGState()
    if let maxWidth {
        text.draw(in: CGRect(x: point.x, y: point.y, width: maxWidth, height: size * 1.7), withAttributes: attrs)
    } else {
        text.draw(at: point, withAttributes: attrs)
    }
    NSGraphicsContext.current?.cgContext.restoreGState()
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
    let push = 1.02 + 0.04 * t
    drawW *= push
    drawH *= push
    let direction = CGFloat((shot.id.hashValue % 3) - 1)
    let pan = direction * 16.0 * (t - 0.5)
    context.draw(image, in: CGRect(x: (CGFloat(width) - drawW) / 2 + pan, y: (CGFloat(height) - drawH) / 2, width: drawW, height: drawH))
}

func drawWilliamSilhouette(frame: Int, in context: CGContext) {
    let x: CGFloat
    let y: CGFloat
    let scale: CGFloat
    if frame < 240 {
        x = 820 - CGFloat(frame) * 0.75
        y = 370
        scale = 1.0
    } else if frame < 440 {
        x = 470
        y = 380
        scale = 0.95
    } else if frame < 660 {
        x = 430
        y = 405
        scale = 0.82
    } else if frame < 900 {
        x = 380
        y = 400
        scale = 0.78
    } else {
        x = 360 + CGFloat(frame - 900) * 5.5
        y = 390 + sin(CGFloat(frame) / 3.0) * 8
        scale = 0.86
    }

    context.saveGState()
    context.translateBy(x: x, y: y)
    context.scaleBy(x: scale, y: scale)
    context.setFillColor(NSColor(calibratedRed: 0.04, green: 0.10, blue: 0.18, alpha: 0.70).cgColor)
    context.fillEllipse(in: CGRect(x: -13, y: 48, width: 26, height: 28))
    context.setFillColor(NSColor(calibratedRed: 0.03, green: 0.12, blue: 0.30, alpha: 0.76).cgColor)
    context.fill(CGRect(x: -16, y: 2, width: 32, height: 50))
    context.setStrokeColor(NSColor(calibratedRed: 0.70, green: 0.84, blue: 1.0, alpha: 0.50).cgColor)
    context.setLineWidth(5)
    context.move(to: CGPoint(x: -13, y: 42))
    context.addLine(to: CGPoint(x: -38, y: 16))
    context.move(to: CGPoint(x: 13, y: 42))
    context.addLine(to: CGPoint(x: 36, y: 16))
    context.move(to: CGPoint(x: -10, y: 4))
    context.addLine(to: CGPoint(x: -24, y: -38))
    context.move(to: CGPoint(x: 10, y: 4))
    context.addLine(to: CGPoint(x: 26, y: -38))
    context.strokePath()
    context.restoreGState()
}

func drawPulse(frame: Int, in context: CGContext) {
    let ramp = min(1.0, max(0.0, CGFloat(frame - 180) / 520.0))
    let glow = 0.02 + ramp * 0.20 + 0.035 * sin(CGFloat(frame) / 13.0)
    context.setFillColor(NSColor(calibratedRed: 0.02, green: 0.30, blue: 1.0, alpha: max(0.03, glow)).cgColor)
    context.fill(CGRect(x: 0, y: 0, width: width, height: height))

    if frame >= 260 && frame <= 520 {
        let x = CGFloat(frame - 260) / 260.0 * CGFloat(width)
        context.setFillColor(NSColor(calibratedRed: 0.55, green: 0.85, blue: 1.0, alpha: 0.18).cgColor)
        context.fill(CGRect(x: x - CGFloat(16), y: CGFloat(0), width: CGFloat(32), height: CGFloat(height)))
    }

    if frame >= 400 {
        let darkness = min(0.22, CGFloat(frame - 400) / 420.0 * 0.22)
        context.setFillColor(NSColor.black.withAlphaComponent(darkness).cgColor)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
    }
}

func drawAgentScan(frame: Int, in context: CGContext) {
    guard frame >= 720 && frame <= 830 else { return }
    let x = 180 + CGFloat(frame - 720) / 110.0 * 900
    context.setStrokeColor(NSColor(calibratedRed: 0.25, green: 0.78, blue: 1.0, alpha: 0.55).cgColor)
    context.setLineWidth(4)
    context.move(to: CGPoint(x: x, y: 70))
    context.addLine(to: CGPoint(x: x + 80, y: 650))
    context.strokePath()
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

func drawFrame(_ frame: Int, in context: CGContext) {
    let shot = shotForFrame(frame)
    context.setFillColor(NSColor.black.cgColor)
    context.fill(CGRect(x: 0, y: 0, width: width, height: height))
    drawPlate(shot.plate, frame: frame, shot: shot, in: context)
    drawPulse(frame: frame, in: context)
    if includeSimpleCharacterOverlays && (shot.plate === hallway || frame >= 820) {
        drawWilliamSilhouette(frame: frame, in: context)
    }
    drawAgentScan(frame: frame, in: context)

    if includeProductionLabels {
        context.setFillColor(NSColor.black.withAlphaComponent(0.40).cgColor)
        context.fill(CGRect(x: 0, y: 634, width: width, height: 86))
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
        drawText(shot.id, at: CGPoint(x: 28, y: 684), size: 16, weight: .semibold, color: .white)
        drawText(shot.label, at: CGPoint(x: 28, y: 656), size: 14, weight: .medium, color: NSColor(calibratedWhite: 0.9, alpha: 1), maxWidth: 760)
        drawText(String(format: "Scene 3-4 replacement / %04d-%04d", frame, totalFrames - 1), at: CGPoint(x: 1010, y: 684), size: 12, weight: .medium, color: NSColor(calibratedWhite: 0.9, alpha: 1))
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
    guard let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
        fatalError("No still context")
    }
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

for frame in [20, 160, 320, 460, 620, 760, 900, 990] {
    let rep = NSBitmapImageRep(cgImage: renderStill(frame: frame))
    if let data = rep.representation(using: .png, properties: [:]) {
        try data.write(to: qaDir.appendingPathComponent(String(format: "scene03_04_%04d.png", frame)))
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
