import Foundation

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let outURL = root.appendingPathComponent("production_audio/full_short_temp_mix/subject_awake_full_short_temp_soundscape.wav")
try? FileManager.default.removeItem(at: outURL)

let sampleRate = 44_100
let duration = 340.0
let totalSamples = Int(duration * Double(sampleRate))

var seed: UInt64 = 0xA51CE5EED
func noise() -> Double {
    seed = 2862933555777941757 &* seed &+ 3037000493
    let value = Double((seed >> 33) & 0xffff) / 65535.0
    return value * 2.0 - 1.0
}

func tone(_ t: Double, _ freq: Double) -> Double {
    sin(2.0 * Double.pi * freq * t)
}

func env(_ t: Double, _ start: Double, _ end: Double, fade: Double = 0.5) -> Double {
    if t < start || t > end { return 0 }
    let a = min(1.0, max(0.0, (t - start) / fade))
    let b = min(1.0, max(0.0, (end - t) / fade))
    return min(a, b)
}

func hit(_ t: Double, _ start: Double, length: Double, sharpness: Double = 6.0) -> Double {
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

func clockTick(_ t: Double, until: Double, volume: Double) -> Double {
    guard t < until else { return 0 }
    let tick = t.truncatingRemainder(dividingBy: 1.0)
    if tick < 0.018 {
        return (1.0 - tick / 0.018) * volume * (tone(t, 1250) + noise() * 0.28)
    }
    return 0
}

func footsteps(_ t: Double, start: Double, end: Double, interval: Double, volume: Double, low: Double = 115) -> Double {
    guard t >= start && t <= end else { return 0 }
    let beat = (t - start).truncatingRemainder(dividingBy: interval)
    if beat < 0.10 {
        return hit(t, t - beat, length: 0.10, sharpness: 4.5) * volume * (tone(t, low) + noise() * 0.55)
    }
    return 0
}

var samples: [Int16] = []
samples.reserveCapacity(totalSamples)

for i in 0..<totalSamples {
    let t = Double(i) / Double(sampleRate)
    var v = 0.0

    // Scene 1-2: classroom normalcy, then freeze pulse.
    let classroom = env(t, 0, 30, fade: 1.2)
    v += noise() * 0.012 * classroom
    v += tone(t, 62) * 0.012 * classroom
    v += tone(t, 230) * 0.0025 * classroom
    v += clockTick(t, until: 16, volume: 0.10)
    for p in [5.5, 9.4, 13.0, 22.0, 36.9] {
        v += noise() * 0.045 * hit(t, p, length: 0.12, sharpness: 5.0)
    }
    v += chirp(t, start: 30, length: 5.0, from: 90, to: 430) * 0.070
    let classroomPulse = env(t, 30, 55, fade: 2.0)
    v += tone(t, 72) * 0.068 * classroomPulse * (0.7 + 0.3 * sin(2 * Double.pi * 1.1 * t))
    v += tone(t, 144) * 0.025 * classroomPulse
    v += noise() * 0.014 * classroomPulse
    if t >= 41 && t <= 51 {
        let beat = t.truncatingRemainder(dividingBy: 0.72)
        if beat < 0.09 { v += tone(t, 52) * (1 - beat / 0.09) * 0.11 }
    }

    // Scene 3-4: frozen hallway and agents.
    let hallway = env(t, 55, 105, fade: 2.0)
    v += tone(t, 58) * 0.018 * hallway
    v += tone(t, 880) * 0.006 * hallway * (0.5 + 0.5 * sin(2 * Double.pi * 0.23 * t))
    v += noise() * 0.006 * hallway
    v += chirp(t, start: 78, length: 0.8, from: 1200, to: 450) * 0.045 // intercom crackle
    v += noise() * env(t, 79.0, 82.0, fade: 0.15) * 0.030
    for p in [92.0, 93.2, 98.0, 100.8] {
        v += noise() * 0.060 * hit(t, p, length: 0.15, sharpness: 4.0)
        v += tone(t, 120) * 0.035 * hit(t, p, length: 0.12, sharpness: 4.0)
    }
    v += footsteps(t, start: 96, end: 105, interval: 0.46, volume: 0.060, low: 95)

    // Scene 5: cafeteria escape.
    let cafeteria = env(t, 105, 145, fade: 1.0)
    v += noise() * 0.010 * cafeteria
    v += tone(t, 190) * 0.006 * cafeteria
    v += footsteps(t, start: 105, end: 119, interval: 0.36, volume: 0.055, low: 130)
    v += footsteps(t, start: 129, end: 145, interval: 0.31, volume: 0.070, low: 135)
    v += chirp(t, start: 124, length: 1.2, from: 70, to: 220) * 0.050
    v += noise() * 0.16 * hit(t, 134.3, length: 0.55, sharpness: 3.0)
    v += tone(t, 510) * 0.080 * hit(t, 134.3, length: 0.35, sharpness: 5.0)
    v += tone(t, 80) * 0.070 * hit(t, 142.8, length: 0.30, sharpness: 5.0)

    // Scene 6: gym and catwalk chase.
    let gym = env(t, 145, 195, fade: 1.5)
    v += tone(t, 96) * 0.010 * gym
    v += noise() * 0.007 * gym
    v += footsteps(t, start: 152, end: 193, interval: 0.28, volume: 0.065, low: 150)
    for p in stride(from: 158.0, through: 188.0, by: 4.0) {
        v += tone(t, 720) * 0.035 * hit(t, p, length: 0.09, sharpness: 5.5)
    }
    for p in [169, 174.5, 180.0, 185.0] {
        v += noise() * 0.070 * hit(t, p, length: 0.25, sharpness: 3.5)
        v += tone(t, 260) * 0.035 * hit(t, p, length: 0.20, sharpness: 4.5)
    }
    v += chirp(t, start: 181.5, length: 1.8, from: 120, to: 640) * 0.080
    v += chirp(t, start: 186.5, length: 0.75, from: 740, to: 160) * 0.090

    // Scene 7-10: science wing, lab reveal, fight, final pull.
    let machine = env(t, 195, 325, fade: 4.0)
    v += tone(t, 48) * 0.045 * machine
    v += tone(t, 96) * 0.030 * machine * (0.6 + 0.4 * sin(2 * Double.pi * 0.47 * t))
    v += tone(t, 380 + 30 * sin(2 * Double.pi * 0.13 * t)) * 0.010 * machine
    v += noise() * 0.010 * machine
    v += footsteps(t, start: 195, end: 215, interval: 0.34, volume: 0.050, low: 130)
    v += chirp(t, start: 215, length: 5.0, from: 180, to: 720) * 0.055
    v += noise() * env(t, 235, 241, fade: 0.2) * 0.025 // monitor/static arrival
    for p in [260.0, 271.0, 276.0, 288.0] {
        v += noise() * 0.100 * hit(t, p, length: 0.35, sharpness: 3.4)
        v += tone(t, 640) * 0.045 * hit(t, p + 0.05, length: 0.15, sharpness: 5.0)
    }
    let finalPulse = env(t, 295, 325, fade: 2.0)
    v += tone(t, 42) * 0.080 * finalPulse
    v += tone(t, 180) * 0.040 * finalPulse * (0.5 + 0.5 * sin(2 * Double.pi * 2.5 * t))
    v += chirp(t, start: 321.0, length: 3.5, from: 900, to: 38) * 0.150
    v += noise() * 0.110 * hit(t, 323.0, length: 1.8, sharpness: 2.0)

    // Scene 11: school wakes and note.
    let wake = env(t, 325, 340, fade: 0.7)
    v += noise() * 0.014 * wake
    for p in [326.0, 327.2, 328.8, 331.0] {
        v += noise() * 0.055 * hit(t, p, length: 0.30, sharpness: 3.5)
    }
    v += tone(t, 150) * 0.070 * hit(t, 328.2, length: 0.42, sharpness: 4.0) // basketball/locker thump
    v += noise() * 0.030 * hit(t, 337.1, length: 0.24, sharpness: 4.0) // paper note
    v += tone(t, 420) * 0.025 * env(t, 337.8, 340.0, fade: 0.5)

    // Gentle musical tension bed, kept low so future dialogue can sit above it.
    let music = env(t, 18, 323, fade: 7.0)
    v += tone(t, 110) * 0.006 * music
    v += tone(t, 165) * 0.004 * music * (0.5 + 0.5 * sin(2 * Double.pi * 0.05 * t))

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
