import AVFoundation
import Foundation

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let sceneVideoURL = root.appendingPathComponent("production_renders/scene03_04_hallway_agents/scene03_04_hallway_agents_silent.mp4")
let pilotHybridURL = root.appendingPathComponent("production_renders/full_short_hybrid/subject_awake_hybrid_scene01_02_temp_voiced.mp4")
let fullVoicedURL = root.appendingPathComponent("production_renders/full_short_animatic/subject_awake_full_short_animatic_temp_voiced.mp4")
let sceneVoicedURL = root.appendingPathComponent("production_renders/scene03_04_hallway_agents/scene03_04_hallway_agents_temp_voiced.mp4")
let hybridURL = root.appendingPathComponent("production_renders/full_short_hybrid/subject_awake_hybrid_scene01_04_temp_voiced.mp4")
try? FileManager.default.removeItem(at: sceneVoicedURL)
try? FileManager.default.removeItem(at: hybridURL)

let sceneAsset = AVURLAsset(url: sceneVideoURL)
let fullVoicedAsset = AVURLAsset(url: fullVoicedURL)
let pilotHybridAsset = AVURLAsset(url: pilotHybridURL)

let sceneDuration = try await sceneAsset.load(.duration)
let fullDuration = try await fullVoicedAsset.load(.duration)
let pilotHybridDuration = try await pilotHybridAsset.load(.duration)
let sceneStart = CMTime(seconds: 55.0, preferredTimescale: 600)
let sceneEnd = CMTime(seconds: 105.0, preferredTimescale: 600)
let sceneRangeInFull = CMTimeRange(start: sceneStart, duration: sceneEnd - sceneStart)

guard abs(CMTimeGetSeconds(sceneDuration) - 50.0) < 0.05 else {
    fatalError("Scene 3-4 replacement must be 50 seconds")
}

func addVideo(_ sourceAsset: AVURLAsset, range: CMTimeRange, to composition: AVMutableComposition, at time: CMTime, target: AVMutableCompositionTrack? = nil) async throws -> AVMutableCompositionTrack {
    guard let source = try await sourceAsset.loadTracks(withMediaType: .video).first else {
        fatalError("Missing video track")
    }
    let track = target ?? composition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid)!
    try track.insertTimeRange(range, of: source, at: time)
    track.preferredTransform = try await source.load(.preferredTransform)
    return track
}

func addAudio(_ sourceAsset: AVURLAsset, range: CMTimeRange, to composition: AVMutableComposition, at time: CMTime) async throws {
    for source in try await sourceAsset.loadTracks(withMediaType: .audio) {
        guard let track = composition.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid) else {
            fatalError("Could not create audio track")
        }
        try track.insertTimeRange(range, of: source, at: time)
    }
}

// First create a standalone voiced Scene 3-4 replacement.
let sceneComposition = AVMutableComposition()
_ = try await addVideo(sceneAsset, range: CMTimeRange(start: .zero, duration: sceneDuration), to: sceneComposition, at: .zero)
try await addAudio(fullVoicedAsset, range: sceneRangeInFull, to: sceneComposition, at: .zero)

guard let sceneExport = AVAssetExportSession(asset: sceneComposition, presetName: AVAssetExportPresetHighestQuality) else {
    fatalError("Could not create scene export")
}
sceneExport.outputURL = sceneVoicedURL
sceneExport.outputFileType = .mp4
sceneExport.shouldOptimizeForNetworkUse = true
sceneExport.timeRange = CMTimeRange(start: .zero, duration: sceneDuration)
try await sceneExport.export(to: sceneVoicedURL, as: .mp4)

// Now build the full hybrid: 0-55 from prior hybrid, 55-105 from new scene, 105-340 from prior hybrid.
let sceneVoicedAsset = AVURLAsset(url: sceneVoicedURL)
let hybridComposition = AVMutableComposition()
guard let hybridVideo = hybridComposition.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid) else {
    fatalError("Could not create hybrid video track")
}

let firstRange = CMTimeRange(start: .zero, duration: sceneStart)
let middleRange = CMTimeRange(start: .zero, duration: sceneDuration)
let finalRange = CMTimeRange(start: sceneEnd, duration: pilotHybridDuration - sceneEnd)

_ = try await addVideo(pilotHybridAsset, range: firstRange, to: hybridComposition, at: .zero, target: hybridVideo)
try await addAudio(pilotHybridAsset, range: firstRange, to: hybridComposition, at: .zero)

_ = try await addVideo(sceneVoicedAsset, range: middleRange, to: hybridComposition, at: sceneStart, target: hybridVideo)
try await addAudio(sceneVoicedAsset, range: middleRange, to: hybridComposition, at: sceneStart)

_ = try await addVideo(pilotHybridAsset, range: finalRange, to: hybridComposition, at: sceneEnd, target: hybridVideo)
try await addAudio(pilotHybridAsset, range: finalRange, to: hybridComposition, at: sceneEnd)

guard let hybridExport = AVAssetExportSession(asset: hybridComposition, presetName: AVAssetExportPresetHighestQuality) else {
    fatalError("Could not create hybrid export")
}
hybridExport.outputURL = hybridURL
hybridExport.outputFileType = .mp4
hybridExport.shouldOptimizeForNetworkUse = true
hybridExport.timeRange = CMTimeRange(start: .zero, duration: fullDuration)
try await hybridExport.export(to: hybridURL, as: .mp4)

for url in [sceneVoicedURL, hybridURL] {
    let asset = AVURLAsset(url: url)
    let duration = try await asset.load(.duration)
    let videos = try await asset.loadTracks(withMediaType: .video).count
    let audios = try await asset.loadTracks(withMediaType: .audio).count
    print("\(url.lastPathComponent): \(String(format: "%.1f", CMTimeGetSeconds(duration)))s video=\(videos) audio=\(audios)")
}
