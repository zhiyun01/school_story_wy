import AppKit
import AVFoundation
import Foundation

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let outputURL = root.appendingPathComponent("pilot_scene/render/classroom_freeze_pilot_silent.mp4")
try? FileManager.default.removeItem(at: outputURL)

let width = 1280
let height = 720
let fps: Int32 = 20
let totalFrames = 1100

let sheets = [
    "animation_sheets/shot_01_classroom_quiet.png",
    "animation_sheets/shot_02_classroom_pulse.png"
]

let panelSchedule: [(panel: Int, start: Int, end: Int)] = [
    (0, 0, 99),
    (1, 100, 199),
    (2, 200, 279),
    (3, 280, 359),
    (4, 360, 419),
    (5, 420, 539),
    (6, 540, 619),
    (7, 620, 679),
    (8, 680, 739),
    (9, 740, 819),
    (10, 820, 879),
    (11, 880, 959),
    (12, 960, 1019),
    (13, 1020, 1069),
    (14, 1070, 1099)
]

func loadImage(_ path: String) -> CGImage {
    let url = root.appendingPathComponent(path)
    guard let image = NSImage(contentsOf: url),
          let cg = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
        fatalError("Could not load image \(path)")
    }
    return cg
}

func cropPanels(_ sheet: CGImage) -> [CGImage] {
    let panelWidth = sheet.width / 4
    let panelHeight = sheet.height / 2
    var result: [CGImage] = []
    for row in 0..<2 {
        for col in 0..<4 {
            let rect = CGRect(x: col * panelWidth, y: row * panelHeight, width: panelWidth, height: panelHeight)
            guard let crop = sheet.cropping(to: rect) else {
                fatalError("Could not crop panel")
            }
            result.append(crop)
        }
    }
    return result
}

let panels = sheets.flatMap { cropPanels(loadImage($0)) }

let writer = try AVAssetWriter(outputURL: outputURL, fileType: .mp4)
let settings: [String: Any] = [
    AVVideoCodecKey: AVVideoCodecType.h264,
    AVVideoWidthKey: width,
    AVVideoHeightKey: height,
    AVVideoCompressionPropertiesKey: [
        AVVideoAverageBitRateKey: 5_000_000,
        AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel
    ]
]
let input = AVAssetWriterInput(mediaType: .video, outputSettings: settings)
let attrs: [String: Any] = [
    kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32ARGB,
    kCVPixelBufferWidthKey as String: width,
    kCVPixelBufferHeightKey as String: height,
    kCVPixelBufferCGImageCompatibilityKey as String: true,
    kCVPixelBufferCGBitmapContextCompatibilityKey as String: true
]
let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input, sourcePixelBufferAttributes: attrs)
guard writer.canAdd(input) else { fatalError("Cannot add video input") }
writer.add(input)
writer.startWriting()
writer.startSession(atSourceTime: .zero)

func makeBuffer() -> CVPixelBuffer {
    var buffer: CVPixelBuffer?
    let status = CVPixelBufferCreate(kCFAllocatorDefault, width, height, kCVPixelFormatType_32ARGB, attrs as CFDictionary, &buffer)
    guard status == kCVReturnSuccess, let buffer else {
        fatalError("Could not create pixel buffer")
    }
    return buffer
}

func panelForFrame(_ frame: Int) -> (image: CGImage, localT: CGFloat) {
    let entry = panelSchedule.first { frame >= $0.start && frame <= $0.end } ?? panelSchedule.last!
    let span = max(1, entry.end - entry.start)
    let t = CGFloat(frame - entry.start) / CGFloat(span)
    return (panels[entry.panel], t)
}

func render(frame: Int) -> CVPixelBuffer {
    let buffer = makeBuffer()
    CVPixelBufferLockBaseAddress(buffer, [])
    defer { CVPixelBufferUnlockBaseAddress(buffer, []) }

    guard let base = CVPixelBufferGetBaseAddress(buffer) else { fatalError("No base address") }
    let bytesPerRow = CVPixelBufferGetBytesPerRow(buffer)
    guard let context = CGContext(
        data: base,
        width: width,
        height: height,
        bitsPerComponent: 8,
        bytesPerRow: bytesPerRow,
        space: CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue
    ) else { fatalError("No context") }

    let (panel, localT) = panelForFrame(frame)
    context.setFillColor(NSColor.black.cgColor)
    context.fill(CGRect(x: 0, y: 0, width: width, height: height))

    let imageAspect = CGFloat(panel.width) / CGFloat(panel.height)
    let canvasAspect = CGFloat(width) / CGFloat(height)
    var drawWidth: CGFloat
    var drawHeight: CGFloat
    if imageAspect > canvasAspect {
        drawHeight = CGFloat(height)
        drawWidth = drawHeight * imageAspect
    } else {
        drawWidth = CGFloat(width)
        drawHeight = drawWidth / imageAspect
    }

    let push = 1.02 + localT * 0.035
    drawWidth *= push
    drawHeight *= push
    let drift = sin(CGFloat(frame) / 38.0) * 4
    let rect = CGRect(
        x: (CGFloat(width) - drawWidth) / 2 + drift,
        y: (CGFloat(height) - drawHeight) / 2,
        width: drawWidth,
        height: drawHeight
    )
    context.draw(panel, in: rect)

    if frame >= 540 {
        let pulse = 0.5 + 0.5 * sin(CGFloat(frame) / 12.0)
        let strength = min(0.32, 0.08 + CGFloat(frame - 540) / 560.0 * 0.24)
        context.setFillColor(NSColor(calibratedRed: 0.05, green: 0.42, blue: 1.0, alpha: strength * (0.65 + pulse * 0.35)).cgColor)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
    }

    if frame < 20 {
        context.setFillColor(NSColor.black.withAlphaComponent(CGFloat(20 - frame) / 20.0).cgColor)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
    }

    if totalFrames - frame < 20 {
        context.setFillColor(NSColor.black.withAlphaComponent(CGFloat(20 - (totalFrames - frame)) / 20.0).cgColor)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
    }

    return buffer
}

for frame in 0..<totalFrames {
    while !input.isReadyForMoreMediaData {
        Thread.sleep(forTimeInterval: 0.005)
    }
    autoreleasepool {
        let buffer = render(frame: frame)
        let time = CMTime(value: Int64(frame), timescale: fps)
        if !adaptor.append(buffer, withPresentationTime: time) {
            fatalError("Failed frame \(frame): \(writer.error?.localizedDescription ?? "unknown")")
        }
    }
}

input.markAsFinished()
writer.finishWriting {
    if writer.status == .completed {
        print("Wrote \(outputURL.path)")
    } else {
        print("Failed: \(writer.error?.localizedDescription ?? "unknown error")")
        exit(1)
    }
    exit(0)
}
RunLoop.main.run()
