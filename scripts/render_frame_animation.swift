import AppKit
import AVFoundation
import Foundation

struct Shot {
    let sheetPath: String
    let title: String
}

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let outputURL = root.appendingPathComponent("subject_awake_frame_animation.mp4")
let framesDir = root.appendingPathComponent("animation_frames")
try? FileManager.default.removeItem(at: outputURL)
try? FileManager.default.removeItem(at: framesDir)
try FileManager.default.createDirectory(at: framesDir, withIntermediateDirectories: true)

let shots: [Shot] = [
    Shot(sheetPath: "animation_sheets/shot_01_classroom_quiet.png", title: "The room goes quiet."),
    Shot(sheetPath: "animation_sheets/shot_02_classroom_pulse.png", title: "The blue pulse freezes the class."),
    Shot(sheetPath: "animation_sheets/shot_03_frozen_hallway.png", title: "William is the only one awake."),
    Shot(sheetPath: "animation_sheets/shot_04_agents_arrive.png", title: "The agents arrive."),
    Shot(sheetPath: "animation_sheets/shot_05_cafeteria_hide.png", title: "William hides in the cafeteria."),
    Shot(sheetPath: "animation_sheets/shot_06_tray_distraction.png", title: "He creates a distraction."),
    Shot(sheetPath: "animation_sheets/shot_07_gym_run.png", title: "The chase crosses the gym."),
    Shot(sheetPath: "animation_sheets/shot_08_catwalk_escape.png", title: "William escapes above the stage."),
    Shot(sheetPath: "animation_sheets/shot_09_science_wing.png", title: "The science wing glows blue."),
    Shot(sheetPath: "animation_sheets/shot_10_lab_reveal.png", title: "The machine was a test."),
    Shot(sheetPath: "animation_sheets/shot_11_lab_fight.png", title: "William fights back."),
    Shot(sheetPath: "animation_sheets/shot_12_final_pull.png", title: "He reaches the emergency handle."),
    Shot(sheetPath: "animation_sheets/shot_13_school_wakes.png", title: "The school wakes up."),
    Shot(sheetPath: "animation_sheets/shot_14_locker_note.png", title: "You were not the first one awake.")
]

let width = 1280
let height = 720
let fps: Int32 = 20
let framesPerPanel = 10
let transitionFrames = 2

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
input.expectsMediaDataInRealTime = false

let attrs: [String: Any] = [
    kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32ARGB,
    kCVPixelBufferWidthKey as String: width,
    kCVPixelBufferHeightKey as String: height,
    kCVPixelBufferCGImageCompatibilityKey as String: true,
    kCVPixelBufferCGBitmapContextCompatibilityKey as String: true
]
let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input, sourcePixelBufferAttributes: attrs)
guard writer.canAdd(input) else { fatalError("Cannot add writer input") }
writer.add(input)
writer.startWriting()
writer.startSession(atSourceTime: .zero)

func loadCGImage(_ relativePath: String) -> CGImage {
    let url = root.appendingPathComponent(relativePath)
    guard let image = NSImage(contentsOf: url),
          let cg = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
        fatalError("Could not load \(relativePath)")
    }
    return cg
}

func cropPanels(from sheet: CGImage) -> [CGImage] {
    let panelWidth = sheet.width / 4
    let panelHeight = sheet.height / 2
    var panels: [CGImage] = []
    for row in 0..<2 {
        for col in 0..<4 {
            let rect = CGRect(x: col * panelWidth, y: row * panelHeight, width: panelWidth, height: panelHeight)
            guard let crop = sheet.cropping(to: rect) else {
                fatalError("Could not crop panel \(row), \(col)")
            }
            panels.append(crop)
        }
    }
    return panels
}

func makePixelBuffer() -> CVPixelBuffer {
    var buffer: CVPixelBuffer?
    let status = CVPixelBufferCreate(kCFAllocatorDefault, width, height, kCVPixelFormatType_32ARGB, attrs as CFDictionary, &buffer)
    guard status == kCVReturnSuccess, let pixelBuffer = buffer else {
        fatalError("Could not create pixel buffer")
    }
    return pixelBuffer
}

func drawText(_ text: String, in rect: CGRect, font: NSFont, color: NSColor, alignment: NSTextAlignment = .left) {
    let paragraph = NSMutableParagraphStyle()
    paragraph.alignment = alignment
    paragraph.lineBreakMode = .byWordWrapping
    let attrs: [NSAttributedString.Key: Any] = [
        .font: font,
        .foregroundColor: color,
        .paragraphStyle: paragraph
    ]
    NSString(string: text).draw(in: rect, withAttributes: attrs)
}

