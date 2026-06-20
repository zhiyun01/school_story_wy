import AVFoundation
import Foundation

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let baseHybridURL = root.appendingPathComponent("production_renders/full_short_hybrid/subject_awake_hybrid_scene01_06_temp_voiced.mp4")
let sceneURL = root.appendingPathComponent("production_renders/scene07_08_science_lab/scene07_08_science_lab_silent.mp4")
let fullAudioURL = root.appendingPathComponent("production_renders/full_short_animatic/subject_awake_full_short_animatic_temp_voiced.mp4")
let outputURL = root.appendingPathComponent("production_renders/full_short_hybrid/subject_awake_hybrid_scene01_08_temp_voiced.mp4")
try? FileManager.default.removeItem(at: outputURL)

let baseAsset = AVURLAsset(url: baseHybridURL)
let sceneAsset = AVURLAsset(url: sceneURL)
let audioAsset = AVURLAsset(url: fullAudioURL)

let fullDuration = try await audioAsset.load(.duration)
let baseDuration = try await baseAsset.load(.duration)
let sceneDuration = try await sceneAsset.load(.duration)
let sceneStart = CMTime(seconds: 195.0, preferredTimescale: 600)
let sceneEnd = CMTime(seconds: 260.0, preferredTimescale: 600)

guard abs(CMTimeGetSeconds(baseDuration) - 340.0) < 0.05 else { fatalError("Base hybrid must be 340s") }
guard abs(CMTimeGetSeconds(sceneDuration) - 65.0) < 0.05 else { fatalError("Scene pass must be 65s") }

let composition = AVMutableComposition()
guard let videoTrack = composition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid) else {
    fatalError("Could not create video track")
}

func addVideo(_ asset: AVURLAsset, range: CMTimeRange, at time: CMTime) async throws {
    guard let source = try await asset.loadTracks(withMediaType: .video).first else { fatalError("Missing video") }
    try videoTrack.insertTimeRange(range, of: source, at: time)
    videoTrack.preferredTransform = try await source.load(.preferredTransform)
}

func addAudioTracks(_ asset: AVURLAsset, range: CMTimeRange, at time: CMTime) async throws {
    for source in try await asset.loadTracks(withMediaType: .audio) {
        guard let track = composition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid) else {
            fatalError("Could not create audio track")
        }
        try track.insertTimeRange(range, of: source, at: time)
    }
}

try await addVideo(baseAsset, range: CMTimeRange(start: .zero, duration: sceneStart), at: .zero)
try await addVideo(sceneAsset, range: CMTimeRange(start: .zero, duration: sceneDuration), at: sceneStart)
try await addVideo(baseAsset, range: CMTimeRange(start: sceneEnd, duration: baseDuration - sceneEnd), at: sceneEnd)

try await addAudioTracks(audioAsset, range: CMTimeRange(start: .zero, duration: fullDuration), at: .zero)

guard let export = AVAssetExportSession(asset: composition, presetName: AVAssetExportPresetHighestQuality) else {
    fatalError("Could not create export")
}
export.outputURL = outputURL
export.outputFileType = .mp4
export.shouldOptimizeForNetworkUse = true
export.timeRange = CMTimeRange(start: .zero, duration: fullDuration)
try await export.export(to: outputURL, as: .mp4)

let rendered = AVURLAsset(url: outputURL)
let duration = try await rendered.load(.duration)
let videos = try await rendered.loadTracks(withMediaType: .video).count
let audios = try await rendered.loadTracks(withMediaType: .audio).count
print("Wrote \(outputURL.path)")
print("Duration: \(String(format: "%.1f", CMTimeGetSeconds(duration))) seconds")
print("Video tracks: \(videos)")
print("Audio tracks: \(audios)")
print("Scene 7-8 replacement: 195.0-260.0 seconds")
