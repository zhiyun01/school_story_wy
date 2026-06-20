import AVFoundation
import Foundation

struct DialogueLine {
    let id: String
    let start: Double
}

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let videoURL = root.appendingPathComponent("pilot_scene/render/classroom_freeze_pilot_silent.mp4")
let sfxURL = root.appendingPathComponent("pilot_scene/audio/temp_sfx.wav")
let outputURL = root.appendingPathComponent("pilot_scene/render/classroom_freeze_pilot_temp_voiced.mp4")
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
let videoTracks = try await videoAsset.loadTracks(withMediaType: .video)
guard let sourceVideo = videoTracks.first else {
    fatalError("No video track")
}

guard let videoTrack = composition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid) else {
    fatalError("Could not create video track")
}
try videoTrack.insertTimeRange(CMTimeRange(start: .zero, duration: videoDuration), of: sourceVideo, at: .zero)
videoTrack.preferredTransform = try await sourceVideo.load(.preferredTransform)

func addAudioFile(_ url: URL, at seconds: Double, volume: Float = 1.0) async throws {
    let asset = AVURLAsset(url: url)
    let tracks = try await asset.loadTracks(withMediaType: .audio)
    guard let source = tracks.first else {
        print("Skipping missing audio track: \(url.lastPathComponent)")
        return
    }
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

try await addAudioFile(sfxURL, at: 0.0)

for line in lines {
    let url = root.appendingPathComponent("pilot_scene/audio/temp_dialogue/\(line.id).aiff")
    try await addAudioFile(url, at: line.start)
}

guard let export = AVAssetExportSession(asset: composition, presetName: AVAssetExportPresetHighestQuality) else {
    fatalError("Could not create export session")
}
export.outputURL = outputURL
export.outputFileType = .mp4
export.shouldOptimizeForNetworkUse = true
try await export.export(to: outputURL, as: .mp4)

print("Wrote \(outputURL.path)")
print("Duration: \(String(format: "%.1f", CMTimeGetSeconds(videoDuration))) seconds")
