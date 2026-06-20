import AppKit
import AVFoundation
import QuartzCore
import Foundation

struct DialogueCue {
    let id: String
    let start: Double
    let character: String
    let text: String
}

struct AudioLane {
    let track: AVMutableCompositionTrack
    var end: Double
}

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let outputDir = root.appendingPathComponent("production_renders/final_delivery")
try FileManager.default.createDirectory(at: outputDir, withIntermediateDirectories: true)

let silentVideoURL = root.appendingPathComponent("production_renders/final_candidate/subject_awake_final_candidate_silent_backup.mp4")
let soundscapeURL = root.appendingPathComponent("production_audio/full_short_temp_mix/subject_awake_full_short_temp_soundscape.wav")
let dialogueCueURL = root.appendingPathComponent("production_audio/full_short_temp_mix/full_short_dialogue_cues.csv")
let clearDialogueDir = root.appendingPathComponent("production_audio/full_short_temp_mix/clear_dialogue")
let originalDialogueDir = root.appendingPathComponent("production_audio/full_short_temp_mix/temp_dialogue")
let dialogueDir = FileManager.default.fileExists(atPath: clearDialogueDir.path) ? clearDialogueDir : originalDialogueDir
let usingClearDialogue = FileManager.default.fileExists(atPath: clearDialogueDir.path)
let outputName = usingClearDialogue
    ? "subject_awake_improved_clear_voice_30fps_subtitled.mp4"
    : "subject_awake_improved_clear_30fps_subtitled.mp4"
let outputURL = outputDir.appendingPathComponent(outputName)
try? FileManager.default.removeItem(at: outputURL)

func seconds(_ time: String) -> Double {
    let parts = time.split(separator: ":")
    guard parts.count == 2,
          let minutes = Double(parts[0]),
          let seconds = Double(parts[1]) else {
        return 0
    }
    return minutes * 60 + seconds
}

func dialogueCues() throws -> [DialogueCue] {
    try String(contentsOf: dialogueCueURL, encoding: .utf8)
        .split(separator: "\n")
        .dropFirst()
        .compactMap { rawLine in
            let fields = rawLine.split(separator: ",", maxSplits: 5, omittingEmptySubsequences: false).map(String.init)
            guard fields.count == 6 else { return nil }
            return DialogueCue(id: fields[0], start: seconds(fields[1]), character: fields[2], text: fields[5])
        }
        .sorted { $0.start < $1.start }
}

func addAudioMixTrack(
    sourceURL: URL,
    to composition: AVMutableComposition,
    at startSeconds: Double,
    maxDuration: CMTime,
    volume: Float,
    parameters: inout [AVMutableAudioMixInputParameters]
) async throws -> Double {
    let asset = AVURLAsset(url: sourceURL)
    guard let source = try await asset.loadTracks(withMediaType: .audio).first,
          let track = composition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid) else {
        return startSeconds
    }

    let start = CMTime(seconds: startSeconds, preferredTimescale: 600)
    let assetDuration = try await asset.load(.duration)
    let insertDuration = min(assetDuration, maxDuration - start)
    guard insertDuration > .zero else { return startSeconds }

    try track.insertTimeRange(CMTimeRange(start: .zero, duration: insertDuration), of: source, at: start)
    let mix = AVMutableAudioMixInputParameters(track: track)
    mix.setVolume(volume, at: .zero)
    parameters.append(mix)
    return startSeconds + CMTimeGetSeconds(insertDuration)
}

func subtitleEndTimes(for cues: [DialogueCue], duration: Double) -> [Double] {
    cues.enumerated().map { index, cue in
        let nextStart = index + 1 < cues.count ? cues[index + 1].start : duration
        let estimatedRead = min(4.4, max(1.25, Double(cue.text.count) / 17.5))
        return min(duration, max(cue.start + 0.8, min(nextStart - 0.08, cue.start + estimatedRead)))
    }
}

func subtitleImage(text: String, size: CGSize) -> CGImage {
    guard let context = CGContext(
        data: nil,
        width: Int(size.width),
        height: Int(size.height),
        bitsPerComponent: 8,
        bytesPerRow: Int(size.width) * 4,
        space: CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else {
        fatalError("Could not create subtitle context")
    }

    let rect = CGRect(origin: .zero, size: size)
    let path = NSBezierPath(roundedRect: rect.insetBy(dx: 1, dy: 1), xRadius: 12, yRadius: 12)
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
    let textRect = CGRect(x: 28, y: 24, width: size.width - 56, height: size.height - 42)
    text.draw(in: textRect, withAttributes: attrs)
    NSGraphicsContext.restoreGraphicsState()

    guard let image = context.makeImage() else { fatalError("Could not make subtitle image") }
    return image
}

extension NSBezierPath {
    var cgPath: CGPath {
        let path = CGMutablePath()
        var points = [NSPoint](repeating: .zero, count: 3)
        for i in 0..<elementCount {
            switch element(at: i, associatedPoints: &points) {
            case .moveTo:
                path.move(to: points[0])
            case .lineTo:
                path.addLine(to: points[0])
            case .curveTo:
                path.addCurve(to: points[2], control1: points[0], control2: points[1])
            case .closePath:
                path.closeSubpath()
            @unknown default:
                break
            }
        }
        return path
    }
}

func makeSubtitleLayer(text: String, start: Double, end: Double, renderSize: CGSize) -> CALayer {
    let boxWidth = renderSize.width - 120
    let boxHeight: CGFloat = 116
    let box = CALayer()
    box.frame = CGRect(x: 60, y: 42, width: boxWidth, height: boxHeight)
    box.contents = subtitleImage(text: text, size: CGSize(width: boxWidth, height: boxHeight))
    box.opacity = 0

    let duration = max(0.3, end - start)
    let animation = CAKeyframeAnimation(keyPath: "opacity")
    animation.beginTime = AVCoreAnimationBeginTimeAtZero + start
    animation.duration = duration
    animation.values = [0, 1, 1, 0]
    animation.keyTimes = [0, 0.06, 0.92, 1]
    animation.isRemovedOnCompletion = false
    animation.fillMode = .both
    box.add(animation, forKey: "subtitleOpacity")

    return box
}

let cues = try dialogueCues()
let sourceAsset = AVURLAsset(url: silentVideoURL)
let duration = try await sourceAsset.load(.duration)
let durationSeconds = CMTimeGetSeconds(duration)
let composition = AVMutableComposition()

guard let sourceVideo = try await sourceAsset.loadTracks(withMediaType: .video).first,
      let videoTrack = composition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid) else {
    fatalError("Missing video track in \(silentVideoURL.path)")
}
try videoTrack.insertTimeRange(CMTimeRange(start: .zero, duration: duration), of: sourceVideo, at: .zero)

