import AppKit
import Foundation

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let csvURL = root.appendingPathComponent("pilot_scene/lipsync/pilot_frame_mouth_map.csv")
let outURL = root.appendingPathComponent("pilot_scene/lipsync/pilot_lipsync_timeline.png")

let raw = try String(contentsOf: csvURL, encoding: .utf8)
let rows = raw.split(separator: "\n").dropFirst().map { String($0).split(separator: ",", omittingEmptySubsequences: false).map(String.init) }
let totalFrames = rows.count
let characters = ["William", "Mr. Reyes", "Jordan", "Maya", "Narrator"]
let columns = ["william": 2, "mr_reyes": 3, "jordan": 4, "maya": 5, "narrator": 6]

let width = 1600
let height = 520
let leftMargin = 150
let rightMargin = 50
let topMargin = 70
let rowHeight = 62
let barHeight = 28
let timelineWidth = width - leftMargin - rightMargin

let colors: [String: NSColor] = [
    "REST": NSColor(calibratedWhite: 0.82, alpha: 1),
    "SMILE": NSColor(calibratedRed: 0.38, green: 0.75, blue: 0.48, alpha: 1),
    "AE": NSColor(calibratedRed: 0.30, green: 0.58, blue: 1.00, alpha: 1),
    "O": NSColor(calibratedRed: 0.55, green: 0.42, blue: 0.95, alpha: 1),
    "U": NSColor(calibratedRed: 0.22, green: 0.78, blue: 0.88, alpha: 1),
    "FV": NSColor(calibratedRed: 0.94, green: 0.63, blue: 0.28, alpha: 1),
    "L": NSColor(calibratedRed: 0.95, green: 0.78, blue: 0.28, alpha: 1),
    "MBP": NSColor(calibratedRed: 0.94, green: 0.35, blue: 0.38, alpha: 1),
    "GASP": NSColor(calibratedRed: 0.80, green: 0.40, blue: 0.90, alpha: 1),
    "SHOUT": NSColor(calibratedRed: 0.98, green: 0.18, blue: 0.22, alpha: 1)
]

let image = NSImage(size: NSSize(width: width, height: height))
image.lockFocus()

NSColor(calibratedRed: 0.97, green: 0.97, blue: 0.95, alpha: 1).setFill()
NSRect(x: 0, y: 0, width: width, height: height).fill()

func drawText(_ text: String, x: CGFloat, y: CGFloat, size: CGFloat, bold: Bool = false, color: NSColor = .black) {
    let font = bold ? NSFont.boldSystemFont(ofSize: size) : NSFont.systemFont(ofSize: size)
    let attrs: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: color]
    NSString(string: text).draw(at: NSPoint(x: x, y: y), withAttributes: attrs)
}

drawText("Subject Awake - Pilot Lip-Sync Timeline", x: 34, y: CGFloat(height - 42), size: 24, bold: true)
drawText("20 fps / 55 seconds / frame-level mouth targets", x: 34, y: CGFloat(height - 66), size: 14, color: NSColor(calibratedWhite: 0.28, alpha: 1))

// Time markers every 5 seconds.
for second in stride(from: 0, through: 55, by: 5) {
    let frame = second * 20
    let x = CGFloat(leftMargin) + CGFloat(frame) / CGFloat(totalFrames) * CGFloat(timelineWidth)
    NSColor(calibratedWhite: 0.78, alpha: 1).setStroke()
    let path = NSBezierPath()
    path.move(to: NSPoint(x: x, y: 70))
    path.line(to: NSPoint(x: x, y: CGFloat(height - 88)))
    path.lineWidth = 1
    path.stroke()
    drawText("\(second)s", x: x - 10, y: CGFloat(height - 90), size: 11, color: NSColor(calibratedWhite: 0.35, alpha: 1))
}

for (rowIndex, character) in characters.enumerated() {
    let y = CGFloat(height - topMargin - rowIndex * rowHeight - 34)
    drawText(character, x: 34, y: y + 6, size: 16, bold: true)
    NSColor.white.setFill()
    NSBezierPath(roundedRect: NSRect(x: leftMargin, y: Int(y), width: timelineWidth, height: barHeight), xRadius: 4, yRadius: 4).fill()

    let key = character.lowercased().replacingOccurrences(of: " ", with: "_").replacingOccurrences(of: ".", with: "")
    let col = columns[key] ?? 2
    var runStart = 0
    var current = rows.first?[col] ?? "REST"

    func drawRun(start: Int, end: Int, mouth: String) {
        let x = CGFloat(leftMargin) + CGFloat(start) / CGFloat(totalFrames) * CGFloat(timelineWidth)
        let w = max(1, CGFloat(end - start + 1) / CGFloat(totalFrames) * CGFloat(timelineWidth))
        (colors[mouth] ?? NSColor.gray).setFill()
        NSRect(x: x, y: y, width: w, height: CGFloat(barHeight)).fill()
    }

    for i in 1..<rows.count {
        let mouth = rows[i][col]
        if mouth != current {
            drawRun(start: runStart, end: i - 1, mouth: current)
            runStart = i
            current = mouth
        }
    }
    drawRun(start: runStart, end: rows.count - 1, mouth: current)
}

let legendItems = ["REST", "AE", "O", "U", "FV", "L", "MBP", "GASP", "SHOUT"]
var lx = CGFloat(leftMargin)
let ly: CGFloat = 28
for item in legendItems {
    (colors[item] ?? NSColor.gray).setFill()
    NSRect(x: lx, y: ly, width: 20, height: 14).fill()
    drawText(item, x: lx + 26, y: ly - 1, size: 12)
    lx += 92
}

image.unlockFocus()

guard let tiff = image.tiffRepresentation,
      let rep = NSBitmapImageRep(data: tiff),
      let png = rep.representation(using: .png, properties: [:]) else {
    fatalError("Could not create PNG")
}
try png.write(to: outURL)
print("Wrote \(outURL.path)")