func render(panel: CGImage, title: String, frameInPanel: Int, panelIndex: Int, shotIndex: Int) -> CVPixelBuffer {
    let pixelBuffer = makePixelBuffer()
    CVPixelBufferLockBaseAddress(pixelBuffer, [])
    defer { CVPixelBufferUnlockBaseAddress(pixelBuffer, []) }

    guard let base = CVPixelBufferGetBaseAddress(pixelBuffer) else { fatalError("Missing pixel buffer address") }
    let bytesPerRow = CVPixelBufferGetBytesPerRow(pixelBuffer)
    guard let context = CGContext(
        data: base,
        width: width,
        height: height,
        bitsPerComponent: 8,
        bytesPerRow: bytesPerRow,
        space: CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue
    ) else {
        fatalError("Could not create context")
    }

    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)

    let canvas = CGRect(x: 0, y: 0, width: width, height: height)
    context.setFillColor(NSColor.black.cgColor)
    context.fill(canvas)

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

    let smallShake = CGFloat((frameInPanel % 3) - 1) * 1.4
    let drawRect = CGRect(
        x: (CGFloat(width) - drawWidth) / 2 + smallShake,
        y: (CGFloat(height) - drawHeight) / 2,
        width: drawWidth,
        height: drawHeight
    )
    context.draw(panel, in: drawRect)

    let gradient = CGGradient(
        colorsSpace: CGColorSpaceCreateDeviceRGB(),
        colors: [
            NSColor.black.withAlphaComponent(0.52).cgColor,
            NSColor.black.withAlphaComponent(0.10).cgColor,
            NSColor.black.withAlphaComponent(0.0).cgColor
        ] as CFArray,
        locations: [0.0, 0.42, 1.0]
    )!
    context.drawLinearGradient(
        gradient,
        start: CGPoint(x: 0, y: 0),
        end: CGPoint(x: CGFloat(width) * 0.72, y: 0),
        options: []
    )

    let pulse = 0.5 + 0.5 * sin(Double((shotIndex * 8 + panelIndex) * framesPerPanel + frameInPanel) * 0.9)
    context.setFillColor(NSColor(calibratedRed: 0.05, green: 0.46, blue: 1.0, alpha: 0.04 + 0.08 * pulse).cgColor)
    context.fill(canvas)

    if panelIndex == 0 || panelIndex == 4 {
        let box = CGRect(x: 42, y: 40, width: 610, height: 76)
        NSColor.black.withAlphaComponent(0.62).setFill()
        NSBezierPath(roundedRect: box, xRadius: 8, yRadius: 8).fill()
        NSColor(calibratedRed: 0.28, green: 0.72, blue: 1.0, alpha: 1).setFill()
        NSBezierPath(rect: CGRect(x: 42, y: 40, width: 5, height: 76)).fill()
        drawText(title, in: CGRect(x: 62, y: 65, width: 560, height: 32), font: NSFont.boldSystemFont(ofSize: 26), color: .white)
    }

    if shotIndex == shots.count - 1 && panelIndex >= 6 {
        let text = "You were not the first one awake."
        let box = CGRect(x: CGFloat(width) / 2 - 390, y: CGFloat(height) - 116, width: 780, height: 66)
        NSColor.black.withAlphaComponent(0.66).setFill()
        NSBezierPath(roundedRect: box, xRadius: 8, yRadius: 8).fill()
        drawText(text, in: CGRect(x: box.minX + 24, y: box.minY + 20, width: box.width - 48, height: 32), font: NSFont.boldSystemFont(ofSize: 30), color: .white, alignment: .center)
    }

    if frameInPanel < transitionFrames {
        let alpha = 1 - CGFloat(frameInPanel) / CGFloat(transitionFrames)
        context.setFillColor(NSColor.black.withAlphaComponent(alpha * 0.65).cgColor)
        context.fill(canvas)
    }

    NSGraphicsContext.restoreGraphicsState()
    return pixelBuffer
}

func savePanelPreview(_ image: CGImage, index: Int) {
    let bitmap = NSBitmapImageRep(cgImage: image)
    guard let data = bitmap.representation(using: .png, properties: [:]) else { return }
    let filename = String(format: "frame_%04d.png", index)
    try? data.write(to: framesDir.appendingPathComponent(filename))
}

var frameNumber: Int64 = 0
var exportedFrameIndex = 1

for (shotIndex, shot) in shots.enumerated() {
    let sheet = loadCGImage(shot.sheetPath)
    let panels = cropPanels(from: sheet)
    for (panelIndex, panel) in panels.enumerated() {
        savePanelPreview(panel, index: exportedFrameIndex)
        exportedFrameIndex += 1
        for frameInPanel in 0..<framesPerPanel {
            while !input.isReadyForMoreMediaData {
                Thread.sleep(forTimeInterval: 0.005)
            }
            autoreleasepool {
                let buffer = render(panel: panel, title: shot.title, frameInPanel: frameInPanel, panelIndex: panelIndex, shotIndex: shotIndex)
                let time = CMTime(value: frameNumber, timescale: fps)
                if !adaptor.append(buffer, withPresentationTime: time) {
                    fatalError("Append failed: \(writer.error?.localizedDescription ?? "unknown error")")
                }
                frameNumber += 1
            }
        }
    }
    print("Assembled shot \(shotIndex + 1)/\(shots.count)")
}

input.markAsFinished()
writer.finishWriting {
    if writer.status == .completed {
        print("Wrote \(outputURL.path)")
        print("Exported \(exportedFrameIndex - 1) cropped frame images to \(framesDir.path)")
    } else {
        print("Failed: \(writer.error?.localizedDescription ?? "unknown error")")
        exit(1)
    }
    exit(0)
}

RunLoop.main.run()
