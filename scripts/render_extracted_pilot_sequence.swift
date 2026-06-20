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
    let note: String
}

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let sourceDir = root.appendingPathComponent("pilot_scene/extracted_frames/sources")
let renderDir = root.appendingPathComponent("pilot_scene/extracted_frames/render")
try FileManager.default.createDirectory(at: sourceDir, withIntermediateDirectories: true)
try FileManager.default.createDirectory(at: renderDir, withIntermediateDirectories: true)

let outputURL = renderDir.appendingPathComponent("classroom_freeze_extracted_sequence_silent.mp4")
try? FileManager.default.removeItem(at: outputURL)

let width = 1280
let height = 720
let fps: Int32 = 20
let totalFrames = 1100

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

func saveSourcePreview(_ source: SourceFrame) {
    let bitmap = NSBitmapImageRep(cgImage: source.image)
    guard let data = bitmap.representation(using: .png, properties: [:]) else { return }
    try? data.write(to: sourceDir.appendingPathComponent("\(source.id).png"))
}

var sources: [String: SourceFrame] = [:]
func add(_ frame: SourceFrame) {
    sources[frame.id] = frame
    saveSourcePreview(frame)
}

let keyframes: [(String, String)] = [
    ("P01", "pilot_scene/final_keyframes/P01_normal_classroom_tables_fixed.png"),
    ("P02", "pilot_scene/final_keyframes/P02_william_notices_silence_orientation_fixed.png"),
    ("P03", "pilot_scene/final_keyframes/P03_jordan_maya_react_orientation_fixed.png"),
    ("P04", "pilot_scene/final_keyframes/P04_reyes_pauses_orientation_fixed.png"),
    ("P05", "pilot_scene/final_keyframes/P05_reyes_frozen_william_calls_orientation_fixed.png"),
    ("P06", "pilot_scene/final_keyframes/P06_blue_pulse_enters_orientation_fixed.png"),
    ("P07", "pilot_scene/final_keyframes/P07_jordan_maya_freeze_orientation_fixed.png"),
    ("P08", "pilot_scene/final_keyframes/P08_william_resists_pulse_orientation_fixed.png"),
    ("P09", "pilot_scene/final_keyframes/P09_william_runs_to_door_orientation_fixed.png")
]

for (id, path) in keyframes {
    add(SourceFrame(id: id, image: loadCG(path)))
}

let inbetweenSheets: [(String, String)] = [
    ("IB01", "pilot_scene/inbetweens/IB01_william_looks_up_tables_fixed.png"),
    ("IB02", "pilot_scene/inbetweens/IB02_reyes_freezes_orientation_fixed.png"),
    ("IB03", "pilot_scene/inbetweens/IB03_blue_pulse_crosses_room_orientation_fixed.png"),
    ("IB04", "pilot_scene/inbetweens/IB04_jordan_maya_freeze_action_orientation_fixed.png"),
    ("IB05", "pilot_scene/inbetweens/IB05_william_resists_pulse_orientation_fixed.png"),
    ("IB06", "pilot_scene/inbetweens/IB06_william_runs_to_door_orientation_fixed.png")
]

for (prefix, path) in inbetweenSheets {
    cropPanels(path, prefix: prefix).forEach(add)
}

let segments: [Segment] = [
    Segment(start: 0, end: 99, sourceIDs: ["P01", "IB01_1", "IB01_2"], note: "normal classroom"),
    Segment(start: 100, end: 199, sourceIDs: ["IB01_3", "IB01_4", "IB01_5", "IB01_6", "P02"], note: "William notices silence"),
    Segment(start: 200, end: 319, sourceIDs: ["P03"], note: "Jordan and Maya dialogue hold"),
    Segment(start: 320, end: 419, sourceIDs: ["P04", "IB02_1", "IB02_2", "IB02_3"], note: "Reyes pauses"),
    Segment(start: 420, end: 539, sourceIDs: ["IB02_4", "IB02_5", "IB02_6", "P05"], note: "Reyes freezes"),
    Segment(start: 540, end: 679, sourceIDs: ["P06", "IB03_1", "IB03_2", "IB03_3", "IB03_4", "IB03_5", "IB03_6"], note: "blue pulse enters"),
    Segment(start: 680, end: 819, sourceIDs: ["P07"], note: "Jordan and Maya freeze"),
    Segment(start: 820, end: 959, sourceIDs: ["P08"], note: "William resists pulse"),
    Segment(start: 960, end: 1099, sourceIDs: ["IB06_1", "IB06_2", "IB06_3", "IB06_4", "IB06_5", "IB06_6", "P09"], note: "William runs to door")
]

func segmentForFrame(_ frame: Int) -> Segment {
    segments.first { frame >= $0.start && frame <= $0.end } ?? segments.last!
}

func sourceForFrame(_ frame: Int) -> (SourceFrame, Double, Segment) {
    let segment = segmentForFrame(frame)
    let span = max(1, segment.end - segment.start + 1)
    let local = frame - segment.start
    let count = max(1, segment.sourceIDs.count)
    let index = min(count - 1, local * count / span)
    let id = segment.sourceIDs[index]
    guard let source = sources[id] else {
        fatalError("Missing source \(id)")
    }
    let localT = Double(local) / Double(span)
    return (source, localT, segment)
}

let writer = try AVAssetWriter(outputURL: outputURL, fileType: .mp4)
let settings: [String: Any] = [
    AVVideoCodecKey: AVVideoCodecType.h264,
    AVVideoWidthKey: width,
    AVVideoHeightKey: height,
    AVVideoCompressionPropertiesKey: [
        AVVideoAverageBitRateKey: 5_500_000,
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
    guard status == kCVReturnSuccess, let buffer else { fatalError("Could not create buffer") }
    return buffer
}

func bluePulseAlpha(_ frame: Int) -> CGFloat {
    if frame < 540 { return 0 }
    if frame <= 679 { return CGFloat(frame - 540) / 139.0 * 0.22 }
    if frame <= 819 { return 0.22 + CGFloat(frame - 680) / 139.0 * 0.18 }
    if frame <= 959 { return 0.42 + (0.5 + 0.5 * sin(CGFloat(frame) / 9.0)) * 0.16 }
    return max(0.08, 0.28 - CGFloat(frame - 960) / 139.0 * 0.20)
}

func render(frame: Int) -> CVPixelBuffer {
    let buffer = makeBuffer()
    CVPixelBufferLockBaseAddress(buffer, [])
    defer { CVPixelBufferUnlockBaseAddress(buffer, []) }
    guard let base = CVPixelBufferGetBaseAddress(buffer) else { fatalError("Missing base") }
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

    let (source, localT, segment) = sourceForFrame(frame)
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
    context.draw(
        image,
        in: CGRect(
            x: (CGFloat(width) - drawW) / 2 + drift,
            y: (CGFloat(height) - drawH) / 2,
            width: drawW,
            height: drawH
        )
    )

    let pulse = bluePulseAlpha(frame)
    if pulse > 0 {
        context.setFillColor(NSColor(calibratedRed: 0.07, green: 0.46, blue: 1.0, alpha: pulse).cgColor)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
    }

    if segment.start == frame {
        context.setFillColor(NSColor.black.withAlphaComponent(0.12).cgColor)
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
        print("Saved \(sources.count) source frame previews to \(sourceDir.path)")
    } else {
        print("Failed: \(writer.error?.localizedDescription ?? "unknown")")
        exit(1)
    }
    exit(0)
}
RunLoop.main.run()
