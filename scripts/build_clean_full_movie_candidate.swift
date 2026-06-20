import AVFoundation
import Foundation

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let pilotURL = root.appendingPathComponent("pilot_scene/mouth_animation/render/classroom_freeze_mouth_final_candidate_silent.mp4")
let scene03URL = root.appendingPathComponent("production_renders/scene03_04_hallway_agents/scene03_04_hallway_agents_clean_silent.mp4")
let scene05URL = root.appendingPathComponent("production_renders/scene05_06_cafeteria_gym/scene05_06_cafeteria_gym_clean_silent.mp4")
let scene07URL = root.appendingPathComponent("production_renders/scene07_08_science_lab/scene07_08_science_lab_clean_silent.mp4")
let scene09URL = root.appendingPathComponent("production_renders/scene09_11_climax_ending/scene09_11_climax_ending_clean_silent.mp4")
let audioURL = root.appendingPathComponent("production_renders/full_short_animatic/subject_awake_full_short_animatic_temp_voiced.mp4")
let outputURL = root.appendingPathComponent("production_renders/full_short_hybrid/subject_awake_clean_full_movie_candidate.mp4")
try? FileManager.default.removeItem(at: outputURL)

let segments: [(URL, Double, Double)] = [
    (pilotURL, 0.0, 55.0),
    (scene03URL, 55.0, 50.0),
    (scene05URL, 105.0, 90.0),
    (scene07URL, 195.0, 65.0),
    (scene09URL, 260.0, 80.0)
]

let audioAsset = AVURLAsset(url: audioURL)
let fullDuration = try await audioAsset.load(.duration)
guard abs(CMTimeGetSeconds(fullDuration) - 340.0) < 0.05 else {
    fatalError("Full audio bed must be 340 seconds")
}

let composition = AVMutableComposition()
guard let videoTrack = composition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid) else {
    fatalError("Could not create video track")
}

for (url, startSeconds, expectedDuration) in segments {
    let asset = AVURLAsset(url: url)
    let duration = try await asset.load(.duration)
    guard abs(CMTimeGetSeconds(duration) - expectedDuration) < 0.05 else {
        fatalError("\(url.lastPathComponent) expected \(expectedDuration)s, got \(CMTimeGetSeconds(duration))")
    }
    guard let source = try await asset.loadTracks(withMediaType: .video).first else {
        fatalError("Missing video track in \(url.lastPathComponent)")
    }
    try videoTrack.insertTimeRange(
        CMTimeRange(start: .zero, duration: duration),
        of: source,
        at: CMTime(seconds: startSeconds, preferredTimescale: 600)
    )
    videoTrack.preferredTransform = try await source.load(.preferredTransform)
}

for source in try await audioAsset.loadTracks(withMediaType: .audio) {
    guard let track = composition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid) else {
        fatalError("Could not create audio track")
    }
    try track.insertTimeRange(CMTimeRange(start: .zero, duration: fullDuration), of: source, at: .zero)
}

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
