import AVFoundation
import Foundation

struct DialogueCue {
    let id: String
    let start: Double
}

struct AudioLane {
    let track: AVMutableCompositionTrack
    var end: Double
}

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let outputDir = root.appendingPathComponent("production_renders/final_candidate")
try FileManager.default.createDirectory(at: outputDir, withIntermediateDirectories: true)

let finalURL = outputDir.appendingPathComponent("subject_awake_final_candidate_temp_voiced.mp4")
let silentURL = outputDir.appendingPathComponent("subject_awake_final_candidate_silent_backup.mp4")
try? FileManager.default.removeItem(at: finalURL)
try? FileManager.default.removeItem(at: silentURL)

let dialogueCueURL = root.appendingPathComponent("production_audio/full_short_temp_mix/full_short_dialogue_cues.csv")
let dialogueDir = root.appendingPathComponent("production_audio/full_short_temp_mix/temp_dialogue")
let soundscapeURL = root.appendingPathComponent("production_audio/full_short_temp_mix/subject_awake_full_short_temp_soundscape.wav")

let segments: [(URL, Double, Double)] = [
    (root.appendingPathComponent("pilot_scene/mouth_animation/render/classroom_freeze_mouth_final_candidate_silent.mp4"), 0.0, 55.0),
    (root.appendingPathComponent("production_renders/scene03_04_hallway_agents/scene03_04_hallway_agents_clean_silent.mp4"), 55.0, 50.0),
    (root.appendingPathComponent("production_renders/scene05_06_cafeteria_gym/scene05_06_cafeteria_gym_clean_silent.mp4"), 105.0, 90.0),
    (root.appendingPathComponent("production_renders/scene07_08_science_lab/scene07_08_science_lab_clean_silent.mp4"), 195.0, 65.0),
    (root.appendingPathComponent("production_renders/scene09_11_climax_ending/scene09_11_climax_ending_clean_silent.mp4"), 260.0, 80.0)
]

let fullDuration = CMTime(seconds: 340.0, preferredTimescale: 600)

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
        .compactMap { line in
            let fields = line.split(separator: ",", maxSplits: 5, omittingEmptySubsequences: false).map(String.init)
            guard fields.count == 6 else { return nil }
            return DialogueCue(id: fields[0], start: seconds(fields[1]))
        }
        .sorted { $0.start < $1.start }
}

func addPicture(to composition: AVMutableComposition) async throws {
    guard let videoTrack = composition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid) else {
        fatalError("Could not create video track")
    }

    for (url, startSeconds, expectedDuration) in segments {
        let asset = AVURLAsset(url: url)
        let duration = try await asset.load(.duration)
        let actualDuration = CMTimeGetSeconds(duration)
        guard abs(actualDuration - expectedDuration) < 0.05 else {
            fatalError("\(url.lastPathComponent) expected \(expectedDuration)s, got \(actualDuration)")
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

}

func export(_ composition: AVMutableComposition, to url: URL) async throws {
    guard let export = AVAssetExportSession(asset: composition, presetName: AVAssetExportPresetHighestQuality) else {
        fatalError("Could not create export session")
    }
    export.outputURL = url
    export.outputFileType = .mp4
    export.shouldOptimizeForNetworkUse = true
    export.timeRange = CMTimeRange(start: .zero, duration: fullDuration)
    try await export.export(to: url, as: .mp4)
}

let silentComposition = AVMutableComposition()
try await addPicture(to: silentComposition)
try await export(silentComposition, to: silentURL)

let voicedComposition = AVMutableComposition()
try await addPicture(to: voicedComposition)

let soundscapeAsset = AVURLAsset(url: soundscapeURL)
let soundscapeDuration = try await soundscapeAsset.load(.duration)
guard abs(CMTimeGetSeconds(soundscapeDuration) - CMTimeGetSeconds(fullDuration)) < 0.05 else {
    fatalError("Soundscape must be 340 seconds")
}
guard let soundscapeSource = try await soundscapeAsset.loadTracks(withMediaType: .audio).first,
      let soundscapeTrack = voicedComposition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid) else {
    fatalError("Could not add soundscape track")
}
try soundscapeTrack.insertTimeRange(CMTimeRange(start: .zero, duration: fullDuration), of: soundscapeSource, at: .zero)

let cues = try dialogueCues()
var lanes: [AudioLane] = []
var insertedCueCount = 0

for cue in cues {
    let start = cue.start
    let startTime = CMTime(seconds: start, preferredTimescale: 600)
    guard startTime < fullDuration else { continue }

    let url = dialogueDir.appendingPathComponent("\(cue.id).aiff")
    let asset = AVURLAsset(url: url)
    guard let source = try await asset.loadTracks(withMediaType: .audio).first else {
        print("Missing dialogue audio: \(cue.id)")
        continue
    }

    let duration = try await asset.load(.duration)
    let insertDuration = min(duration, fullDuration - startTime)
    guard insertDuration > .zero else { continue }

    let end = start + CMTimeGetSeconds(insertDuration)
    let laneIndex = lanes.firstIndex { $0.end <= start - 0.02 }
    let lane: AVMutableCompositionTrack
    if let laneIndex {
        lane = lanes[laneIndex].track
        lanes[laneIndex].end = end
    } else {
        guard let track = voicedComposition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid) else {
            fatalError("Could not create dialogue lane")
        }
        lanes.append(AudioLane(track: track, end: end))
        lane = track
    }

    try lane.insertTimeRange(CMTimeRange(start: .zero, duration: insertDuration), of: source, at: startTime)
    insertedCueCount += 1
}

try await export(voicedComposition, to: finalURL)

let finalAsset = AVURLAsset(url: finalURL)
let silentAsset = AVURLAsset(url: silentURL)
let finalDuration = try await finalAsset.load(.duration)
let silentDuration = try await silentAsset.load(.duration)
let finalVideos = try await finalAsset.loadTracks(withMediaType: .video).count
let finalAudios = try await finalAsset.loadTracks(withMediaType: .audio).count
let silentVideos = try await silentAsset.loadTracks(withMediaType: .video).count
let silentAudios = try await silentAsset.loadTracks(withMediaType: .audio).count

print("Wrote \(finalURL.path)")
print("Final duration: \(String(format: "%.1f", CMTimeGetSeconds(finalDuration))) seconds")
print("Final tracks: \(finalVideos) video, \(finalAudios) audio")
print("Dialogue cues inserted: \(insertedCueCount)")
print("Dialogue lanes: \(lanes.count)")
print("Wrote \(silentURL.path)")
print("Silent duration: \(String(format: "%.1f", CMTimeGetSeconds(silentDuration))) seconds")
print("Silent tracks: \(silentVideos) video, \(silentAudios) audio")
