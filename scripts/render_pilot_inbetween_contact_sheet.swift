import AppKit
import Foundation

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let dir = root.appendingPathComponent("pilot_scene/inbetweens")
let outURL = dir.appendingPathComponent("pilot_inbetween_contact_sheet.png")

let files = [
    "IB01_william_looks_up_tables_fixed.png",
    "IB02_reyes_freezes_orientation_fixed.png",
    "IB03_blue_pulse_crosses_room_orientation_fixed.png",
    "IB04_jordan_maya_freeze_action_orientation_fixed.png",
    "IB05_william_resists_pulse_orientation_fixed.png",
    "IB06_william_runs_to_door_orientation_fixed.png"
]

let width = 1600
let cellW = 800
let cellH = 460
let labelH = 34
let cols = 2
let rows = 3
let height = rows * (cellH + labelH) + 70

let image = NSImage(size: NSSize(width: width, height: height))
image.lockFocus()
NSColor(calibratedRed: 0.96, green: 0.96, blue: 0.94, alpha: 1).setFill()
NSRect(x: 0, y: 0, width: width, height: height).fill()

func drawText(_ text: String, x: CGFloat, y: CGFloat, size: CGFloat, bold: Bool = false) {
    let font = bold ? NSFont.boldSystemFont(ofSize: size) : NSFont.systemFont(ofSize: size)
    NSString(string: text).draw(at: NSPoint(x: x, y: y), withAttributes: [.font: font, .foregroundColor: NSColor.black])
}

drawText("Subject Awake - Classroom Pilot In-Between Sheets", x: 24, y: CGFloat(height - 45), size: 24, bold: true)

for (index, file) in files.enumerated() {
    let col = index % cols
    let row = index / cols
    let x = col * cellW
    let y = height - 70 - (row + 1) * (cellH + labelH)
    guard let src = NSImage(contentsOf: dir.appendingPathComponent(file)) else { continue }
    NSColor.white.setFill()
    NSRect(x: x + 12, y: y + labelH, width: cellW - 24, height: cellH - 12).fill()
    src.draw(in: NSRect(x: x + 12, y: y + labelH, width: cellW - 24, height: cellH - 12), from: .zero, operation: .sourceOver, fraction: 1)
    drawText(file, x: CGFloat(x + 16), y: CGFloat(y + 8), size: 13, bold: true)
}

image.unlockFocus()
guard let tiff = image.tiffRepresentation,
      let rep = NSBitmapImageRep(data: tiff),
      let png = rep.representation(using: .png, properties: [:]) else {
    fatalError("Could not render contact sheet")
}
try png.write(to: outURL)
print("Wrote \(outURL.path)")
