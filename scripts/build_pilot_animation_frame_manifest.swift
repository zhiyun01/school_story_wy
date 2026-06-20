import Foundation

struct Shot {
    let id: String
    let start: Int
    let end: Int
    let description: String
    let camera: String
    let background: String
}

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let mouthURL = root.appendingPathComponent("pilot_scene/lipsync/pilot_frame_mouth_map.csv")
let outURL = root.appendingPathComponent("pilot_scene/frames/pilot_animation_frame_manifest.csv")
let summaryURL = root.appendingPathComponent("pilot_scene/frames/pilot_animation_manifest_summary.md")

try FileManager.default.createDirectory(
    at: root.appendingPathComponent("pilot_scene/frames"),
    withIntermediateDirectories: true
)

let shots: [Shot] = [
    Shot(id: "P01", start: 0, end: 99, description: "Wide classroom. Mr. Reyes teaches. Students work normally.", camera: "wide_slow_push", background: "pilot_scene/assets/backgrounds/classroom_front_plate.png"),
    Shot(id: "P02", start: 100, end: 199, description: "Medium William at desk, doodling, then noticing silence.", camera: "medium_william_push", background: "pilot_scene/assets/backgrounds/classroom_front_plate.png"),
    Shot(id: "P03", start: 200, end: 319, description: "Jordan jokes; Maya notices silence too.", camera: "student_two_shot", background: "pilot_scene/assets/backgrounds/classroom_front_plate.png"),
    Shot(id: "P04", start: 320, end: 419, description: "Clock and air conditioner stop. Mr. Reyes pauses.", camera: "insert_to_teacher", background: "pilot_scene/assets/backgrounds/classroom_front_plate.png"),
    Shot(id: "P05", start: 420, end: 539, description: "Mr. Reyes freezes. William calls to him.", camera: "teacher_freeze_hold", background: "pilot_scene/assets/backgrounds/classroom_front_plate.png"),
    Shot(id: "P06", start: 540, end: 679, description: "Blue glow appears and wave enters classroom.", camera: "wide_pulse_creep", background: "pilot_scene/assets/backgrounds/classroom_front_plate.png"),
    Shot(id: "P07", start: 680, end: 819, description: "Jordan freezes; pencil drops; Maya warns William.", camera: "student_freeze_action", background: "pilot_scene/assets/backgrounds/classroom_front_plate.png"),
    Shot(id: "P08", start: 820, end: 959, description: "Blue pulse passes over William. He stiffens and fights numbness.", camera: "william_close_pulse", background: "pilot_scene/assets/backgrounds/classroom_front_plate.png"),
    Shot(id: "P09", start: 960, end: 1099, description: "William breaks free and runs toward the door.", camera: "wide_to_door_escape", background: "pilot_scene/assets/backgrounds/classroom_front_plate.png")
]

