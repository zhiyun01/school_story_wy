import AppKit
import Foundation

struct Shot {
    let scene: Int
    let sceneTitle: String
    let location: String
    let description: String
    let frames: Int
    let characters: String
    let audio: String
    let asset: String
    let priority: String
}

let fps = 20
let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let outDir = root.appendingPathComponent("production_timeline")
try FileManager.default.createDirectory(at: outDir, withIntermediateDirectories: true)

let sceneAssets = [
    1: "pilot_scene/final_keyframes/P01_normal_classroom_tables_fixed.png",
    2: "pilot_scene/final_keyframes/P06_blue_pulse_enters_orientation_fixed.png",
    3: "production_assets/backgrounds/school_hallway_plate.png",
    4: "scenes/scene_02_hallway_agents.png",
    5: "production_assets/backgrounds/cafeteria_plate.png",
    6: "production_assets/backgrounds/gym_stage_plate.png",
    7: "production_assets/backgrounds/science_wing_plate.png",
    8: "production_assets/backgrounds/transformed_lab_plate.png",
    9: "production_assets/backgrounds/transformed_lab_plate.png",
    10: "production_assets/backgrounds/transformed_lab_plate.png",
    11: "production_assets/backgrounds/locker_ending_plate.png"
]

let shots: [Shot] = [
    Shot(scene: 1, sceneTitle: "Science Class Goes Quiet", location: "Science classroom", description: "Wide classroom establishing shot, students working, Mr. Reyes at board.", frames: 80, characters: "William; Mr. Reyes; Jordan; Maya; students", audio: "Classroom chatter; pencils; AC hum; marker squeak", asset: sceneAssets[1]!, priority: "Normal school rhythm and clear geography"),
    Shot(scene: 1, sceneTitle: "Science Class Goes Quiet", location: "Science classroom", description: "Medium William at desk, doodling, then looking up.", frames: 80, characters: "William; students", audio: "Pencil writing; room tone begins thinning", asset: "pilot_scene/final_keyframes/P02_william_notices_silence_orientation_fixed.png", priority: "William acting and eye movement"),
    Shot(scene: 1, sceneTitle: "Science Class Goes Quiet", location: "Science classroom", description: "Mr. Reyes speaking at board.", frames: 80, characters: "Mr. Reyes; William", audio: "Mr. Reyes dialogue; marker on board", asset: "pilot_scene/final_keyframes/P04_reyes_pauses_orientation_fixed.png", priority: "Natural teacher performance"),
    Shot(scene: 1, sceneTitle: "Science Class Goes Quiet", location: "Science classroom", description: "Close-up clock ticking, then stopping.", frames: 60, characters: "Clock insert", audio: "Clock tick grows loud; tick stops", asset: sceneAssets[1]!, priority: "Suspense insert"),
    Shot(scene: 1, sceneTitle: "Science Class Goes Quiet", location: "Science classroom", description: "William notices the silence.", frames: 80, characters: "William", audio: "William: Did anyone else hear that?", asset: "pilot_scene/final_keyframes/P02_william_notices_silence_orientation_fixed.png", priority: "Dialogue lip-sync"),
    Shot(scene: 1, sceneTitle: "Science Class Goes Quiet", location: "Science classroom", description: "Jordan jokes, Maya reacts.", frames: 100, characters: "Jordan; Maya; William", audio: "Jordan joke; Maya concern", asset: "pilot_scene/final_keyframes/P03_jordan_maya_react_orientation_fixed.png", priority: "Character dialogue timing"),
    Shot(scene: 1, sceneTitle: "Science Class Goes Quiet", location: "Science classroom", description: "Mr. Reyes freezes mid-sentence.", frames: 80, characters: "Mr. Reyes; William", audio: "AC cuts; silence; faint ring", asset: "pilot_scene/final_keyframes/P05_reyes_frozen_william_calls_orientation_fixed.png", priority: "Freeze acting beat"),
    Shot(scene: 1, sceneTitle: "Science Class Goes Quiet", location: "Science classroom", description: "Blue glow appears on classroom wall.", frames: 40, characters: "William; classroom", audio: "Low electric hum begins", asset: "pilot_scene/final_keyframes/P06_blue_pulse_enters_orientation_fixed.png", priority: "Lighting transition"),

    Shot(scene: 2, sceneTitle: "Blue Pulse Freezes Classroom", location: "Science classroom", description: "Blue pulse enters classroom.", frames: 60, characters: "William; students", audio: "Pulse whoosh; electric shimmer", asset: sceneAssets[2]!, priority: "Pulse animation"),
    Shot(scene: 2, sceneTitle: "Blue Pulse Freezes Classroom", location: "Science classroom", description: "Jordan freezes, pencil drops.", frames: 80, characters: "Jordan; William", audio: "Pencil clack; Jordan fear", asset: "pilot_scene/final_keyframes/P07_jordan_maya_freeze_orientation_fixed.png", priority: "Pencil drop and hand lock"),
    Shot(scene: 2, sceneTitle: "Blue Pulse Freezes Classroom", location: "Science classroom", description: "Maya tells William to move, then freezes.", frames: 100, characters: "Maya; William", audio: "Maya: William, move!", asset: "pilot_scene/final_keyframes/P07_jordan_maya_freeze_orientation_fixed.png", priority: "Urgent lip-sync and freeze pose"),
    Shot(scene: 2, sceneTitle: "Blue Pulse Freezes Classroom", location: "Science classroom", description: "Students freeze one by one.", frames: 80, characters: "Students; William", audio: "Layered freeze ticks; room drops away", asset: sceneAssets[2]!, priority: "Staggered held poses"),
    Shot(scene: 2, sceneTitle: "Blue Pulse Freezes Classroom", location: "Science classroom", description: "Pulse passes over William.", frames: 80, characters: "William", audio: "Muffled heartbeat; electric ring", asset: "pilot_scene/final_keyframes/P08_william_resists_pulse_orientation_fixed.png", priority: "William resistance acting"),
    Shot(scene: 2, sceneTitle: "Blue Pulse Freezes Classroom", location: "Science classroom", description: "William fights the numbness.", frames: 60, characters: "William", audio: "Heartbeat; breath pressure", asset: "pilot_scene/final_keyframes/P08_william_resists_pulse_orientation_fixed.png", priority: "Hand/finger animation"),
    Shot(scene: 2, sceneTitle: "Blue Pulse Freezes Classroom", location: "Science classroom", description: "William realizes he can move.", frames: 40, characters: "William; frozen class", audio: "William panic; narrator setup", asset: "pilot_scene/final_keyframes/P09_william_runs_to_door_orientation_fixed.png", priority: "Exit motivation"),

    Shot(scene: 3, sceneTitle: "Frozen Hallway", location: "School hallway", description: "William opens classroom door.", frames: 60, characters: "William", audio: "Door handle; hallway buzz", asset: sceneAssets[3]!, priority: "Door move and cautious step"),
    Shot(scene: 3, sceneTitle: "Frozen Hallway", location: "School hallway", description: "Hallway reveal, frozen students at lockers.", frames: 100, characters: "William; frozen students", audio: "Thin hallway silence; fluorescent buzz", asset: sceneAssets[3]!, priority: "Large reveal"),
    Shot(scene: 3, sceneTitle: "Frozen Hallway", location: "School hallway", description: "William waves at frozen student.", frames: 80, characters: "William; frozen student", audio: "William: Can you hear me?", asset: sceneAssets[3]!, priority: "Small acting test"),
    Shot(scene: 3, sceneTitle: "Frozen Hallway", location: "School hallway", description: "Papers hanging in air.", frames: 60, characters: "William; frozen hallway", audio: "Paper rustle frozen into silence", asset: sceneAssets[3]!, priority: "Suspense insert"),
    Shot(scene: 3, sceneTitle: "Frozen Hallway", location: "School hallway", description: "Intercom crackles.", frames: 60, characters: "Intercom", audio: "Static; Subject is awake", asset: sceneAssets[3]!, priority: "Audio-driven dread"),
    Shot(scene: 3, sceneTitle: "Frozen Hallway", location: "School hallway", description: "William hears Subject is awake.", frames: 80, characters: "William", audio: "William: Subject?", asset: sceneAssets[3]!, priority: "Reaction close-up"),
    Shot(scene: 3, sceneTitle: "Frozen Hallway", location: "Exterior/hallway windows", description: "Vans pull up outside.", frames: 60, characters: "Agents; William", audio: "Tires; van doors", asset: "scenes/scene_02_hallway_agents.png", priority: "Threat arrival"),

    Shot(scene: 4, sceneTitle: "Agents Enter", location: "Front hallway and office", description: "Van doors open.", frames: 80, characters: "Agents", audio: "Van doors sliding", asset: "scenes/scene_02_hallway_agents.png", priority: "Clean threat silhouette"),
    Shot(scene: 4, sceneTitle: "Agents Enter", location: "Front hallway and office", description: "Agents step out with silver cases.", frames: 80, characters: "Lead Agent; agents", audio: "Boots; case latches", asset: "scenes/scene_02_hallway_agents.png", priority: "Agent staging"),
    Shot(scene: 4, sceneTitle: "Agents Enter", location: "Front hallway and office", description: "Main school doors unlock.", frames: 60, characters: "School doors", audio: "Magnetic lock click", asset: sceneAssets[3]!, priority: "Mechanical insert"),
    Shot(scene: 4, sceneTitle: "Agents Enter", location: "Front hallway and office", description: "Lead Agent enters, scans hallway.", frames: 100, characters: "Lead Agent; agents", audio: "Confirm scan; scanner beep", asset: "scenes/scene_02_hallway_agents.png", priority: "Controlled menace"),
    Shot(scene: 4, sceneTitle: "Agents Enter", location: "Front office", description: "William hides behind office counter.", frames: 80, characters: "William; frozen secretary", audio: "William breath; radio click", asset: sceneAssets[3]!, priority: "Stealth"),
    Shot(scene: 4, sceneTitle: "Agents Enter", location: "Front office", description: "Lead Agent says William's name.", frames: 60, characters: "Lead Agent; William", audio: "Lead Agent: William", asset: "scenes/scene_02_hallway_agents.png", priority: "Tension pause"),
    Shot(scene: 4, sceneTitle: "Agents Enter", location: "Hallway", description: "William runs.", frames: 40, characters: "William; agents", audio: "Footsteps burst", asset: sceneAssets[3]!, priority: "Chase launch"),

    Shot(scene: 5, sceneTitle: "Cafeteria Escape", location: "Cafeteria", description: "William bursts into cafeteria.", frames: 80, characters: "William; frozen students", audio: "Door crash; cafeteria echo", asset: sceneAssets[5]!, priority: "Fast entrance"),
    Shot(scene: 5, sceneTitle: "Cafeteria Escape", location: "Cafeteria", description: "He drops behind lunch table.", frames: 80, characters: "William", audio: "Slide; breath", asset: sceneAssets[5]!, priority: "Body mechanics"),
    Shot(scene: 5, sceneTitle: "Cafeteria Escape", location: "Cafeteria", description: "Agents enter and split up.", frames: 100, characters: "Lead Agent; Agent 2; William", audio: "Agent radio; Spread out", asset: "scenes/scene_03_cafeteria_chase.png", priority: "Blocking clarity"),
    Shot(scene: 5, sceneTitle: "Cafeteria Escape", location: "Cafeteria", description: "William crawls between frozen students.", frames: 100, characters: "William; frozen students", audio: "Cloth scrape; quiet tray rattle", asset: sceneAssets[5]!, priority: "Stealth crawl"),
    Shot(scene: 5, sceneTitle: "Cafeteria Escape", location: "Cafeteria", description: "Blue pulse stiffens his hand.", frames: 100, characters: "William", audio: "Pulse; heartbeat", asset: "scenes/scene_03_cafeteria_chase.png", priority: "Hand resistance"),
    Shot(scene: 5, sceneTitle: "Cafeteria Escape", location: "Cafeteria", description: "He grabs lunch tray.", frames: 60, characters: "William", audio: "Fingers slide on tray", asset: sceneAssets[5]!, priority: "Action setup"),
    Shot(scene: 5, sceneTitle: "Cafeteria Escape", location: "Cafeteria", description: "Tray throw and crash.", frames: 100, characters: "William; agents", audio: "Metal tray crash; soda machine buzz", asset: "scenes/scene_03_cafeteria_chase.png", priority: "Action impact"),
    Shot(scene: 5, sceneTitle: "Cafeteria Escape", location: "Cafeteria", description: "Agents turn.", frames: 60, characters: "Agents", audio: "Boot pivot; radio click", asset: "scenes/scene_03_cafeteria_chase.png", priority: "Reaction snap"),
    Shot(scene: 5, sceneTitle: "Cafeteria Escape", location: "Cafeteria/kitchen", description: "William bolts for kitchen.", frames: 80, characters: "William", audio: "Running footsteps", asset: sceneAssets[5]!, priority: "Run cycle"),
    Shot(scene: 5, sceneTitle: "Cafeteria Escape", location: "Kitchen exit", description: "Metal shutter slams at exit.", frames: 40, characters: "William", audio: "Heavy metal clang", asset: sceneAssets[5]!, priority: "Abrupt stop"),

    Shot(scene: 6, sceneTitle: "Gym And Catwalk Chase", location: "Gym and backstage", description: "William enters frozen gym.", frames: 100, characters: "William; frozen players", audio: "Gym echo; shoes on floor", asset: sceneAssets[6]!, priority: "Scale shift"),
    Shot(scene: 6, sceneTitle: "Gym And Catwalk Chase", location: "Gym", description: "Frozen basketball player hangs mid-jump.", frames: 80, characters: "Frozen player; William", audio: "Distant ball echo motif", asset: sceneAssets[6]!, priority: "Iconic freeze image"),
    Shot(scene: 6, sceneTitle: "Gym And Catwalk Chase", location: "Gym", description: "William sprints across court.", frames: 120, characters: "William", audio: "Sneaker squeaks; breath", asset: sceneAssets[6]!, priority: "Run cycle"),
    Shot(scene: 6, sceneTitle: "Gym And Catwalk Chase", location: "Gym bleachers", description: "Agents enter bleachers.", frames: 100, characters: "Agents; William", audio: "Boots; Cut him off", asset: sceneAssets[6]!, priority: "Pursuit staging"),
    Shot(scene: 6, sceneTitle: "Gym And Catwalk Chase", location: "Stage", description: "William skids and slides under curtain.", frames: 100, characters: "William", audio: "Shoes slide; fabric rush", asset: sceneAssets[6]!, priority: "Slide action"),
    Shot(scene: 6, sceneTitle: "Gym And Catwalk Chase", location: "Backstage", description: "Backstage ladder reveal.", frames: 80, characters: "William", audio: "Rope creak; ladder rattle", asset: "scenes/scene_04_catwalk_escape.png", priority: "Escape route reveal"),
    Shot(scene: 6, sceneTitle: "Gym And Catwalk Chase", location: "Backstage ladder", description: "William climbs fast.", frames: 100, characters: "William", audio: "Fast climbing; breath", asset: "scenes/scene_04_catwalk_escape.png", priority: "Climb mechanics"),
    Shot(scene: 6, sceneTitle: "Gym And Catwalk Chase", location: "Backstage ladder", description: "Pulse hits, hand slips.", frames: 100, characters: "William", audio: "Pulse; metal scrape", asset: "scenes/scene_04_catwalk_escape.png", priority: "Height danger"),
    Shot(scene: 6, sceneTitle: "Gym And Catwalk Chase", location: "Backstage ladder", description: "Agent fires blue beam at ladder.", frames: 100, characters: "Lead Agent; William", audio: "Device charge; beam zap", asset: "scenes/scene_04_catwalk_escape.png", priority: "Sci-fi action"),
    Shot(scene: 6, sceneTitle: "Gym And Catwalk Chase", location: "Catwalk", description: "William pulls up onto catwalk and runs.", frames: 120, characters: "William", audio: "Metal footfalls; I don't want to be important", asset: "scenes/scene_04_catwalk_escape.png", priority: "Desperate escape"),

    Shot(scene: 7, sceneTitle: "Science Wing", location: "Upper hallway and science doors", description: "William runs down upper hallway.", frames: 80, characters: "William", audio: "Hard breathing; distant machine", asset: sceneAssets[7]!, priority: "Transition run"),
    Shot(scene: 7, sceneTitle: "Science Wing", location: "Science wing", description: "Science wing glows below.", frames: 80, characters: "William", audio: "Machine hum grows", asset: sceneAssets[7]!, priority: "Source reveal"),
    Shot(scene: 7, sceneTitle: "Science Wing", location: "Science wing", description: "Pulse stiffens his legs.", frames: 80, characters: "William", audio: "Pulse; body lock", asset: sceneAssets[7]!, priority: "Resistance beat"),
    Shot(scene: 7, sceneTitle: "Science Wing", location: "Science wing", description: "He braces against wall.", frames: 60, characters: "William", audio: "Hand slap on wall; Not now", asset: sceneAssets[7]!, priority: "Determination"),
    Shot(scene: 7, sceneTitle: "Science Wing", location: "Science wing doors", description: "He pushes through science wing doors.", frames: 100, characters: "William", audio: "Door push; machine swell", asset: sceneAssets[7]!, priority: "Threshold"),

    Shot(scene: 8, sceneTitle: "Lab Reveal", location: "Transformed science lab", description: "Lab doors open to glowing machine.", frames: 100, characters: "William; machine", audio: "Machine hum; door groan", asset: sceneAssets[8]!, priority: "Major reveal"),
    Shot(scene: 8, sceneTitle: "Lab Reveal", location: "Transformed science lab", description: "William steps in carefully.", frames: 80, characters: "William", audio: "Careful footsteps; low hum", asset: sceneAssets[8]!, priority: "Fearful curiosity"),
    Shot(scene: 8, sceneTitle: "Lab Reveal", location: "Transformed science lab", description: "Cable and machine reveal.", frames: 100, characters: "Machine; William", audio: "Cable spark; core spin", asset: sceneAssets[8]!, priority: "Production design detail"),
    Shot(scene: 8, sceneTitle: "Lab Reveal", location: "Transformed science lab", description: "Monitor flickers on.", frames: 80, characters: "Director monitor", audio: "Screen flicker", asset: "scenes/scene_05_lab_reveal.png", priority: "Director entrance setup"),
    Shot(scene: 8, sceneTitle: "Lab Reveal", location: "Transformed science lab", description: "Director appears.", frames: 100, characters: "Organization Director; William", audio: "Director: Hello, William", asset: "scenes/scene_05_lab_reveal.png", priority: "Unsettling calm"),
    Shot(scene: 8, sceneTitle: "Lab Reveal", location: "Transformed science lab", description: "Dialogue: Hello, William.", frames: 100, characters: "Organization Director; William", audio: "William: Who are you?", asset: "scenes/scene_05_lab_reveal.png", priority: "Dialogue close-ups"),
    Shot(scene: 8, sceneTitle: "Lab Reveal", location: "Transformed science lab", description: "William asks why everyone is frozen.", frames: 100, characters: "William; Director", audio: "Why is everyone frozen?", asset: sceneAssets[8]!, priority: "Emotional question"),
    Shot(scene: 8, sceneTitle: "Lab Reveal", location: "Transformed science lab", description: "Director explains the test.", frames: 140, characters: "Organization Director; William", audio: "Paused, not frozen; rare and useful", asset: "scenes/scene_05_lab_reveal.png", priority: "Villain exposition with restraint"),
    Shot(scene: 8, sceneTitle: "Lab Reveal", location: "Transformed science lab", description: "Lab doors slam shut.", frames: 100, characters: "William; machine", audio: "Doors slam; locks engage", asset: sceneAssets[8]!, priority: "Trap reveal"),

    Shot(scene: 9, sceneTitle: "Lab Fight", location: "Transformed science lab", description: "Agents enter side door.", frames: 80, characters: "Agents; William", audio: "Boots; side door", asset: sceneAssets[8]!, priority: "Threat closes in"),
    Shot(scene: 9, sceneTitle: "Lab Fight", location: "Transformed science lab", description: "William spots cables.", frames: 80, characters: "William; cables", audio: "Machine pitch rising", asset: sceneAssets[8]!, priority: "Problem solving"),
    Shot(scene: 9, sceneTitle: "Lab Fight", location: "Transformed science lab", description: "Agent orders him away from core.", frames: 80, characters: "Lead Agent; William", audio: "Step away from the core", asset: sceneAssets[8]!, priority: "Dialogue pressure"),
    Shot(scene: 9, sceneTitle: "Lab Fight", location: "Transformed science lab", description: "William throws stool.", frames: 100, characters: "William; agents", audio: "Stool throw", asset: sceneAssets[8]!, priority: "Action arc"),
    Shot(scene: 9, sceneTitle: "Lab Fight", location: "Transformed science lab", description: "Glass breaks, agents flinch.", frames: 80, characters: "Agents; William", audio: "Beaker shatter", asset: sceneAssets[8]!, priority: "Impact and reaction"),
    Shot(scene: 9, sceneTitle: "Lab Fight", location: "Transformed science lab", description: "William dives and grabs cable.", frames: 100, characters: "William", audio: "Body slide; cable grab", asset: sceneAssets[8]!, priority: "Dive mechanics"),
    Shot(scene: 9, sceneTitle: "Lab Fight", location: "Transformed science lab", description: "Cable wraps around sink pipe.", frames: 80, characters: "William; cable", audio: "Cable strain", asset: sceneAssets[8]!, priority: "Clear action logic"),
    Shot(scene: 9, sceneTitle: "Lab Fight", location: "Transformed science lab", description: "Machine sparks.", frames: 100, characters: "Machine; William; agents", audio: "Sparks; Director warning", asset: sceneAssets[8]!, priority: "Escalation"),

    Shot(scene: 10, sceneTitle: "Final Pull", location: "Transformed science lab", description: "Huge pulse explodes from machine.", frames: 80, characters: "William; machine", audio: "Huge pulse blast", asset: sceneAssets[8]!, priority: "Climax energy"),
    Shot(scene: 10, sceneTitle: "Final Pull", location: "Transformed science lab", description: "William drops to knees.", frames: 80, characters: "William", audio: "Impact; heartbeat", asset: sceneAssets[8]!, priority: "Weight and weakness"),
    Shot(scene: 10, sceneTitle: "Final Pull", location: "Transformed science lab", description: "His hand twitches.", frames: 100, characters: "William", audio: "Narrator: one finger moved", asset: sceneAssets[8]!, priority: "Finger animation"),
    Shot(scene: 10, sceneTitle: "Final Pull", location: "Transformed science lab", description: "He lunges forward.", frames: 80, characters: "William", audio: "William: Move", asset: sceneAssets[8]!, priority: "Final effort"),
    Shot(scene: 10, sceneTitle: "Final Pull", location: "Transformed science lab", description: "Agent grabs backpack strap.", frames: 80, characters: "William; agent", audio: "Fabric grab; strap strain", asset: sceneAssets[8]!, priority: "Near capture"),
    Shot(scene: 10, sceneTitle: "Final Pull", location: "Transformed science lab", description: "William slips free and grabs handle.", frames: 100, characters: "William", audio: "Fabric tear; metal impact", asset: sceneAssets[8]!, priority: "Escape and reach"),
    Shot(scene: 10, sceneTitle: "Final Pull", location: "Transformed science lab", description: "He pulls.", frames: 40, characters: "William; machine", audio: "Handle clank", asset: sceneAssets[8]!, priority: "Single decisive action"),
    Shot(scene: 10, sceneTitle: "Final Pull", location: "Transformed science lab", description: "Blue flash fills screen.", frames: 40, characters: "Blue flash", audio: "Shutdown blast", asset: sceneAssets[8]!, priority: "Transition to wake"),

    Shot(scene: 11, sceneTitle: "School Wakes And Note", location: "School and hallway", description: "School wakes all at once.", frames: 60, characters: "Students; Mr. Reyes; William", audio: "Gasps; power drop", asset: "scenes/scene_06_locker_note.png", priority: "Release montage"),
    Shot(scene: 11, sceneTitle: "School Wakes And Note", location: "School", description: "Students gasp, papers fall, basketball bounces.", frames: 80, characters: "Students; gym players", audio: "Papers falling; basketball bounce", asset: "scenes/scene_06_locker_note.png", priority: "Montage sound detail"),
    Shot(scene: 11, sceneTitle: "School Wakes And Note", location: "Lab", description: "William sits up in dark lab.", frames: 60, characters: "William", audio: "William: I was awake", asset: sceneAssets[8]!, priority: "Aftermath acting"),
    Shot(scene: 11, sceneTitle: "School Wakes And Note", location: "Hallway", description: "Next morning, locker opens.", frames: 40, characters: "William; Jordan; Maya", audio: "Normal school morning", asset: sceneAssets[11]!, priority: "Return to normal"),
    Shot(scene: 11, sceneTitle: "School Wakes And Note", location: "Hallway", description: "Note falls.", frames: 40, characters: "William; note", audio: "Soft paper slide", asset: sceneAssets[11]!, priority: "Mystery object"),
    Shot(scene: 11, sceneTitle: "School Wakes And Note", location: "Hallway", description: "Final message.", frames: 20, characters: "William; note", audio: "Faint blue pulse; silence", asset: sceneAssets[11]!, priority: "Ending text")
]

