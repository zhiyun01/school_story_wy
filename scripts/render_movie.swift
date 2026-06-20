import AppKit
import AVFoundation
import CoreImage
import Foundation

struct Scene {
    let imagePath: String
    let title: String
    let caption: String
    let duration: Double
    let zoomStart: CGFloat
    let zoomEnd: CGFloat
    let panXStart: CGFloat
    let panXEnd: CGFloat
    let panYStart: CGFloat
    let panYEnd: CGFloat
}

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let outputURL = root.appendingPathComponent("subject_awake_mini_movie.mp4")
try? FileManager.default.removeItem(at: outputURL)

let scenes: [Scene] = [
    Scene(
        imagePath: "scenes/scene_01_classroom_freeze.png",
        title: "Subject Awake",
        caption: "Science class goes silent. Mr. Reyes freezes mid-sentence, and William is the only one still moving.",
        duration: 8,
        zoomStart: 1.04, zoomEnd: 1.12,
        panXStart: -0.02, panXEnd: 0.02,
        panYStart: 0.00, panYEnd: -0.02
    ),
    Scene(
        imagePath: "scenes/scene_02_hallway_agents.png",
        title: "Secure the Building",
        caption: "The whole school is frozen. Outside, black vans arrive, and the agents already know William is awake.",
        duration: 8,
        zoomStart: 1.03, zoomEnd: 1.14,
        panXStart: 0.02, panXEnd: -0.02,
        panYStart: 0.00, panYEnd: 0.00
    ),
    Scene(
        imagePath: "scenes/scene_03_cafeteria_chase.png",
        title: "Cafeteria Chase",
        caption: "William throws a tray to distract the agents and uses the frozen students as cover.",
        duration: 8,
        zoomStart: 1.10, zoomEnd: 1.17,
        panXStart: 0.03, panXEnd: -0.03,
        panYStart: 0.01, panYEnd: -0.01
    ),
    Scene(
        imagePath: "scenes/scene_04_catwalk_escape.png",
        title: "Above the Gym",
        caption: "A blue beam strikes the ladder as William pulls himself onto the catwalk and races toward the science wing.",
        duration: 8,
        zoomStart: 1.04, zoomEnd: 1.15,
        panXStart: -0.02, panXEnd: 0.02,
        panYStart: -0.01, panYEnd: 0.01
    ),
    Scene(
        imagePath: "scenes/scene_05_lab_reveal.png",
        title: "The Test",
        caption: "The machine was built to scan the school for anyone who could resist. William is the match.",
        duration: 10,
        zoomStart: 1.02, zoomEnd: 1.13,
        panXStart: 0.00, panXEnd: -0.02,
        panYStart: 0.00, panYEnd: -0.01
    ),
    Scene(
        imagePath: "scenes/scene_06_locker_note.png",
        title: "The Message",
        caption: "The school wakes up. No one remembers the blue light, except William, and someone else.",
        duration: 8,
        zoomStart: 1.05, zoomEnd: 1.10,
        panXStart: -0.01, panXEnd: 0.01,
        panYStart: 0.00, panYEnd: -0.01
    )
]

let width = 1280
let height = 720
let fps: Int32 = 24
let fadeFrames = 18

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
input.expectsMediaDataInRealTime = false

let attrs: [String: Any] = [
    kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32ARGB,
    kCVPixelBufferWidthKey as String: width,
    kCVPixelBufferHeightKey as String: height,
    kCVPixelBufferCGImageCompatibilityKey as String: true,
    kCVPixelBufferCGBitmapContextCompatibilityKey as String: true
]

let adaptor = AVAssetWriterInputPixelBufferAdaptor(
    assetWriterInput: input,
    sourcePixelBufferAttributes: attrs
)

guard writer.canAdd(input) else {
    fatalError("Cannot add video input")
}
writer.add(input)
writer.startWriting()
writer.startSession(atSourceTime: .zero)

func loadImage(_ path: String) -> CGImage {
    let url = root.appendingPathComponent(path)
    guard let image = NSImage(contentsOf: url),
          let cg = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
        fatalError("Could not load image: \(path)")
    }
    return cg
}

func ease(_ x: CGFloat) -> CGFloat {
    return x * x * (3 - 2 * x)
}

func drawWrappedText(_ text: String, in rect: CGRect, font: NSFont, color: NSColor, alignment: NSTextAlignment = .left) {
    let paragraph = NSMutableParagraphStyle()
    paragraph.alignment = alignment
    paragraph.lineBreakMode = .byWordWrapping
    paragraph.lineSpacing = 4
    let attributes: [NSAttributedString.Key: Any] = [
        .font: font,
        .foregroundColor: color,
        .paragraphStyle: paragraph
    ]
    NSString(string: text).draw(in: rect, withAttributes: attributes)
}

func makePixelBuffer() -> CVPixelBuffer {
    var buffer: CVPixelBuffer?
    let status = CVPixelBufferCreate(kCFAllocatorDefault, width, height, kCVPixelFormatType_32ARGB, attrs as CFDictionary, &buffer)
    guard status == kCVReturnSuccess, let pixelBuffer = buffer else {
        fatalError("Could not create pixel buffer")
    }
    return pixelBuffer
}