func parseCSVLine(_ line: String) -> [String] {
    var fields: [String] = []
    var current = ""
    var inQuotes = false
    var i = line.startIndex
    while i < line.endIndex {
        let char = line[i]
        if char == "\"" {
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

let raw = try String(contentsOf: mouthURL, encoding: .utf8)
let rows = raw.split(separator: "\n").dropFirst().map { parseCSVLine(String($0)) }

func shotForFrame(_ frame: Int) -> Shot {
    shots.first { frame >= $0.start && frame <= $0.end } ?? shots.last!
}

func progress(_ frame: Int, in shot: Shot) -> Double {
    let span = max(1, shot.end - shot.start)
    return Double(frame - shot.start) / Double(span)
}

func poseWilliam(frame: Int) -> String {
    switch frame {
    case 0..<120: return "sitting_writing"
    case 120..<220: return "sitting_looks_up_confused"
    case 220..<420: return "seated_worried_listening"
    case 420..<540: return "half_standing_calls_teacher"
    case 540..<680: return "standing_watching_blue_glow"
    case 680..<820: return "standing_alarm_turn_to_maya"
    case 820..<900: return "bracing_against_pulse"
    case 900..<960: return "stiffened_fighting_numbness"
    case 960..<1030: return "recovering_from_pulse"
    default: return "running_toward_classroom_door"
    }
}

func poseMrReyes(frame: Int) -> String {
    switch frame {
    case 0..<320: return "teaching_with_marker"
    case 320..<420: return "pausing_mid_lesson"
    default: return "frozen_marker_raised"
    }
}

func poseJordan(frame: Int) -> String {
    switch frame {
    case 0..<200: return "seated_normal"
    case 200..<320: return "joking_then_uncertain"
    case 320..<680: return "worried_reaching_for_pencil"
    default: return "frozen_reaching_for_dropped_pencil"
    }
}

func poseMaya(frame: Int) -> String {
    switch frame {
    case 0..<200: return "seated_normal"
    case 200..<540: return "concerned_turning_to_william"
    case 540..<760: return "watching_blue_pulse"
    case 760..<800: return "warning_william_hand_raised"
    default: return "frozen_mid_warning"
    }
}

func bluePulseAlpha(frame: Int) -> Double {
    if frame < 540 { return 0.0 }
    if frame <= 679 { return Double(frame - 540) / 139.0 * 0.35 }
    if frame <= 819 { return 0.35 + Double(frame - 680) / 139.0 * 0.25 }
    if frame <= 959 {
        let wave = 0.5 + 0.5 * sin(Double(frame) / 10.0)
        return 0.60 + wave * 0.25
    }
    return max(0.12, 0.50 - Double(frame - 960) / 139.0 * 0.38)
}

func cameraScale(frame: Int, shot: Shot) -> Double {
    let t = progress(frame, in: shot)
    switch shot.camera {
    case "wide_slow_push": return 1.00 + t * 0.03
    case "medium_william_push": return 1.08 + t * 0.04
    case "student_two_shot": return 1.05 + t * 0.02
    case "insert_to_teacher": return 1.12 + t * 0.03
    case "teacher_freeze_hold": return 1.10
    case "wide_pulse_creep": return 1.02 + t * 0.02
    case "student_freeze_action": return 1.08 + t * 0.03
    case "william_close_pulse": return 1.16 + t * 0.05
    case "wide_to_door_escape": return 1.06 + t * 0.03
    default: return 1.0
    }
}

func cameraX(frame: Int, shot: Shot) -> Double {
    let t = progress(frame, in: shot)
    switch shot.camera {
    case "medium_william_push": return -0.06 + t * 0.02
    case "student_two_shot": return 0.03
    case "insert_to_teacher": return 0.06
    case "student_freeze_action": return 0.04 - t * 0.02
    case "william_close_pulse": return -0.05
    case "wide_to_door_escape": return -0.03 + t * 0.08
    default: return 0.0
    }
}

func cameraY(frame: Int, shot: Shot) -> Double {
    let t = progress(frame, in: shot)
    switch shot.camera {
    case "william_close_pulse": return 0.02 - t * 0.02
    default: return 0.0
    }
}

func fxNote(frame: Int) -> String {
    switch frame {
    case 0..<300: return "normal_classroom_ambience"
    case 300..<420: return "ambience_drops_clock_tick_prominent"
    case 420..<540: return "silence_teacher_freeze"
    case 540..<680: return "blue_glow_entering_room"
    case 680..<760: return "pencil_drop_and_freeze_wave"
    case 760..<820: return "maya_warning_then_freeze"
    case 820..<960: return "heartbeat_electric_ring_pulse_over_william"
    default: return "ambience_nearly_silent_william_recovers"
    }
}

var output = "frame,timecode,shot_id,shot_description,background,camera,camera_scale,camera_x,camera_y,blue_pulse_alpha,william_pose,william_mouth,mr_reyes_pose,mr_reyes_mouth,jordan_pose,jordan_mouth,maya_pose,maya_mouth,narrator_mouth,active_lines,fx_note\n"

for row in rows {
    guard row.count >= 8, let frame = Int(row[0]) else { continue }
    let shot = shotForFrame(frame)
    let seconds = Double(frame) / 20.0
    let timecode = String(format: "%02d:%05.2f", Int(seconds) / 60, seconds.truncatingRemainder(dividingBy: 60))
    let fields = [
        String(frame),
        timecode,
        shot.id,
        "\"\(shot.description)\"",
        shot.background,
        shot.camera,
        String(format: "%.3f", cameraScale(frame: frame, shot: shot)),
        String(format: "%.3f", cameraX(frame: frame, shot: shot)),
        String(format: "%.3f", cameraY(frame: frame, shot: shot)),
        String(format: "%.3f", bluePulseAlpha(frame: frame)),
        poseWilliam(frame: frame),
        row[2],
        poseMrReyes(frame: frame),
        row[3],
        poseJordan(frame: frame),
        row[4],
        poseMaya(frame: frame),
        row[5],
        row[6],
        "\"\(row[7])\"",
        fxNote(frame: frame)
    ]
    output += fields.joined(separator: ",") + "\n"
}

try output.write(to: outURL, atomically: true, encoding: .utf8)

var summary = "# Pilot Animation Frame Manifest Summary\n\n"
summary += "Output: `pilot_animation_frame_manifest.csv`\n\n"
summary += "- Total frames: 1100\n"
summary += "- Frame rate: 20 fps\n"
summary += "- Duration: 55 seconds\n"
summary += "- Background: `pilot_scene/assets/backgrounds/classroom_front_plate.png`\n"
summary += "- Mouth source: `pilot_scene/lipsync/pilot_frame_mouth_map.csv`\n\n"
summary += "## Shots\n\n"
for shot in shots {
    summary += "- `\(shot.id)` frames \(shot.start)-\(shot.end): \(shot.description)\n"
}
summary += "\n## Columns\n\n"
summary += "Each frame row defines shot, camera, character poses, mouth shapes, blue pulse opacity, active dialogue lines, and sound/effects note. This is the primary instruction sheet for generating or drawing final pilot animation frames.\n"

try summary.write(to: summaryURL, atomically: true, encoding: .utf8)
print("Wrote \(outURL.path)")
print("Wrote \(summaryURL.path)")