func timecode(_ frame: Int) -> String {
    let seconds = Double(frame) / Double(fps)
    let whole = Int(seconds)
    let minutes = whole / 60
    let secs = whole % 60
    let frames = frame % fps
    return String(format: "%02d:%02d:%02d", minutes, secs, frames)
}

func csv(_ value: String) -> String {
    let escaped = value.replacingOccurrences(of: "\"", with: "\"\"")
    return "\"\(escaped)\""
}

var cursor = 0
var shotNumbersByScene: [Int: Int] = [:]
var rows: [String] = [
    [
        "shot_id", "scene", "scene_title", "location", "description",
        "start_frame", "end_frame", "duration_frames", "start_timecode", "end_timecode",
        "characters", "audio_cues", "visual_asset", "animation_priority"
    ].joined(separator: ",")
]

var sceneTotals: [Int: Int] = [:]
for shot in shots {
    let start = cursor
    let end = cursor + shot.frames - 1
    shotNumbersByScene[shot.scene, default: 0] += 1
    let shotID = String(format: "S%02d_SH%02d", shot.scene, shotNumbersByScene[shot.scene] ?? 1)
    rows.append([
        shotID,
        "\(shot.scene)",
        shot.sceneTitle,
        shot.location,
        shot.description,
        "\(start)",
        "\(end)",
        "\(shot.frames)",
        timecode(start),
        timecode(end + 1),
        shot.characters,
        shot.audio,
        shot.asset,
        shot.priority
    ].map(csv).joined(separator: ","))
    sceneTotals[shot.scene, default: 0] += shot.frames
    cursor += shot.frames
}

