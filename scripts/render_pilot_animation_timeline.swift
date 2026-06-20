import AppKit
import Foundation

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let csvURL = root.appendingPathComponent("pilot_scene/frames/pilot_animation_frame_manifest.csv")
let outURL = root.appendingPathComponent("pilot_scene/frames/pilot_animation_timeline.png")

let raw = try String(contentsOf: csvURL, encoding: .utf8)
let rows = raw.split(separator: "\n").dropFirst().map { String($0).split(separator: ",", omittingEmptySubsequences: false).map(String.init) }
let totalFrames = rows.count

let width = 1800
let height = 720
let left: CGFloat = 170
let right: CGFloat = 60
let top: CGFloat = 92
let timelineWidth = CGFloat(width) - left - right
let rowHeight: CGFloat = 66
let barHeight: CGFloat = 30

let image = NSImage(size: NSSize(width: width, height: height))
image.lockFocus()

NSColor(calibratedRed: 0.97, green: 0.97, blue: 0.95, alpha: 1).setFill()
NSRect(x: 0, y: 0, width: width, height: height).fill()

func drawText(_ text: String, x: CGFloat, y: CGFloat, size: CGFloat, bold: Bool = false, color: NSColor = .black) {
    let font = bold ? NSFont.boldSystemFont(ofSize: size) : NSFont.systemFont(ofSize: size)
    NSString(string: text).draw(at: NSPoint(x: x, y: y), withAttributes: [.font: font, .foregroundColor: color])
}

func xForFrame(_ frame: Int) -> CGFloat {
    left + CGFloat(frame) / CGFloat(max(1, totalFrames - 1)) * timelineWidth
}

drawText("Subject Awake - Classroom Pilot Animation Timeline", x: 34, y: CGFloat(height - 42), size: 26, bold: true)
drawText("Frame-level production manifest: shot, pose, mouth, camera, blue pulse, and sound notes", x: 34, y: CGFloat(height - 68), size: 14, color: NSColor(calibratedWhite: 0.3, alpha: 1))

for second in stride(from: 0, through: 55, by: 5) {
    let frame = second * 20
    let x = xForFrame(frame)
    NSColor(calibratedWhite: 0.78, alpha: 1).setStroke()
    let path = NSBezierPath()
    path.move(to: NSPoint(x: x, y: 64))
    path.line(to: NSPoint(x: x, y: CGFloat(height - 104)))
    path.stroke()
    drawText("\(second)s", x: x - 10, y: CGFloat(height - 104), size: 11, color: NSColor(calibratedWhite: 0.35, alpha: 1))
}

let rowNames = ["Shot", "William Pose", "William Mouth", "Mr. Reyes Mouth", "Jordan Mouth", "Maya Mouth", "Blue Pulse", "FX Note"]
let yStart = CGFloat(height) - top - 42

let shotColors: [String: NSColor] = [
    "P01": NSColor(calibratedRed: 0.50, green: 0.66, blue: 0.86, alpha: 1),
    "P02": NSColor(calibratedRed: 0.40, green: 0.72, blue: 0.70, alpha: 1),
    "P03": NSColor(calibratedRed: 0.74, green: 0.64, blue: 0.86, alpha: 1),
    "P04": NSColor(calibratedRed: 0.88, green: 0.74, blue: 0.42, alpha: 1),
    "P05": NSColor(calibratedRed: 0.88, green: 0.56, blue: 0.42, alpha: 1),
    "P06": NSColor(calibratedRed: 0.35, green: 0.67, blue: 1.00, alpha: 1),
    "P07": NSColor(calibratedRed: 0.30, green: 0.52, blue: 0.95, alpha: 1),
    "P08": NSColor(calibratedRed: 0.38, green: 0.42, blue: 0.92, alpha: 1),
    "P09": NSColor(calibratedRed: 0.46, green: 0.74, blue: 0.52, alpha: 1)
]

let mouthColors: [String: NSColor] = [
    "REST": NSColor(calibratedWhite: 0.84, alpha: 1),
    "AE": NSColor(calibratedRed: 0.30, green: 0.58, blue: 1.00, alpha: 1),
    "O": NSColor(calibratedRed: 0.55, green: 0.42, blue: 0.95, alpha: 1),
    "U": NSColor(calibratedRed: 0.22, green: 0.78, blue: 0.88, alpha: 1),
    "FV": NSColor(calibratedRed: 0.94, green: 0.63, blue: 0.28, alpha: 1),
    "MBP": NSColor(calibratedRed: 0.94, green: 0.35, blue: 0.38, alpha: 1),
    "SHOUT": NSColor(calibratedRed: 0.98, green: 0.18, blue: 0.22, alpha: 1)
]

