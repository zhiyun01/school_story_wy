import Foundation

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let outURL = root.appendingPathComponent("pilot_scene/audio/pilot_soundscape_mix.wav")
try? FileManager.default.removeItem(at: outURL)

let sampleRate = 44_100
let duration = 55.0
let totalSamples = Int(duration * Double(sampleRate))

var seed: UInt64 = 0x53A7C001
func noise() -> Double {
    seed = 2862933555777941757 &* seed &+ 3037000493
    let value = Double((seed >> 33) & 0xffff) / 65535.0
    return value * 2.0 - 1.0
}

func tone(_ t: Double, _ freq: Double) -> Double {
    sin(2.0 * Double.pi * freq * t)
}

func env(_ t: Double, _ start: Double, _ end: Double, fade: Double = 0.15) -> Double {
    if t < start || t > end { return 0 }
    let a = min(1.0, max(0.0, (t - start) / fade))
    let b = min(1.0, max(0.0, (end - t) / fade))
    return min(a, b)
}

func hit(_ t: Double, _ start: Double, length: Double, sharpness: Double = 8.0) -> Double {
    if t < start || t > start + length { return 0 }
    let x = (t - start) / length
    return pow(max(0.0, 1.0 - x), sharpness)
}

func chirp(_ t: Double, start: Double, length: Double, from: Double, to: Double) -> Double {
    if t < start || t > start + length { return 0 }
    let x = (t - start) / length
    let freq = from + (to - from) * x
    return tone(t, freq) * sin(Double.pi * x)
}

var samples: [Int16] = []
samples.reserveCapacity(totalSamples)

for i in 0..<totalSamples {
    let t = Double(i) / Double(sampleRate)
    var v = 0.0

    // Lived-in classroom before the freeze.
    let normal = env(t, 0.0, 15.7, fade: 0.85)
    v += noise() * 0.014 * normal
    v += tone(t, 62) * 0.012 * normal
    v += tone(t, 118) * 0.006 * normal
    v += tone(t, 231) * 0.0025 * normal

    // Soft chatter-like murmur, intentionally abstract and low under dialogue.
    let chatter = normal * (0.45 + 0.55 * sin(2 * Double.pi * 0.19 * t + 0.7))
    v += noise() * 0.010 * chatter
    v += tone(t, 310 + 18 * sin(2 * Double.pi * 0.8 * t)) * 0.0028 * chatter
    v += tone(t, 420 + 25 * sin(2 * Double.pi * 0.47 * t)) * 0.0024 * chatter

    // Clock, pencils, page turns, and one chair scrape.
    if t < 16.0 {
        let tick = t.truncatingRemainder(dividingBy: 1.0)
        if tick < 0.018 {
            v += (1.0 - tick / 0.018) * (0.15 * tone(t, 1250) + 0.045 * noise())
        }
    }
    for p in [2.4, 5.8, 8.7, 12.2] {
        v += noise() * 0.055 * hit(t, p, length: 0.11, sharpness: 4.5)
    }
    for p in [6.3, 14.2] {
        let scrape = env(t, p, p + 0.45, fade: 0.04)
        v += (noise() * 0.025 + tone(t, 220) * 0.018) * scrape
    }

    // The room gets unnaturally empty.
    v += tone(t, 880) * 0.010 * env(t, 15.0, 18.8, fade: 1.1)
    v += tone(t, 44) * 0.020 * env(t, 17.5, 55.0, fade: 1.6)

    // Small dread cue after William notices something is wrong.
    let dread = env(t, 18.0, 30.0, fade: 2.0)
    v += tone(t, 147) * 0.012 * dread
    v += tone(t, 196) * 0.006 * dread * (0.5 + 0.5 * sin(2 * Double.pi * 0.35 * t))

    // Blue pulse entry and shimmer across the room.
    v += chirp(t, start: 27.0, length: 5.4, from: 90, to: 420) * 0.075
    let pulse = env(t, 27.0, 50.5, fade: 2.0)
    v += tone(t, 72) * 0.070 * pulse * (0.70 + 0.30 * sin(2 * Double.pi * 1.1 * t))
    v += tone(t, 144) * 0.030 * pulse
    v += tone(t, 511 + 22 * sin(2 * Double.pi * 0.31 * t)) * 0.012 * pulse
    v += noise() * 0.018 * pulse * (0.5 + 0.5 * sin(2 * Double.pi * 5.8 * t))

    // Freeze hits and small object details.
    for p in [31.9, 36.95, 39.7] {
        v += chirp(t, start: p, length: 0.42, from: 640, to: 140) * 0.060
        v += noise() * 0.055 * hit(t, p + 0.06, length: 0.18, sharpness: 5.0)
    }

    // William heartbeat and breath-like pressure during resistance.
    if t >= 40.5 && t <= 49.3 {
        let beat = t.truncatingRemainder(dividingBy: 0.72)
        if beat < 0.09 {
            v += tone(t, 52) * (1.0 - beat / 0.09) * 0.145
        }
        let breath = env(t, 41.0, 49.0, fade: 0.5) * (0.5 + 0.5 * sin(2 * Double.pi * 0.85 * t))
        v += noise() * 0.010 * breath
    }

    // Foot shuffle / chair bump as William breaks away.
    for p in [48.9, 49.35, 50.0, 50.55, 51.2] {
        v += (noise() * 0.035 + tone(t, 120) * 0.030) * hit(t, p, length: 0.16, sharpness: 4.0)
    }

    // Restrained cinematic tail for the narrator beat.
    let tail = env(t, 49.0, 55.0, fade: 1.1)
    v += tone(t, 210) * 0.010 * tail
    v += tone(t, 315) * 0.006 * tail
    v += tone(t, 420) * 0.010 * env(t, 51.5, 55.0, fade: 0.8)

    let clipped = max(-0.96, min(0.96, v))
    samples.append(Int16(clipped * 32767))
}

var data = Data()
func appendString(_ s: String) { data.append(s.data(using: .ascii)!) }
func appendUInt32(_ v: UInt32) {
    var le = v.littleEndian
    data.append(Data(bytes: &le, count: 4))
}
func appendUInt16(_ v: UInt16) {
    var le = v.littleEndian
    data.append(Data(bytes: &le, count: 2))
}

let dataSize = UInt32(samples.count * MemoryLayout<Int16>.size)
appendString("RIFF")
appendUInt32(36 + dataSize)
appendString("WAVE")
appendString("fmt ")
appendUInt32(16)
appendUInt16(1)
appendUInt16(1)
appendUInt32(UInt32(sampleRate))
appendUInt32(UInt32(sampleRate * 2))
appendUInt16(2)
appendUInt16(16)
appendString("data")
appendUInt32(dataSize)

for sample in samples {
    var le = sample.littleEndian
    data.append(Data(bytes: &le, count: 2))
}

try data.write(to: outURL)
print("Wrote \(outURL.path)")
print("Duration: \(duration) seconds")
