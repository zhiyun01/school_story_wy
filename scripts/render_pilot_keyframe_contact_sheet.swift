import AppKit
import Foundation

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let keyframeDir = root.appendingPathComponent("pilot_scene/final_keyframes")
let outURL = keyframeDir.appendingPathComponent("pilot_keyframe_contact_sheet.png")

let files = [
    "P01_normal_classroom_tables_fixed.png",
    "P02_william_notices_silence_orientation_fixed.png",
    "P03_jordan_maya_react_orientation_fixed.png",
    "P04_reyes_pauses_orientation_fixed.png",
    "P05_reyes_frozen_william_calls_orientation_fixed.png",
    "P06_blue_pulse_enters_orientation_fixed.png",
    "P07_jordan_maya_freeze_orientation_fixed.png",
    "P08_william_resists_pulse_orientation_fixed.png",
    "P09_william_runs_to_door_orientation_fixed.png"
]

let labels = ["P01", "P02", "P03", "P04", "P05", "P06", "P07", "P08", "P09"]
let cellW = 520
let cellH = 320
let labelH = 36
let cols = 3
let rows = 3
let width = cols * cellW
let height = rows * (cellH + labelH) + 70

let image = NSImage(size: NSSize(width: width, height: height))
image.lockFocus()
NSColor(calibratedRed: 0.96, green: 0.96, blue: 0.94, alpha: 1).setFill()
NSRect(x: 0, y: 0, width: width, height: height).fill()

func drawText(_ text: String, x: CGFloat, y: CGFloat, size: CGFloat, bold: Bool = false) {
    let font = bold ? NSFont.boldSystemFont(ofSize: size) : NSFont.systemFont(ofSize: size)
    NSString(string: text).draw(at: NSPoint(x: x, y: y), withAttributes: [.font: font, .foregroundColor: NSColor.black])
}

drawText("Subject Awake - Classroom Pilot Keyframes", x: 24, y: CGFloat(height - 45), size: 24, bold: true)

for (index, file) in files.enumerated() {
    let col = index % cols
    let row = index / cols
    let x = col * cellW
    let y = height - 70 - (row + 1) * (cellH + labelH)
    let url = keyframeDir.appendingPathComponent(file)
    guard let src = NSImage(contentsOf: url) else { continue }
    NSColor.white.setFill()
    NSRect(x: x + 12, y: y + labelH, width: cellW - 24, height: cellH - 12).fill()
    src.draw(in: NSRect(x: x + 12, y: y + labelH, width: cellW - 24, height: cellH - 12), from: .zero, operation: .sourceOver, fraction: 1)
    drawText(labels[index] + "  " + file, x: CGFloat(x + 16), y: CGFloat(y + 8), size: 13, bold: true)
}

image.unlockFocus()

guard let tiff = image.tiffRepresentation,
      let rep = NSBitmapImageRep(data: tiff),
      let png = rep.representation(using: .png, properties: [:]) else {
    fatalError("Could not render contact sheet")
}
try png.write(to: outURL)
print("Wrote \(outURL.path)")
