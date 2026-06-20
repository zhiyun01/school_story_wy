import Foundation

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let outURL = root.appendingPathComponent("pilot_scene/audio/temp_sfx.wav")
try? FileManager.default.removeItem(at: outURL)

let sampleRate = 44_100
let duration = 55.0
let totalSamples = Int(duration * Double(sampleRate))

func envelope(_ t: Double, start: Double, end: Double, fade: Double = 0.1) -> Double {
    if t < start || t > end { return 0 }
    let fadeIn = min(1, (t - start) / fade)
    let fadeOut = min(1, (end - t) / fade)
    return max(0, min(fadeIn, fadeOut))
}

func tone(_ t: Double, freq: Double) -> Double {
    sin(2 * Double.pi * freq * t)
}

var samples = [Int16]()
samples.reserveCapacity(totalSamples)

var noise: UInt64 = 0x12345678
func whiteNoise() -> Double {
    noise = 2862933555777941757 &* noise &+ 3037000493
    let value = Double((noise >> 33) & 0xffff) / 65535.0
    return value * 2 - 1
}

for i in 0..<totalSamples {
    let t = Double(i) / Double(sampleRate)
    var v = 0.0

    // Normal classroom room tone before the freeze.
    v += whiteNoise() * 0.018 * envelope(t, start: 0.0, end: 16.0, fade: 0.8)
    v += tone(t, freq: 94) * 0.018 * envelope(t, start: 0.0, end: 16.0, fade: 0.8)

    // Clock ticks before silence.
    if t < 16.0 {
        let tickPosition = t.truncatingRemainder(dividingBy: 1.0)
        if tickPosition < 0.018 {
            v += (1.0 - tickPosition / 0.018) * 0.20
        }
    }

    // Air conditioner cuts out.
    v += tone(t, freq: 58) * 0.025 * envelope(t, start: 0.0, end: 14.8, fade: 0.4)

    // Blue pulse grows after the room goes wrong.
    let pulseEnv = envelope(t, start: 27.0, end: 50.0, fade: 2.0)
    let pulse = 0.65 + 0.35 * sin(2 * Double.pi * 1.2 * t)
    v += tone(t, freq: 70) * 0.08 * pulseEnv * pulse
    v += tone(t, freq: 140) * 0.035 * pulseEnv

    // Pencil drop.
    let clack = envelope(t, start: 36.9, end: 37.18, fade: 0.02)
    v += whiteNoise() * 0.20 * clack
    v += tone(t, freq: 680) * 0.13 * clack

    // William's muffled heartbeat during the pulse.
    if t >= 41.0 && t <= 48.5 {
        let beat = t.truncatingRemainder(dividingBy: 0.72)
        if beat < 0.08 {
            v += tone(t, freq: 52) * (1 - beat / 0.08) * 0.18
        }
    }

    // Final eerie ring.
    v += tone(t, freq: 420) * 0.025 * envelope(t, start: 48.0, end: 55.0, fade: 1.2)

    let clipped = max(-1.0, min(1.0, v))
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

let subchunk2Size = UInt32(samples.count * MemoryLayout<Int16>.size)
appendString("RIFF")
appendUInt32(36 + subchunk2Size)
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
appendUInt32(subchunk2Size)

for sample in samples {
    var le = sample.littleEndian
    data.append(Data(bytes: &le, count: 2))
}

try data.write(to: outURL)
print("Wrote \(outURL.path)")