let manifestURL = outDir.appendingPathComponent("full_short_shot_manifest.csv")
try (rows.joined(separator: "\n") + "\n").write(to: manifestURL, atomically: true, encoding: .utf8)

var sceneTitles: [Int: String] = [:]
for shot in shots where sceneTitles[shot.scene] == nil {
    sceneTitles[shot.scene] = shot.sceneTitle
}
let summaryURL = outDir.appendingPathComponent("full_short_manifest_summary.md")
var summary = """
# Full Short Production Manifest

Target runtime: \(timecode(cursor)) at \(fps) fps  
Total frames: \(cursor)  
Total shots: \(shots.count)

## Scene Frame Totals

| Scene | Title | Frames | Runtime |
|---:|---|---:|---:|
"""

for scene in sceneTotals.keys.sorted() {
    let frames = sceneTotals[scene] ?? 0
    summary += "\n| \(scene) | \(sceneTitles[scene] ?? "") | \(frames) | \(timecode(frames)) |"
}

summary += """


## Production Use

- Use `full_short_shot_manifest.csv` as the frame-accurate source for scene renders.
- Keep the pilot classroom render as the reference for 20 fps timing, limited animation, dialogue placement, and sound design density.
- The current full-short plan is the recommended 5:40 production cut, not the longer 8:40 expanded script.
- Scenes 1-2 already have the strongest pilot assets; scenes 3-11 need final shot art and animation passes.
"""

