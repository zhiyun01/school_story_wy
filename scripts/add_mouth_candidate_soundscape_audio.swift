import AVFoundation
import Foundation

struct DialogueLine {
    let id: String
    let start: Double
}

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let videoURL = root.appendingPathComponent("pilot_scene/mouth_animation/render/classroom_freeze_mouth_final_candidate_silent.mp4")
let soundscapeURL = root.appendingPathComponent("pilot_scene/audio/pilot_soundscape_mix.wav")
let outputURL = root.appendingPathComponent("pilot_scene/mouth_animation/render/classroom_freeze_mouth_final_candidate_soundscape_voiced.mp4")
try? FileManager.default.removeItem(at: outputURL)

let lines: [DialogueLine] = [
    DialogueLine(id: "P01_MR_001", start: 0.8),
    DialogueLine(id: "P02_WI_001", start: 7.0),
    DialogueLine(id: "P03_JO_001", start: 10.5),
    DialogueLine(id: "P03_MA_001", start: 13.2),
    DialogueLine(id: "P05_WI_001", start: 22.0),
    DialogueLine(id: "P05_JO_001", start: 24.0),
    DialogueLine(id: "P06_MA_001", start: 30.5),
    DialogueLine(id: "P07_MA_001", start: 38.0),
    DialogueLine(id: "P09_WI_001", start: 49.5),
    DialogueLine(id: "P09_NA_001", start: 52.8)
]

let composition = AVMutableComposition()
let videoAsset = AVURLAsset(url: videoURL)
let videoDuration = try await videoAsset.load(.duration)

guard let sourceVideo = try await videoAsset.loadTracks(withMediaType: .video).first else {
    fatalError("No video track")
}
guard let videoTrack = composition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid) else {
    fatalError("Could not create video track")
}

try videoTrack.insertTimeRange(CMTimeRange(start: .zero, duration: videoDuration), of: sourceVideo, at: .zero)
videoTrack.preferredTransform = try await sourceVideo.load(.preferredTransform)

func addAudio(_ url: URL, at seconds: Double) async throws {
    let asset = AVURLAsset(url: url)
    guard let source = try await asset.loadTracks(withMediaType: .audio).first else { return }
    let duration = try await asset.load(.duration)
    guard let track = composition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid) else {
        fatalError("Could not create audio track")
    }
    try track.insertTimeRange(
        CMTimeRange(start: .zero, duration: duration),
        of: source,
        at: CMTime(seconds: seconds, preferredTimescale: 600)
    )
}

try await addAudio(soundscapeURL, at: 0)
for line in lines {
    try await addAudio(root.appendingPathComponent("pilot_scene/audio/temp_dialogue/\(line.id).aiff"), at: line.start)
}

guard let export = AVAssetExportSession(asset: composition, presetName: AVAssetExportPresetHighestQuality) else {
    fatalError("Could not create export")
}

export.outputURL = outputURL
export.outputFileType = .mp4
export.shouldOptimizeForNetworkUse = true
try await export.export(to: outputURL, as: .mp4)

let audioTracks = try await AVURLAsset(url: outputURL).loadTracks(withMediaType: .audio)
print("Wrote \(outputURL.path)")
print("Duration: \(String(format: "%.1f", CMTimeGetSeconds(videoDuration))) seconds")
print("Audio tracks: \(audioTracks.count)")
