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
let outDir = root.appendingPathComponent("production_renders/scene05_06_cafeteria_gym")
let qaDir = outDir.appendingPathComponent("qa_frames")
let outputURL = outDir.appendingPathComponent("scene05_06_cafeteria_gym_clean_silent.mp4")
let includeProductionLabels = false
let includeSimpleCharacterOverlays = false
try? FileManager.default.removeItem(at: outputURL)
try? FileManager.default.removeItem(at: qaDir)
try FileManager.default.createDirectory(at: qaDir, withIntermediateDirectories: true)

let width = 1280
let height = 720
let fps: Int32 = 20
let totalFrames = 1800

func loadCG(_ path: String) -> CGImage {
    let url = root.appendingPathComponent(path)
    guard let ns = NSImage(contentsOf: url),
          let cg = ns.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
        fatalError("Could not load \(path)")
    }
    return cg
}

func cropPanel(_ path: String, col: Int, row: Int, cols: Int = 4, rows: Int = 2) -> CGImage {
    let sheet = loadCG(path)
    let panelW = sheet.width / cols
    let panelH = sheet.height / rows
    let rect = CGRect(x: col * panelW, y: row * panelH, width: panelW, height: panelH)
    guard let crop = sheet.cropping(to: rect) else {
        fatalError("Could not crop \(path) panel \(col),\(row)")
    }
    return crop
}

let cafeteria = loadCG("production_assets/backgrounds/cafeteria_plate.png")
let cafeteriaAction = loadCG("scenes/scene_03_cafeteria_chase.png")
let gym = loadCG("production_assets/backgrounds/gym_stage_plate.png")
let gymEntry = cropPanel("animation_sheets/shot_07_gym_run.png", col: 0, row: 0)
let gymFrozen = cropPanel("animation_sheets/shot_07_gym_run.png", col: 1, row: 0)
let gymRun = cropPanel("animation_sheets/shot_07_gym_run.png", col: 2, row: 0)
let gymAgents = cropPanel("animation_sheets/shot_07_gym_run.png", col: 3, row: 0)
let gymSlide = cropPanel("animation_sheets/shot_07_gym_run.png", col: 1, row: 1)
let catwalk = loadCG("scenes/scene_04_catwalk_escape.png")

let shots: [Shot] = [
    Shot(id: "S05_SH01", start: 0, end: 119, label: "William enters the empty cafeteria.", plate: cafeteria, zone: "cafeteria"),
    Shot(id: "S05_SH02", start: 120, end: 239, label: "He listens for the search team.", plate: cafeteria, zone: "cafeteria"),
    Shot(id: "S05_SH03", start: 240, end: 359, label: "The blue emergency light follows him in.", plate: cafeteria, zone: "cafeteria"),
    Shot(id: "S05_SH04", start: 360, end: 459, label: "A pulse stiffens his hand.", plate: cafeteria, zone: "cafeteria"),
    Shot(id: "S05_SH05", start: 460, end: 559, label: "He grabs the lunch tray.", plate: cafeteria, zone: "cafeteria"),
    Shot(id: "S05_SH06", start: 560, end: 639, label: "Tray throw and crash.", plate: cafeteria, zone: "cafeteriaAction"),
    Shot(id: "S05_SH07", start: 640, end: 719, label: "The search team turns toward the crash.", plate: cafeteriaAction, zone: "cafeteriaAction"),
    Shot(id: "S05_SH08", start: 720, end: 799, label: "William bolts for the gym doors.", plate: cafeteria, zone: "cafeteria"),
    Shot(id: "S06_SH01", start: 800, end: 899, label: "William enters the frozen gym.", plate: gymEntry, zone: "gym"),
    Shot(id: "S06_SH02", start: 900, end: 979, label: "A player hangs mid-jump.", plate: gymFrozen, zone: "gym"),
    Shot(id: "S06_SH03", start: 980, end: 1099, label: "William sprints across the court.", plate: gymRun, zone: "gymRun"),
    Shot(id: "S06_SH04", start: 1100, end: 1199, label: "Agents enter the bleachers.", plate: gymAgents, zone: "gym"),
    Shot(id: "S06_SH05", start: 1200, end: 1299, label: "William slides under the curtain.", plate: gymSlide, zone: "gymSlide"),
    Shot(id: "S06_SH06", start: 1300, end: 1379, label: "Backstage ladder reveal.", plate: catwalk, zone: "catwalk"),
    Shot(id: "S06_SH07", start: 1380, end: 1479, label: "William climbs fast.", plate: catwalk, zone: "climb"),
    Shot(id: "S06_SH08", start: 1480, end: 1579, label: "Pulse hits. His hand slips.", plate: catwalk, zone: "climb"),
    Shot(id: "S06_SH09", start: 1580, end: 1679, label: "Agent fires a blue beam.", plate: catwalk, zone: "beam"),
    Shot(id: "S06_SH10", start: 1680, end: 1799, label: "William pulls up and runs.", plate: catwalk, zone: "catwalkRun")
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
    let pan = sin(CGFloat(frame) / 70.0) * 10.0
    context.draw(image, in: CGRect(x: (CGFloat(width) - drawW) / 2 + pan, y: (CGFloat(height) - drawH) / 2, width: drawW, height: drawH))
}

