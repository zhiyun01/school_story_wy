import AVFoundation
import Foundation

struct DialogueCue {
    let id: String
    let start: Double
}

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let videoURL = root.appendingPathComponent("production_renders/full_short_animatic/subject_awake_full_short_animatic_temp_sound.mp4")
let cueURL = root.appendingPathComponent("production_audio/full_short_temp_mix/full_short_dialogue_cues.csv")
let dialogueDir = root.appendingPathComponent("production_audio/full_short_temp_mix/temp_dialogue")
let outputURL = root.appendingPathComponent("production_renders/full_short_animatic/subject_awake_full_short_animatic_temp_voiced.mp4")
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

let cueLines = try String(contentsOf: cueURL, encoding: .utf8)
    .split(separator: "\n")
    .dropFirst()
    .map(String.init)

let cues: [DialogueCue] = cueLines.compactMap { line in
    let fields = line.split(separator: ",", maxSplits: 5, omittingEmptySubsequences: false).map(String.init)
    guard fields.count == 6 else { return nil }
    return DialogueCue(id: fields[0], start: seconds(fields[1]))
}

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

for sourceAudio in try await videoAsset.loadTracks(withMediaType: .audio) {
    guard let audioTrack = composition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid) else {
        fatalError("Could not create soundscape track")
    }
    try audioTrack.insertTimeRange(CMTimeRange(start: .zero, duration: videoDuration), of: sourceAudio, at: .zero)
}

func addDialogue(_ cue: DialogueCue) async throws {
    let startTime = CMTime(seconds: cue.start, preferredTimescale: 600)
    guard startTime < videoDuration else { return }
    let url = dialogueDir.appendingPathComponent("\(cue.id).aiff")
    let asset = AVURLAsset(url: url)
    guard let source = try await asset.loadTracks(withMediaType: .audio).first else {
        print("Missing audio for \(cue.id)")
        return
    }
    let duration = try await asset.load(.duration)
    let remaining = videoDuration - startTime
    let insertDuration = min(duration, remaining)
    guard insertDuration > .zero else { return }
    guard let track = composition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid) else {
        fatalError("Could not create dialogue track")
    }
    try track.insertTimeRange(
        CMTimeRange(start: .zero, duration: insertDuration),
        of: source,
        at: startTime
    )
}

for cue in cues {
    try await addDialogue(cue)
}

guard let export = AVAssetExportSession(asset: composition, presetName: AVAssetExportPresetHighestQuality) else {
    fatalError("Could not create export")
}
export.outputURL = outputURL
export.outputFileType = .mp4
export.shouldOptimizeForNetworkUse = true
export.timeRange = CMTimeRange(start: .zero, duration: videoDuration)
try await export.export(to: outputURL, as: .mp4)

let rendered = AVURLAsset(url: outputURL)
let renderedDuration = try await rendered.load(.duration)
let videos = try await rendered.loadTracks(withMediaType: .video).count
let audios = try await rendered.loadTracks(withMediaType: .audio).count
print("Wrote \(outputURL.path)")
print("Duration: \(String(format: "%.1f", CMTimeGetSeconds(renderedDuration))) seconds")
print("Video tracks: \(videos)")
print("Audio tracks: \(audios)")
print("Dialogue cues: \(cues.count)")
