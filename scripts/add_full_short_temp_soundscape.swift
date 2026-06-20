import AVFoundation
import Foundation

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let videoURL = root.appendingPathComponent("production_renders/full_short_animatic/subject_awake_full_short_animatic_silent.mp4")
let audioURL = root.appendingPathComponent("production_audio/full_short_temp_mix/subject_awake_full_short_temp_soundscape.wav")
let outputURL = root.appendingPathComponent("production_renders/full_short_animatic/subject_awake_full_short_animatic_temp_sound.mp4")
try? FileManager.default.removeItem(at: outputURL)

let composition = AVMutableComposition()
let videoAsset = AVURLAsset(url: videoURL)
let audioAsset = AVURLAsset(url: audioURL)
let videoDuration = try await videoAsset.load(.duration)
let audioDuration = try await audioAsset.load(.duration)

guard let sourceVideo = try await videoAsset.loadTracks(withMediaType: .video).first else {
    fatalError("No video track")
}
guard let sourceAudio = try await audioAsset.loadTracks(withMediaType: .audio).first else {
    fatalError("No audio track")
}
guard let videoTrack = composition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid),
      let audioTrack = composition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid) else {
    fatalError("Could not create composition tracks")
}

try videoTrack.insertTimeRange(CMTimeRange(start: .zero, duration: videoDuration), of: sourceVideo, at: .zero)
try audioTrack.insertTimeRange(CMTimeRange(start: .zero, duration: min(videoDuration, audioDuration)), of: sourceAudio, at: .zero)
videoTrack.preferredTransform = try await sourceVideo.load(.preferredTransform)

guard let export = AVAssetExportSession(asset: composition, presetName: AVAssetExportPresetHighestQuality) else {
    fatalError("Could not create export")
}

export.outputURL = outputURL
export.outputFileType = .mp4
export.shouldOptimizeForNetworkUse = true
try await export.export(to: outputURL, as: .mp4)

let rendered = AVURLAsset(url: outputURL)
let renderedDuration = try await rendered.load(.duration)
let videos = try await rendered.loadTracks(withMediaType: .video).count
let audios = try await rendered.loadTracks(withMediaType: .audio).count
print("Wrote \(outputURL.path)")
print("Duration: \(String(format: "%.1f", CMTimeGetSeconds(renderedDuration))) seconds")
print("Video tracks: \(videos)")
print("Audio tracks: \(audios)")
