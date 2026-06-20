import AVFoundation
import Foundation

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let sourceDir = root.appendingPathComponent("production_renders/final_candidate")
let outputDir = root.appendingPathComponent("production_renders/final_delivery")
try FileManager.default.createDirectory(at: outputDir, withIntermediateDirectories: true)

struct ExportJob {
    let input: URL
    let output: URL
}

let jobs = [
    ExportJob(
        input: sourceDir.appendingPathComponent("subject_awake_final_candidate_temp_voiced.mp4"),
        output: outputDir.appendingPathComponent("subject_awake_final_30fps_voiced.mp4")
    ),
    ExportJob(
        input: sourceDir.appendingPathComponent("subject_awake_final_candidate_silent_backup.mp4"),
        output: outputDir.appendingPathComponent("subject_awake_final_30fps_silent_backup.mp4")
    )
]

func export30fps(job: ExportJob) async throws {
    try? FileManager.default.removeItem(at: job.output)

    let asset = AVURLAsset(url: job.input)
    let duration = try await asset.load(.duration)
    let composition = AVMutableComposition()

    guard let sourceVideo = try await asset.loadTracks(withMediaType: .video).first,
          let videoTrack = composition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid) else {
        fatalError("Missing video track in \(job.input.lastPathComponent)")
    }

    try videoTrack.insertTimeRange(CMTimeRange(start: .zero, duration: duration), of: sourceVideo, at: .zero)
    let transform = try await sourceVideo.load(.preferredTransform)
    videoTrack.preferredTransform = transform

    for sourceAudio in try await asset.loadTracks(withMediaType: .audio) {
        guard let audioTrack = composition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid) else {
            continue
        }
        try audioTrack.insertTimeRange(CMTimeRange(start: .zero, duration: duration), of: sourceAudio, at: .zero)
    }

    let naturalSize = try await sourceVideo.load(.naturalSize)
    let transformed = naturalSize.applying(transform)
    let renderSize = CGSize(width: abs(transformed.width), height: abs(transformed.height))

    let instruction = AVMutableVideoCompositionInstruction()
    instruction.timeRange = CMTimeRange(start: .zero, duration: duration)
    let layerInstruction = AVMutableVideoCompositionLayerInstruction(assetTrack: videoTrack)
    layerInstruction.setTransform(transform, at: .zero)
    instruction.layerInstructions = [layerInstruction]

    let videoComposition = AVMutableVideoComposition()
    videoComposition.instructions = [instruction]
    videoComposition.frameDuration = CMTime(value: 1, timescale: 30)
    videoComposition.renderSize = renderSize

    guard let export = AVAssetExportSession(asset: composition, presetName: AVAssetExportPresetHighestQuality) else {
        fatalError("Could not create export session")
    }
    export.outputURL = job.output
    export.outputFileType = .mp4
    export.shouldOptimizeForNetworkUse = true
    export.videoComposition = videoComposition
    export.timeRange = CMTimeRange(start: .zero, duration: duration)
    try await export.export(to: job.output, as: .mp4)

    let rendered = AVURLAsset(url: job.output)
    let renderedDuration = try await rendered.load(.duration)
    let renderedVideo = try await rendered.loadTracks(withMediaType: .video).first
    let fps = try await renderedVideo?.load(.nominalFrameRate) ?? 0
    let size = try await renderedVideo?.load(.naturalSize) ?? .zero
    let audioCount = try await rendered.loadTracks(withMediaType: .audio).count

    print("Wrote \(job.output.path)")
    print("Duration: \(String(format: "%.1f", CMTimeGetSeconds(renderedDuration))) seconds")
    print("Frame rate: \(String(format: "%.1f", fps)) fps")
    print("Size: \(Int(size.width))x\(Int(size.height))")
    print("Audio tracks: \(audioCount)")
}

for job in jobs {
    try await export30fps(job: job)
}