func drawKid(at point: CGPoint, scale: CGFloat, crouch: Bool, in context: CGContext) {
    context.saveGState()
    context.translateBy(x: point.x, y: point.y)
    context.scaleBy(x: scale, y: scale)
    context.setFillColor(NSColor(calibratedRed: 0.03, green: 0.12, blue: 0.32, alpha: 0.78).cgColor)
    if crouch {
        context.fillEllipse(in: CGRect(x: -22, y: 20, width: 44, height: 28))
        context.fill(CGRect(x: -28, y: -4, width: 56, height: 26))
    } else {
        context.fillEllipse(in: CGRect(x: -13, y: 50, width: 26, height: 28))
        context.fill(CGRect(x: -16, y: 5, width: 32, height: 50))
        context.setStrokeColor(NSColor(calibratedRed: 0.7, green: 0.84, blue: 1.0, alpha: 0.55).cgColor)
        context.setLineWidth(5)
        context.move(to: CGPoint(x: -10, y: 8))
        context.addLine(to: CGPoint(x: -26, y: -34))
        context.move(to: CGPoint(x: 10, y: 8))
        context.addLine(to: CGPoint(x: 28, y: -34))
        context.strokePath()
    }
    context.restoreGState()
}

func drawAgent(at point: CGPoint, scale: CGFloat, in context: CGContext) {
    context.saveGState()
    context.translateBy(x: point.x, y: point.y)
    context.scaleBy(x: scale, y: scale)
    context.setFillColor(NSColor(calibratedWhite: 0.02, alpha: 0.82).cgColor)
    context.fillEllipse(in: CGRect(x: -14, y: 54, width: 28, height: 28))
    context.fill(CGRect(x: -18, y: 4, width: 36, height: 54))
    context.setStrokeColor(NSColor(calibratedRed: 0.25, green: 0.75, blue: 1.0, alpha: 0.45).cgColor)
    context.setLineWidth(4)
    context.move(to: CGPoint(x: 16, y: 44))
    context.addLine(to: CGPoint(x: 42, y: 22))
    context.strokePath()
    context.restoreGState()
}