try summary.write(to: summaryURL, atomically: true, encoding: .utf8)

func loadImage(_ path: String) -> CGImage? {
    let url = root.appendingPathComponent(path)
    guard let image = NSImage(contentsOf: url) else { return nil }
    return image.cgImage(forProposedRect: nil, context: nil, hints: nil)
}

let canvasW = 1400
let rowH = 118
let top = 90
let left = 210
let right = 60
let barW = canvasW - left - right
let canvasH = top + sceneTotals.count * rowH + 80

guard let context = CGContext(
    data: nil,
    width: canvasW,
    height: canvasH,
    bitsPerComponent: 8,
    bytesPerRow: canvasW * 4,
    space: CGColorSpaceCreateDeviceRGB(),
    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
) else {
    fatalError("Could not create timeline context")
}

context.setFillColor(NSColor(calibratedRed: 0.96, green: 0.965, blue: 0.955, alpha: 1).cgColor)
context.fill(CGRect(x: 0, y: 0, width: canvasW, height: canvasH))

func drawText(_ text: String, x: CGFloat, y: CGFloat, size: CGFloat, weight: NSFont.Weight = .regular, color: NSColor = .black) {
    let attrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: size, weight: weight),
        .foregroundColor: color
    ]
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
    text.draw(at: CGPoint(x: x, y: y), withAttributes: attrs)
    NSGraphicsContext.restoreGraphicsState()
}

