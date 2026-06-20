import Foundation

struct ExposureRow {
    let lineID: String
    let character: String
    let startFrame: Int
    let endFrame: Int
    let phrase: String
    let sequence: [String]
    let notes: String
}

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let inputURL = root.appendingPathComponent("pilot_scene/lipsync/pilot_lipsync_exposure.csv")
let outputURL = root.appendingPathComponent("pilot_scene/lipsync/pilot_frame_mouth_map.csv")
let summaryURL = root.appendingPathComponent("pilot_scene/lipsync/pilot_lipsync_summary.md")

let totalFrames = 1100
let characters = ["William", "Mr. Reyes", "Jordan", "Maya", "Narrator"]

func parseCSVLine(_ line: String) -> [String] {
    var fields: [String] = []
    var current = ""
    var inQuotes = false
    var i = line.startIndex
    while i < line.endIndex {
        let char = line[i]
        if char == "\"" {
            let next = line.index(after: i)
            if inQuotes && next < line.endIndex && line[next] == "\"" {
                current.append("\"")
                i = line.index(after: next)
                continue
            }
            inQuotes.toggle()
        } else if char == "," && !inQuotes {
            fields.append(current)
            current = ""
        } else {
            current.append(char)
        }
        i = line.index(after: i)
    }
    fields.append(current)
    return fields
}

let raw = try String(contentsOf: inputURL, encoding: .utf8)
let lines = raw.split(separator: "\n", omittingEmptySubsequences: true).map(String.init)
let rows: [ExposureRow] = lines.dropFirst().compactMap { line in
    let fields = parseCSVLine(line)
    guard fields.count >= 7,
          let start = Int(fields[2]),
          let end = Int(fields[3]) else {
        return nil
    }
    return ExposureRow(
        lineID: fields[0],
        character: fields[1],
        startFrame: start,
        endFrame: end,
        phrase: fields[4],
        sequence: fields[5].split(separator: " ").map(String.init),
        notes: fields[6]
    )
}

var frameMap = Array(
    repeating: Dictionary(uniqueKeysWithValues: characters.map { ($0, "REST") }),
    count: totalFrames
)
var activeLineMap = Array(
    repeating: Dictionary(uniqueKeysWithValues: characters.map { ($0, "") }),
    count: totalFrames
)

for row in rows {
    guard !row.sequence.isEmpty else { continue }
    let safeStart = max(0, min(totalFrames - 1, row.startFrame))
    let safeEnd = max(0, min(totalFrames - 1, row.endFrame))
    guard safeStart <= safeEnd else { continue }
    let span = safeEnd - safeStart + 1
    for frame in safeStart...safeEnd {
        let progress = frame - safeStart
        let index = min(row.sequence.count - 1, progress * row.sequence.count / span)
        frameMap[frame][row.character] = row.sequence[index]
        activeLineMap[frame][row.character] = row.lineID
    }
}

var csv = "frame,timecode,william,mr_reyes,jordan,maya,narrator,active_lines\n"
for frame in 0..<totalFrames {
    let seconds = Double(frame) / 20.0
    let timecode = String(format: "%02d:%05.2f", Int(seconds) / 60, seconds.truncatingRemainder(dividingBy: 60))
    let active = characters.compactMap { character in
        activeLineMap[frame][character].flatMap { $0.isEmpty ? nil : "\(character):\($0)" }
    }
    let rowFields = [
        String(frame),
        timecode,
        frameMap[frame]["William"] ?? "REST",
        frameMap[frame]["Mr. Reyes"] ?? "REST",
        frameMap[frame]["Jordan"] ?? "REST",
        frameMap[frame]["Maya"] ?? "REST",
        frameMap[frame]["Narrator"] ?? "REST",
        active.joined(separator: "|")
    ]
    csv += rowFields.joined(separator: ",") + "\n"
}
try csv.write(to: outputURL, atomically: true, encoding: .utf8)

var counts: [String: [String: Int]] = [:]
for character in characters {
    counts[character] = [:]
}
for frame in 0..<totalFrames {
    for character in characters {
        let mouth = frameMap[frame][character] ?? "REST"
        counts[character, default: [:]][mouth, default: 0] += 1
    }
}

var summary = "# Pilot Lip-Sync Frame Map Summary\n\n"
summary += "Source: `pilot_lipsync_exposure.csv`\n\n"
summary += "Output: `pilot_frame_mouth_map.csv`\n\n"
summary += "- Frame rate: 20 fps\n"
summary += "- Total frames: \(totalFrames)\n"
summary += "- Duration: 55 seconds\n\n"
summary += "## Mouth Counts By Character\n\n"
for character in characters {
    summary += "### \(character)\n\n"
    let sorted = (counts[character] ?? [:]).sorted { $0.key < $1.key }
    for (mouth, count) in sorted {
        summary += "- `\(mouth)`: \(count) frames\n"
    }
    summary += "\n"
}
summary += "## Usage\n\n"
summary += "Use `pilot_frame_mouth_map.csv` as the frame-by-frame mouth target for the classroom pilot. Each row gives the mouth shape each visible speaking character should use at that frame. Non-speaking characters remain at `REST` unless acting requires a gasp or expression change.\n"

try summary.write(to: summaryURL, atomically: true, encoding: .utf8)

print("Wrote \(outputURL.path)")
print("Wrote \(summaryURL.path)")