func render(scene: Scene, image: CGImage, frameInScene: Int, sceneFrames: Int, globalFrame: Int) -> CVPixelBuffer {
    let pixelBuffer = makePixelBuffer()
    CVPixelBufferLockBaseAddress(pixelBuffer, [])
    defer { CVPixelBufferUnlockBaseAddress(pixelBuffer, []) }

    guard let base = CVPixelBufferGetBaseAddress(pixelBuffer) else {
        fatalError("Missing pixel buffer base address")
    }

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

    let nsContext = NSGraphicsContext(cgContext: context, flipped: false)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = nsContext

    let canvas = CGRect(x: 0, y: 0, width: width, height: height)
    context.setFillColor(NSColor.black.cgColor)
    context.fill(canvas)

    let t = ease(CGFloat(frameInScene) / CGFloat(max(1, sceneFrames - 1)))
    let zoom = scene.zoomStart + (scene.zoomEnd - scene.zoomStart) * t
    let panX = scene.panXStart + (scene.panXEnd - scene.panXStart) * t
    let panY = scene.panYStart + (scene.panYEnd - scene.panYStart) * t

    let imageAspect = CGFloat(image.width) / CGFloat(image.height)
    let canvasAspect = CGFloat(width) / CGFloat(height)
    var drawWidth: CGFloat
    var drawHeight: CGFloat
    if imageAspect > canvasAspect {
        drawHeight = CGFloat(height) * zoom
        drawWidth = drawHeight * imageAspect
    } else {
        drawWidth = CGFloat(width) * zoom
        drawHeight = drawWidth / imageAspect
    }
    let x = (CGFloat(width) - drawWidth) / 2 + panX * CGFloat(width)
    let y = (CGFloat(height) - drawHeight) / 2 + panY * CGFloat(height)
    context.draw(image, in: CGRect(x: x, y: y, width: drawWidth, height: drawHeight))

    let gradient = CGGradient(
        colorsSpace: CGColorSpaceCreateDeviceRGB(),
        colors: [
            NSColor.black.withAlphaComponent(0.72).cgColor,
            NSColor.black.withAlphaComponent(0.22).cgColor,
            NSColor.black.withAlphaComponent(0.06).cgColor
        ] as CFArray,
        locations: [0.0, 0.48, 1.0]
    )!
    context.drawLinearGradient(
        gradient,
        start: CGPoint(x: 0, y: 0),
        end: CGPoint(x: CGFloat(width) * 0.82, y: 0),
        options: []
    )

    let pulse = 0.5 + 0.5 * sin(Double(globalFrame) / Double(fps) * Double.pi * 1.8)
    context.setFillColor(NSColor(calibratedRed: 0.12, green: 0.55, blue: 1.0, alpha: 0.12 + 0.10 * pulse).cgColor)
    context.fill(canvas)

    let localFadeIn = min(1, CGFloat(frameInScene) / CGFloat(fadeFrames))
    let localFadeOut = min(1, CGFloat(sceneFrames - frameInScene - 1) / CGFloat(fadeFrames))
    let alpha = max(0, min(localFadeIn, localFadeOut))

    let captionX: CGFloat = 58
    let captionY: CGFloat = 62
    let captionW: CGFloat = min(680, CGFloat(width) - 116)
    let captionH: CGFloat = 172
    let box = CGRect(x: captionX, y: captionY, width: captionW, height: captionH)
    let path = NSBezierPath(roundedRect: box, xRadius: 8, yRadius: 8)
    NSColor.black.withAlphaComponent(0.62 * alpha).setFill()
    path.fill()
    NSColor(calibratedRed: 0.25, green: 0.70, blue: 1.0, alpha: 1 * alpha).setFill()
    NSBezierPath(rect: CGRect(x: captionX, y: captionY, width: 5, height: captionH)).fill()

    drawWrappedText(
        scene.title,
        in: CGRect(x: captionX + 24, y: captionY + 96, width: captionW - 48, height: 50),
        font: NSFont.boldSystemFont(ofSize: 34),
        color: NSColor.white.withAlphaComponent(alpha)
    )
    drawWrappedText(
        scene.caption,
        in: CGRect(x: captionX + 24, y: captionY + 34, width: captionW - 48, height: 64),
        font: NSFont.systemFont(ofSize: 22, weight: .regular),
        color: NSColor(calibratedWhite: 0.88, alpha: alpha)
    )

    if frameInScene < fadeFrames {
        context.setFillColor(NSColor.black.withAlphaComponent(1 - localFadeIn).cgColor)
        context.fill(canvas)
    } else if sceneFrames - frameInScene - 1 < fadeFrames {
        context.setFillColor(NSColor.black.withAlphaComponent(1 - localFadeOut).cgColor)
        context.fill(canvas)
    }

    NSGraphicsContext.restoreGraphicsState()
    return pixelBuffer
}

let loadedImages = scenes.map { loadImage($0.imagePath) }
var frameNumber: Int64 = 0

for (index, scene) in scenes.enumerated() {
    let sceneFrames = Int(scene.duration * Double(fps))
    for frame in 0..<sceneFrames {
        while !input.isReadyForMoreMediaData {
            Thread.sleep(forTimeInterval: 0.005)
        }
        autoreleasepool {
            let buffer = render(
                scene: scene,
                image: loadedImages[index],
                frameInScene: frame,
                sceneFrames: sceneFrames,
                globalFrame: Int(frameNumber)
            )
            let time = CMTime(value: frameNumber, timescale: fps)
            if !adaptor.append(buffer, withPresentationTime: time) {
                fatalError("Failed to append frame \(frameNumber): \(writer.error?.localizedDescription ?? "unknown error")")
            }
            frameNumber += 1
        }
    }
    print("Rendered scene \(index + 1)/\(scenes.count)")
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