let transform = try await sourceVideo.load(.preferredTransform)
videoTrack.preferredTransform = transform
let naturalSize = try await sourceVideo.load(.naturalSize)
let transformedSize = naturalSize.applying(transform)
let renderSize = CGSize(width: abs(transformedSize.width), height: abs(transformedSize.height))

var audioParameters: [AVMutableAudioMixInputParameters] = []
_ = try await addAudioMixTrack(
    sourceURL: soundscapeURL,
    to: composition,
    at: 0,
    maxDuration: duration,
    volume: 0.13,
    parameters: &audioParameters
)

var lanes: [AudioLane] = []
var insertedCueCount = 0

for cue in cues {
    let start = cue.start
    let startTime = CMTime(seconds: start, preferredTimescale: 600)
    guard startTime < duration else { continue }

    let url = dialogueDir.appendingPathComponent("\(cue.id).aiff")
    let asset = AVURLAsset(url: url)
    guard let source = try await asset.loadTracks(withMediaType: .audio).first else {
        print("Missing dialogue audio: \(cue.id)")
        continue
    }

    let clipDuration = try await asset.load(.duration)
    let insertDuration = min(clipDuration, duration - startTime)
    guard insertDuration > .zero else { continue }

    let end = start + CMTimeGetSeconds(insertDuration)
    let laneIndex = lanes.firstIndex { $0.end <= start - 0.02 }
    let lane: AVMutableCompositionTrack
    if let laneIndex {
        lane = lanes[laneIndex].track
        lanes[laneIndex].end = end
    } else {
        guard let track = composition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid) else {
            fatalError("Could not make dialogue lane")
        }
        lanes.append(AudioLane(track: track, end: end))
        lane = track
        let mix = AVMutableAudioMixInputParameters(track: track)
        mix.setVolume(1.0, at: .zero)
        audioParameters.append(mix)
    }

    try lane.insertTimeRange(CMTimeRange(start: .zero, duration: insertDuration), of: source, at: startTime)
    insertedCueCount += 1
}

let instruction = AVMutableVideoCompositionInstruction()
instruction.timeRange = CMTimeRange(start: .zero, duration: duration)
let layerInstruction = AVMutableVideoCompositionLayerInstruction(assetTrack: videoTrack)
layerInstruction.setTransform(transform, at: .zero)
instruction.layerInstructions = [layerInstruction]

let videoComposition = AVMutableVideoComposition()
videoComposition.instructions = [instruction]
videoComposition.renderSize = renderSize
videoComposition.frameDuration = CMTime(value: 1, timescale: 30)

let parentLayer = CALayer()
let videoLayer = CALayer()
parentLayer.frame = CGRect(origin: .zero, size: renderSize)
videoLayer.frame = parentLayer.frame
parentLayer.addSublayer(videoLayer)

let subtitleEnds = subtitleEndTimes(for: cues, duration: durationSeconds)
for (index, cue) in cues.enumerated() {
    let label = cue.character == "Narrator" ? cue.text : "\(cue.character): \(cue.text)"
    parentLayer.addSublayer(makeSubtitleLayer(text: label, start: cue.start, end: subtitleEnds[index], renderSize: renderSize))
}

videoComposition.animationTool = AVVideoCompositionCoreAnimationTool(postProcessingAsVideoLayer: videoLayer, in: parentLayer)

let audioMix = AVMutableAudioMix()
audioMix.inputParameters = audioParameters

guard let export = AVAssetExportSession(asset: composition, presetName: AVAssetExportPresetHighestQuality) else {
    fatalError("Could not create export session")
}
export.outputURL = outputURL
export.outputFileType = .mp4
export.shouldOptimizeForNetworkUse = true
export.timeRange = CMTimeRange(start: .zero, duration: duration)
export.videoComposition = videoComposition
export.audioMix = audioMix
try await export.export(to: outputURL, as: .mp4)

let rendered = AVURLAsset(url: outputURL)
let renderedDuration = try await rendered.load(.duration)
let renderedVideo = try await rendered.loadTracks(withMediaType: .video).first
let fps = try await renderedVideo?.load(.nominalFrameRate) ?? 0
let audioTrackCount = try await rendered.loadTracks(withMediaType: .audio).count

print("Wrote \(outputURL.path)")
print("Duration: \(String(format: "%.1f", CMTimeGetSeconds(renderedDuration))) seconds")
print("Frame rate: \(String(format: "%.1f", fps)) fps")
print("Audio tracks: \(audioTrackCount)")
print("Dialogue cues inserted: \(insertedCueCount)")
print("Subtitles burned in: \(cues.count)")
