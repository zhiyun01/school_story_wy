import AVFoundation
import Foundation

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let videoURL = root.appendingPathComponent("subject_awake_frame_animation.mp4")
let audioURL = root.appendingPathComponent("narration.aiff")
let outputURL = root.appendingPathComponent("subject_awake_voiced_animation.mp4")
try? FileManager.default.removeItem(at: outputURL)

let composition = AVMutableComposition()
let videoAsset = AVURLAsset(url: videoURL)
let audioAsset = AVURLAsset(url: audioURL)

let videoTracks = try await videoAsset.loadTracks(withMediaType: .video)
let audioTracks = try await audioAsset.loadTracks(withMediaType: .audio)
guard let sourceVideoTrack = videoTracks.first else {
    fatalError("No video track found")
}
guard let sourceAudioTrack = audioTracks.first else {
    fatalError("No audio track found")
}

let videoDuration = try await videoAsset.load(.duration)
let audioDuration = try await audioAsset.load(.duration)

guard let videoTrack = composition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid) else {
    fatalError("Could not add video track")
}
try videoTrack.insertTimeRange(CMTimeRange(start: .zero, duration: videoDuration), of: sourceVideoTrack, at: .zero)
videoTrack.preferredTransform = try await sourceVideoTrack.load(.preferredTransform)

guard let audioTrack = composition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid) else {
    fatalError("Could not add audio track")
}
try audioTrack.insertTimeRange(CMTimeRange(start: .zero, duration: audioDuration), of: sourceAudioTrack, at: .zero)

guard let export = AVAssetExportSession(asset: composition, presetName: AVAssetExportPresetHighestQuality) else {
    fatalError("Could not create export session")
}
export.outputURL = outputURL
export.outputFileType = .mp4
export.shouldOptimizeForNetworkUse = true
try await export.export(to: outputURL, as: .mp4)

print("Wrote \(outputURL.path)")
print("Video duration: \(String(format: "%.1f", CMTimeGetSeconds(videoDuration))) seconds")
print("Audio duration: \(String(format: "%.1f", CMTimeGetSeconds(audioDuration))) seconds")
