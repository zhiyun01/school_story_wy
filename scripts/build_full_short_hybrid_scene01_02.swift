import AVFoundation
import Foundation

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let pilotURL = root.appendingPathComponent("pilot_scene/mouth_animation/render/classroom_freeze_mouth_final_candidate_soundscape_voiced.mp4")
let animaticURL = root.appendingPathComponent("production_renders/full_short_animatic/subject_awake_full_short_animatic_temp_voiced.mp4")
let outputURL = root.appendingPathComponent("production_renders/full_short_hybrid/subject_awake_hybrid_scene01_02_temp_voiced.mp4")
try? FileManager.default.removeItem(at: outputURL)

let pilotAsset = AVURLAsset(url: pilotURL)
let animaticAsset = AVURLAsset(url: animaticURL)
let pilotDuration = try await pilotAsset.load(.duration)
let animaticDuration = try await animaticAsset.load(.duration)
let replacementBoundary = CMTime(seconds: 55.0, preferredTimescale: 600)

guard abs(CMTimeGetSeconds(pilotDuration) - 55.0) < 0.05 else {
    fatalError("Pilot duration must be 55.0 seconds, got \(CMTimeGetSeconds(pilotDuration))")
}
guard animaticDuration > replacementBoundary else {
    fatalError("Animatic is shorter than replacement boundary")
}

let composition = AVMutableComposition()

guard let outVideo = composition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid) else {
    fatalError("Could not create output video track")
}

func appendVideo(from asset: AVURLAsset, range: CMTimeRange, at time: CMTime) async throws {
    guard let source = try await asset.loadTracks(withMediaType: .video).first else {
        fatalError("Missing video track")
    }
    try outVideo.insertTimeRange(range, of: source, at: time)
    outVideo.preferredTransform = try await source.load(.preferredTransform)
}

func appendAudioTracks(from asset: AVURLAsset, range: CMTimeRange, at time: CMTime) async throws {
    for source in try await asset.loadTracks(withMediaType: .audio) {
        guard let outAudio = composition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid) else {
            fatalError("Could not create audio track")
        }
        try outAudio.insertTimeRange(range, of: source, at: time)
    }
}

let pilotRange = CMTimeRange(start: .zero, duration: pilotDuration)
let animaticRemainder = CMTimeRange(start: replacementBoundary, duration: animaticDuration - replacementBoundary)

try await appendVideo(from: pilotAsset, range: pilotRange, at: .zero)
try await appendAudioTracks(from: pilotAsset, range: pilotRange, at: .zero)

try await appendVideo(from: animaticAsset, range: animaticRemainder, at: pilotDuration)
try await appendAudioTracks(from: animaticAsset, range: animaticRemainder, at: pilotDuration)

guard let export = AVAssetExportSession(asset: composition, presetName: AVAssetExportPresetHighestQuality) else {
    fatalError("Could not create export")
}
export.outputURL = outputURL
export.outputFileType = .mp4
export.shouldOptimizeForNetworkUse = true
export.timeRange = CMTimeRange(start: .zero, duration: pilotDuration + animaticRemainder.duration)
try await export.export(to: outputURL, as: .mp4)

let rendered = AVURLAsset(url: outputURL)
let duration = try await rendered.load(.duration)
let videos = try await rendered.loadTracks(withMediaType: .video).count
let audios = try await rendered.loadTracks(withMediaType: .audio).count

print("Wrote \(outputURL.path)")
print("Duration: \(String(format: "%.1f", CMTimeGetSeconds(duration))) seconds")
print("Video tracks: \(videos)")
print("Audio tracks: \(audios)")
print("Pilot replacement: 0.0-55.0 seconds")