drawText("Subject Awake - Full Short 20 fps Production Timeline", x: 36, y: CGFloat(canvasH - 44), size: 25, weight: .semibold)
drawText("\(cursor) frames / \(timecode(cursor)) / \(shots.count) shots", x: 38, y: CGFloat(canvasH - 72), size: 15, color: NSColor(calibratedWhite: 0.25, alpha: 1))

var sceneStart = 0
for scene in sceneTotals.keys.sorted() {
    let frames = sceneTotals[scene] ?? 0
    let rowIndex = scene - 1
    let y = canvasH - top - (rowIndex + 1) * rowH
    let title = sceneTitles[scene] ?? ""
    let asset = sceneAssets[scene] ?? shots.first { $0.scene == scene }?.asset ?? ""

    context.setFillColor(NSColor.white.cgColor)
    context.fill(CGRect(x: 24, y: y + 12, width: canvasW - 48, height: rowH - 20))

    if let image = loadImage(asset) {
        context.saveGState()
        context.clip(to: CGRect(x: 38, y: y + 24, width: 142, height: 80))
        let imageAspect = CGFloat(image.width) / CGFloat(image.height)
        let thumbAspect: CGFloat = 142.0 / 80.0
        var w: CGFloat = 142
        var h: CGFloat = 80
        if imageAspect > thumbAspect {
            h = 80
            w = h * imageAspect
        } else {
            w = 142
            h = w / imageAspect
        }
        let drawX = CGFloat(38) + (CGFloat(142) - w) / CGFloat(2)
        let drawY = CGFloat(y + 24) + (CGFloat(80) - h) / CGFloat(2)
        context.draw(image, in: CGRect(x: drawX, y: drawY, width: w, height: h))
        context.restoreGState()
    }

    drawText(String(format: "Scene %02d", scene), x: 198, y: CGFloat(y + 78), size: 14, weight: .semibold)
    drawText(title, x: 198, y: CGFloat(y + 55), size: 13, color: NSColor(calibratedWhite: 0.22, alpha: 1))
    drawText("\(frames) frames / \(timecode(frames))", x: 198, y: CGFloat(y + 34), size: 12, color: NSColor(calibratedWhite: 0.35, alpha: 1))

    let barStartRatio = CGFloat(sceneStart) / CGFloat(cursor)
    let barWidthRatio = CGFloat(frames) / CGFloat(cursor)
    let barX = CGFloat(left) + barStartRatio * CGFloat(barW)
    let sceneBarWidth = max(CGFloat(2), barWidthRatio * CGFloat(barW))
    let hue = CGFloat(scene % 11) / 11.0
    context.setFillColor(NSColor(calibratedHue: hue, saturation: 0.45, brightness: 0.78, alpha: 1).cgColor)
    context.fill(CGRect(x: barX, y: CGFloat(y + 18), width: sceneBarWidth, height: CGFloat(18)))

    var shotStart = sceneStart
    for shot in shots where shot.scene == scene {
        let shotRatio = CGFloat(shotStart) / CGFloat(cursor)
        let shotX = CGFloat(left) + shotRatio * CGFloat(barW)
        context.setStrokeColor(NSColor.white.withAlphaComponent(0.72).cgColor)
        context.setLineWidth(1)
        context.move(to: CGPoint(x: shotX, y: CGFloat(y + 18)))
        context.addLine(to: CGPoint(x: shotX, y: CGFloat(y + 36)))
        context.strokePath()
        shotStart += shot.frames
    }

    drawText(timecode(sceneStart), x: barX, y: CGFloat(y + 43), size: 10, color: NSColor(calibratedWhite: 0.22, alpha: 1))
    sceneStart += frames
}

let timelineURL = outDir.appendingPathComponent("full_short_timeline.png")
guard let timelineImage = context.makeImage() else { fatalError("Could not make timeline image") }
let rep = NSBitmapImageRep(cgImage: timelineImage)
guard let data = rep.representation(using: .png, properties: [:]) else { fatalError("Could not encode timeline PNG") }
try data.write(to: timelineURL)

print("Wrote \(manifestURL.path)")
print("Wrote \(summaryURL.path)")
print("Wrote \(timelineURL.path)")
print("Frames: \(cursor)")
print("Runtime: \(timecode(cursor))")
print("Shots: \(shots.count)")