func drawMotion(frame: Int, shot: Shot, in context: CGContext) {
    let local = CGFloat(frame - shot.start)
    switch shot.zone {
    case "cafeteria":
        let x = 110 + CGFloat(frame % 760) * 0.7
        let crouch = frame >= 80 && frame < 520
        drawKid(at: CGPoint(x: min(980, x), y: crouch ? 265 : 330), scale: crouch ? 0.85 : 0.95, crouch: crouch, in: context)
    case "cafeteriaAction":
        drawKid(at: CGPoint(x: 285 + local * 1.5, y: 258 + sin(local / 8) * 5), scale: 0.82, crouch: frame < 520, in: context)
        drawAgent(at: CGPoint(x: 880 - local * 0.5, y: 330), scale: 0.82, in: context)
    case "gymRun":
        drawKid(at: CGPoint(x: 120 + local * 8.0, y: 260 + sin(local / 3) * 12), scale: 0.95, crouch: false, in: context)
    case "gymSlide":
        drawKid(at: CGPoint(x: 260 + local * 5.0, y: 180), scale: 1.0, crouch: true, in: context)
    case "gym":
        if frame >= 1100 { drawAgent(at: CGPoint(x: 840, y: 310), scale: 0.92, in: context) }
        drawKid(at: CGPoint(x: 250 + sin(CGFloat(frame) / 20) * 20, y: 275), scale: 0.8, crouch: false, in: context)
    case "climb":
        let climbY = 180 + local * 2.8
        drawKid(at: CGPoint(x: 635 + sin(local / 8) * 10, y: min(520, climbY)), scale: 0.72, crouch: false, in: context)
    case "beam":
        drawKid(at: CGPoint(x: 610, y: 470), scale: 0.74, crouch: false, in: context)
        drawAgent(at: CGPoint(x: 260, y: 250), scale: 0.75, in: context)
        context.setStrokeColor(NSColor(calibratedRed: 0.25, green: 0.8, blue: 1.0, alpha: 0.72).cgColor)
        context.setLineWidth(10)
        context.move(to: CGPoint(x: 300, y: 318))
        context.addLine(to: CGPoint(x: 610, y: 490))
        context.strokePath()
    case "catwalkRun":
        drawKid(at: CGPoint(x: 220 + local * 6.0, y: 472 + sin(local / 3) * 5), scale: 0.78, crouch: false, in: context)
    default:
        break
    }
}

func drawEffects(frame: Int, shot: Shot, in context: CGContext) {
    let pulseAlpha: CGFloat
    if frame >= 360 && frame <= 459 {
        pulseAlpha = 0.24 + 0.10 * sin(CGFloat(frame) / 5.0)
    } else if frame >= 1480 && frame <= 1679 {
        pulseAlpha = 0.26 + 0.12 * sin(CGFloat(frame) / 4.0)
    } else {
        pulseAlpha = 0.08 + 0.03 * sin(CGFloat(frame) / 13.0)
    }
    context.setFillColor(NSColor(calibratedRed: 0.02, green: 0.28, blue: 1.0, alpha: max(0.04, pulseAlpha)).cgColor)
    context.fill(CGRect(x: 0, y: 0, width: width, height: height))

    if frame >= 760 && frame <= 799 {
        let slam = CGFloat(frame - 760) / 39.0
        context.setFillColor(NSColor(calibratedWhite: 0.08, alpha: 0.78).cgColor)
        context.fill(CGRect(x: CGFloat(0), y: CGFloat(0), width: CGFloat(width), height: CGFloat(height) * slam))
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
        drawMotion(frame: frame, shot: shot, in: context)
    }

    if includeProductionLabels {
        context.setFillColor(NSColor.black.withAlphaComponent(0.42).cgColor)
        context.fill(CGRect(x: 0, y: 634, width: width, height: 86))
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
        drawText(shot.id, at: CGPoint(x: 28, y: 684), size: 16, weight: .semibold, color: .white)
        drawText(shot.label, at: CGPoint(x: 28, y: 656), size: 14, weight: .medium, color: NSColor(calibratedWhite: 0.9, alpha: 1), maxWidth: 760)
        drawText(String(format: "Scene 5-6 replacement / %04d-%04d", frame, totalFrames - 1), at: CGPoint(x: 1010, y: 684), size: 12, weight: .medium, color: NSColor(calibratedWhite: 0.9, alpha: 1))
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

for frame in [20, 180, 400, 560, 790, 980, 1240, 1440, 1600, 1760] {
    let rep = NSBitmapImageRep(cgImage: renderStill(frame: frame))
    if let data = rep.representation(using: .png, properties: [:]) {
        try data.write(to: qaDir.appendingPathComponent(String(format: "scene05_06_%04d.png", frame)))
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