func drawCategoricalRow(rowIndex: Int, label: String, values: [String], colors: [String: NSColor], defaultColor: NSColor = .gray) {
    let y = yStart - CGFloat(rowIndex) * rowHeight
    drawText(label, x: 34, y: y + 7, size: 15, bold: true)
    var start = 0
    var current = values.first ?? ""
    for i in 1..<values.count {
        if values[i] != current {
            let x = xForFrame(start)
            let w = max(1, xForFrame(i) - x)
            (colors[current] ?? defaultColor).setFill()
            NSRect(x: x, y: y, width: w, height: barHeight).fill()
            start = i
            current = values[i]
        }
    }
    let x = xForFrame(start)
    let w = max(1, xForFrame(values.count - 1) - x)
    (colors[current] ?? defaultColor).setFill()
    NSRect(x: x, y: y, width: w, height: barHeight).fill()
}

func paletteForValues(_ values: [String]) -> [String: NSColor] {
    let base: [NSColor] = [
        NSColor(calibratedRed: 0.50, green: 0.66, blue: 0.86, alpha: 1),
        NSColor(calibratedRed: 0.48, green: 0.78, blue: 0.56, alpha: 1),
        NSColor(calibratedRed: 0.88, green: 0.72, blue: 0.36, alpha: 1),
        NSColor(calibratedRed: 0.78, green: 0.52, blue: 0.82, alpha: 1),
        NSColor(calibratedRed: 0.88, green: 0.50, blue: 0.46, alpha: 1),
        NSColor(calibratedRed: 0.42, green: 0.72, blue: 0.76, alpha: 1),
        NSColor(calibratedRed: 0.66, green: 0.66, blue: 0.66, alpha: 1)
    ]
    var result: [String: NSColor] = [:]
    for (index, value) in Array(Set(values)).sorted().enumerated() {
        result[value] = base[index % base.count]
    }
    return result
}

let shotValues = rows.map { $0[2] }
let williamPoseValues = rows.map { $0[10] }
let williamMouthValues = rows.map { $0[11] }
let reyesMouthValues = rows.map { $0[13] }
let jordanMouthValues = rows.map { $0[15] }
let mayaMouthValues = rows.map { $0[17] }
let fxValues = rows.map { $0[20] }

drawCategoricalRow(rowIndex: 0, label: "Shot", values: shotValues, colors: shotColors)
drawCategoricalRow(rowIndex: 1, label: "William Pose", values: williamPoseValues, colors: paletteForValues(williamPoseValues))
drawCategoricalRow(rowIndex: 2, label: "William Mouth", values: williamMouthValues, colors: mouthColors)
drawCategoricalRow(rowIndex: 3, label: "Mr. Reyes Mouth", values: reyesMouthValues, colors: mouthColors)
drawCategoricalRow(rowIndex: 4, label: "Jordan Mouth", values: jordanMouthValues, colors: mouthColors)
drawCategoricalRow(rowIndex: 5, label: "Maya Mouth", values: mayaMouthValues, colors: mouthColors)

// Blue pulse as a filled graph.
let pulseY = yStart - CGFloat(6) * rowHeight
drawText("Blue Pulse", x: 34, y: pulseY + 7, size: 15, bold: true)
NSColor(calibratedWhite: 0.86, alpha: 1).setFill()
NSRect(x: left, y: pulseY, width: timelineWidth, height: barHeight).fill()
let pulsePath = NSBezierPath()
pulsePath.move(to: NSPoint(x: left, y: pulseY))
for (i, row) in rows.enumerated() {
    let alpha = Double(row[9]) ?? 0
    let x = xForFrame(i)
    let y = pulseY + CGFloat(alpha) / 0.9 * barHeight
    pulsePath.line(to: NSPoint(x: x, y: y))
}
pulsePath.line(to: NSPoint(x: xForFrame(totalFrames - 1), y: pulseY))
pulsePath.close()
NSColor(calibratedRed: 0.12, green: 0.55, blue: 1.0, alpha: 0.78).setFill()
pulsePath.fill()

drawCategoricalRow(rowIndex: 7, label: "FX Note", values: fxValues, colors: paletteForValues(fxValues))

image.unlockFocus()
guard let tiff = image.tiffRepresentation,
      let rep = NSBitmapImageRep(data: tiff),
      let png = rep.representation(using: .png, properties: [:]) else {
    fatalError("Could not render PNG")
}
try png.write(to: outURL)
print("Wrote \(outURL.path)")
