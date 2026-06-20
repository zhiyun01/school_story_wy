import AppKit
import AVFoundation
import Foundation

struct Beat {
    let start: Double
    let end: Double
    let scene: String
    let subtitle: String
}

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
let outDir = root.appendingPathComponent("production_renders/reference_style_rebuild")
try FileManager.default.createDirectory(at: outDir, withIntermediateDirectories: true)
let outputURL = outDir.appendingPathComponent("subject_awake_reference_style_rebuild_silent.mp4")
try? FileManager.default.removeItem(at: outputURL)

let width = 1280
let height = 720
let fps: Int32 = 30
let duration = 193.0
let totalFrames = Int(duration * Double(fps))

let beats: [Beat] = [
    Beat(start: 0, end: 5, scene: "title", subtitle: "SUBJECT AWAKE"),
    Beat(start: 5, end: 17, scene: "classroom", subtitle: "Mr. Reyes: Energy changes form."),
    Beat(start: 17, end: 28, scene: "classroom_notice", subtitle: "William hears a quiet blue buzz."),
    Beat(start: 28, end: 43, scene: "freeze_wave", subtitle: "The pulse rolls through the class."),
    Beat(start: 43, end: 56, scene: "freeze_room", subtitle: "Everyone freezes except William."),
    Beat(start: 56, end: 60, scene: "card", subtitle: "A minute later..."),
    Beat(start: 60, end: 73, scene: "hallway_walk", subtitle: "William checks the hallway."),
    Beat(start: 73, end: 86, scene: "hallway_alert", subtitle: "Intercom: Subject is awake. Secure the building."),
    Beat(start: 86, end: 91, scene: "card", subtitle: "He runs."),
    Beat(start: 91, end: 105, scene: "cafeteria_hide", subtitle: "He ducks into the cafeteria."),
    Beat(start: 105, end: 121, scene: "cafeteria_chase", subtitle: "A lunch tray buys him a few seconds."),
    Beat(start: 121, end: 136, scene: "gym_escape", subtitle: "The gym is frozen in the middle of a game."),
    Beat(start: 136, end: 141, scene: "card", subtitle: "The blue hum gets louder."),
    Beat(start: 141, end: 154, scene: "science", subtitle: "It is coming from the science wing."),
    Beat(start: 154, end: 169, scene: "lab_reveal", subtitle: "The machine is causing the freeze."),
    Beat(start: 169, end: 183, scene: "lab_pull", subtitle: "William reaches the emergency handle."),
    Beat(start: 183, end: 193, scene: "ending", subtitle: "The school wakes up. One note is left behind.")
]

let attrs: [String: Any] = [
    kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32ARGB,
    kCVPixelBufferWidthKey as String: width,
    kCVPixelBufferHeightKey as String: height,
    kCVPixelBufferCGImageCompatibilityKey as String: true,
    kCVPixelBufferCGBitmapContextCompatibilityKey as String: true
]

func makeBuffer() -> CVPixelBuffer {
    var buffer: CVPixelBuffer?
    let status = CVPixelBufferCreate(kCFAllocatorDefault, width, height, kCVPixelFormatType_32ARGB, attrs as CFDictionary, &buffer)
    guard status == kCVReturnSuccess, let buffer else { fatalError("Could not create pixel buffer") }
    return buffer
}

func beat(at time: Double) -> Beat {
    beats.first { time >= $0.start && time < $0.end } ?? beats.last!
}

func drawText(_ text: String, at point: CGPoint, size: CGFloat, weight: NSFont.Weight = .regular, color: NSColor = .black, maxWidth: CGFloat = 900, align: NSTextAlignment = .left) {
    let style = NSMutableParagraphStyle()
    style.alignment = align
    style.lineBreakMode = .byWordWrapping
    let attrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: size, weight: weight),
        .foregroundColor: color,
        .paragraphStyle: style
    ]
    text.draw(in: CGRect(x: point.x, y: point.y, width: maxWidth, height: size * 3.0), withAttributes: attrs)
}

func phase(_ time: Double, _ start: Double, _ end: Double) -> CGFloat {
    let raw = max(0, min(1, (time - start) / (end - start)))
    return CGFloat(raw * raw * (3 - 2 * raw))
}

func wobble(_ time: Double, _ seed: Double, _ amount: CGFloat = 2.0) -> CGFloat {
    CGFloat(sin(time * 9.0 + seed) * Double(amount))
}

func strokeLine(_ context: CGContext, _ a: CGPoint, _ b: CGPoint, width: CGFloat = 5, color: NSColor = .black) {
    context.setStrokeColor(color.cgColor)
    context.setLineWidth(width)
    context.setLineCap(.round)
    context.move(to: a)
    context.addLine(to: b)
    context.strokePath()
}

func drawStick(_ context: CGContext, x: CGFloat, y: CGFloat, scale: CGFloat, color: NSColor, pose: String, facing: CGFloat = 1, label: String = "", time: Double = 0) {
    context.saveGState()
    context.translateBy(x: x + wobble(time, Double(x) * 0.02, 1.2), y: y + wobble(time, Double(y) * 0.02, 0.9))
    context.scaleBy(x: facing * scale, y: scale)
    context.setStrokeColor(color.cgColor)
    context.setFillColor(color.cgColor)
    context.setLineWidth(5)
    context.setLineCap(.round)
    let bob = CGFloat(sin(time * 15.0)) * (pose == "run" || pose == "walk" ? 4 : 1)
    context.strokeEllipse(in: CGRect(x: -12, y: 58 + bob, width: 24, height: 24))
    strokeLine(context, CGPoint(x: 0, y: 58 + bob), CGPoint(x: 0, y: 26), width: 5, color: color)
    switch pose {
    case "run":
        let s = CGFloat(sin(time * 18.0))
        strokeLine(context, CGPoint(x: 0, y: 48), CGPoint(x: -26, y: 34 + s * 10), color: color)
        strokeLine(context, CGPoint(x: 0, y: 48), CGPoint(x: 28, y: 42 - s * 10), color: color)
        strokeLine(context, CGPoint(x: 0, y: 26), CGPoint(x: -26, y: 2 - s * 8), color: color)
        strokeLine(context, CGPoint(x: 0, y: 26), CGPoint(x: 30, y: 8 + s * 8), color: color)
    case "walk":
        let s = CGFloat(sin(time * 8.0))
        strokeLine(context, CGPoint(x: 0, y: 48), CGPoint(x: -18, y: 37 + s * 5), color: color)
        strokeLine(context, CGPoint(x: 0, y: 48), CGPoint(x: 22, y: 36 - s * 5), color: color)
        strokeLine(context, CGPoint(x: 0, y: 26), CGPoint(x: -14 - s * 8, y: 0), color: color)
        strokeLine(context, CGPoint(x: 0, y: 26), CGPoint(x: 16 + s * 8, y: 0), color: color)
    case "reach":
        strokeLine(context, CGPoint(x: 0, y: 48), CGPoint(x: 34, y: 68 + CGFloat(sin(time * 10.0)) * 5), color: color)
        strokeLine(context, CGPoint(x: 0, y: 48), CGPoint(x: -22, y: 38), color: color)
        strokeLine(context, CGPoint(x: 0, y: 26), CGPoint(x: -18, y: 0), color: color)
        strokeLine(context, CGPoint(x: 0, y: 26), CGPoint(x: 18, y: 0), color: color)
    case "frozen":
        strokeLine(context, CGPoint(x: 0, y: 48), CGPoint(x: -24, y: 58), color: color)
        strokeLine(context, CGPoint(x: 0, y: 48), CGPoint(x: 24, y: 58), color: color)
        strokeLine(context, CGPoint(x: 0, y: 26), CGPoint(x: -12, y: 0), color: color)
        strokeLine(context, CGPoint(x: 0, y: 26), CGPoint(x: 12, y: 0), color: color)
    case "point":
        strokeLine(context, CGPoint(x: 0, y: 48), CGPoint(x: 34, y: 48), color: color)
        strokeLine(context, CGPoint(x: 0, y: 48), CGPoint(x: -18, y: 36), color: color)
        strokeLine(context, CGPoint(x: 0, y: 26), CGPoint(x: -16, y: 0), color: color)
        strokeLine(context, CGPoint(x: 0, y: 26), CGPoint(x: 16, y: 0), color: color)
    default:
        strokeLine(context, CGPoint(x: 0, y: 48), CGPoint(x: -22, y: 36), color: color)
        strokeLine(context, CGPoint(x: 0, y: 48), CGPoint(x: 22, y: 36), color: color)
        strokeLine(context, CGPoint(x: 0, y: 26), CGPoint(x: -16, y: 0), color: color)
        strokeLine(context, CGPoint(x: 0, y: 26), CGPoint(x: 16, y: 0), color: color)
    }
    context.restoreGState()
    if !label.isEmpty {
        drawText(label, at: CGPoint(x: x - 34, y: y - 22), size: 18, weight: .bold, color: color, maxWidth: 120, align: .center)
    }
}

func drawBubble(_ context: CGContext, text: String, x: CGFloat, y: CGFloat, w: CGFloat, h: CGFloat, tail: CGPoint? = nil, color: NSColor = .black) {
    let rect = CGRect(x: x, y: y, width: w, height: h)
    context.setFillColor(NSColor.white.cgColor)
    context.fillEllipse(in: rect)
    context.setStrokeColor(color.cgColor)
    context.setLineWidth(4)
    context.strokeEllipse(in: rect)
    if let tail {
        strokeLine(context, CGPoint(x: x + w * 0.35, y: y + 4), tail, width: 4, color: color)
    }
    drawText(text, at: CGPoint(x: x + 22, y: y + h * 0.40), size: min(30, h * 0.34), weight: .bold, color: color, maxWidth: w - 44, align: .center)
}

func drawMotionTicks(_ context: CGContext, x: CGFloat, y: CGFloat, color: NSColor = .black) {
    for i in 0..<3 {
        let yy = y + CGFloat(i * 22)
        strokeLine(context, CGPoint(x: x, y: yy), CGPoint(x: x + 54, y: yy + 12), width: 4, color: color.withAlphaComponent(0.65))
    }
}

func drawDesk(_ context: CGContext, x: CGFloat, y: CGFloat) {
    context.setStrokeColor(NSColor.black.cgColor)
    context.setLineWidth(5)
    context.stroke(CGRect(x: x, y: y, width: 98, height: 54))
    strokeLine(context, CGPoint(x: x + 12, y: y), CGPoint(x: x + 4, y: y - 58), width: 5)
    strokeLine(context, CGPoint(x: x + 86, y: y), CGPoint(x: x + 94, y: y - 58), width: 5)
}

func drawClassroom(_ context: CGContext, time: Double, mode: String) {
    context.setFillColor(NSColor.white.cgColor)
    context.fill(CGRect(x: 0, y: 0, width: width, height: height))
    context.setStrokeColor(NSColor.black.cgColor)
    context.setLineWidth(6)
    context.stroke(CGRect(x: 730, y: 420, width: 420, height: 170))
    drawText("Energy -> motion", at: CGPoint(x: 775, y: 512), size: 34, weight: .bold, color: .black, maxWidth: 330)
    let frozen = mode == "frozen"
    let pulse = mode == "pulse" || mode == "frozen"
    drawStick(context, x: 690, y: 398, scale: 1.35, color: .black, pose: frozen ? "frozen" : "point", facing: -1, label: "Mr. R", time: time)
    for row in 0..<3 {
        for col in 0..<4 {
            let x = CGFloat(95 + col * 155)
            let y = CGFloat(250 - row * 88)
            drawDesk(context, x: x, y: y)
            let isWilliam = row == 0 && col == 0
            let pose = frozen && !isWilliam ? "frozen" : (isWilliam && pulse ? "reach" : "sit")
            let color: NSColor = isWilliam ? .systemBlue : (col == 1 ? .systemGreen : .black)
            let tinyTime = frozen && !isWilliam ? 0 : time + Double(row + col)
            drawStick(context, x: x + 48, y: y + 40, scale: 0.82, color: color, pose: pose, label: isWilliam ? "W" : "", time: tinyTime)
        }
    }
    if mode == "normal" && time > 8 {
        drawBubble(context, text: "So energy can move?", x: 145, y: 375, w: 300, h: 90, tail: CGPoint(x: 150, y: 315), color: .systemBlue)
    }
    if mode == "notice" {
        let ring = 70 + CGFloat(sin(time * 8.0)) * 12
        context.setStrokeColor(NSColor.systemBlue.withAlphaComponent(0.55).cgColor)
        context.setLineWidth(7)
        context.strokeEllipse(in: CGRect(x: 72, y: 294, width: ring, height: ring))
        drawBubble(context, text: "Do you hear that?", x: 145, y: 375, w: 310, h: 92, tail: CGPoint(x: 150, y: 315), color: .systemBlue)
        drawText("bzzzz", at: CGPoint(x: 48, y: 390), size: 34, weight: .heavy, color: .systemBlue, maxWidth: 130, align: .center)
    }
    if pulse {
        let offset = CGFloat((time * 120).truncatingRemainder(dividingBy: 220))
        for i in 0..<5 {
            let y = CGFloat(180 + i * 70) + offset * 0.15
            strokeLine(context, CGPoint(x: -100 + offset, y: y), CGPoint(x: 1280, y: y + 180), width: 8, color: NSColor.systemBlue.withAlphaComponent(0.55))
        }
        if mode == "pulse" {
            drawBubble(context, text: "Wait--", x: 135, y: 380, w: 220, h: 82, tail: CGPoint(x: 145, y: 315), color: .systemBlue)
        }
    }
    if frozen {
        drawBubble(context, text: "Why am I still moving?", x: 125, y: 382, w: 380, h: 92, tail: CGPoint(x: 145, y: 315), color: .systemBlue)
        drawText("FREEZE", at: CGPoint(x: 800, y: 165), size: 78, weight: .heavy, color: NSColor.systemBlue.withAlphaComponent(0.9), maxWidth: 350, align: .center)
    }
}

func drawHallway(_ context: CGContext, time: Double, mode: String) {
    context.setFillColor(NSColor.white.cgColor)
    context.fill(CGRect(x: 0, y: 0, width: width, height: height))
    context.setStrokeColor(NSColor.black.cgColor)
    context.setLineWidth(6)
    context.move(to: CGPoint(x: 120, y: 80))
    context.addLine(to: CGPoint(x: 520, y: 430))
    context.addLine(to: CGPoint(x: 760, y: 430))
    context.addLine(to: CGPoint(x: 1160, y: 80))
    context.strokePath()
    for i in 0..<8 {
        let x = CGFloat(170 + i * 110)
        context.stroke(CGRect(x: x, y: 300, width: 42, height: 90))
    }
    let walking = mode == "walk"
    let alert = mode == "alert"
    let x = walking ? 250 + phase(time, 60, 73) * 410 : 620
    drawStick(context, x: x, y: 120, scale: 1.25, color: .systemBlue, pose: walking ? "walk" : "reach", label: "W", time: time)
    if walking {
        drawMotionTicks(context, x: x - 115, y: 145, color: .systemBlue)
    }
    if alert {
        let agentX = 1080 - phase(time, 73, 86) * 430
        drawStick(context, x: agentX, y: 120, scale: 1.2, color: .black, pose: "walk", facing: -1, label: "Agent", time: time)
        drawBubble(context, text: "Subject awake.", x: 765, y: 475, w: 330, h: 92, tail: CGPoint(x: 915, y: 390))
        strokeLine(context, CGPoint(x: agentX - 45, y: 210), CGPoint(x: x + 40, y: 210), width: 7, color: NSColor.systemBlue.withAlphaComponent(0.55))
    }
    strokeLine(context, CGPoint(x: 0, y: 90), CGPoint(x: 1280, y: 90), width: 4)
}

func drawCafeteria(_ context: CGContext, time: Double, chase: Bool) {
    context.setFillColor(NSColor.white.cgColor)
    context.fill(CGRect(x: 0, y: 0, width: width, height: height))
    drawText("CAFETERIA", at: CGPoint(x: 70, y: 580), size: 42, weight: .heavy)
    for row in 0..<3 {
        for col in 0..<4 {
            drawDesk(context, x: CGFloat(120 + col * 220), y: CGFloat(420 - row * 120))
        }
    }
    let p = phase(time, chase ? 105 : 91, chase ? 121 : 105)
    let x = chase ? 180 + p * 720 : 260 + p * 260
    drawStick(context, x: x, y: 270, scale: 1.05, color: .systemBlue, pose: chase ? "run" : "walk", label: "W", time: time)
    if chase {
        let agentX = x - 230 + CGFloat(sin(time * 3.0)) * 20
        drawStick(context, x: agentX, y: 270, scale: 1.05, color: .black, pose: "run", label: "Agent", time: time)
        let trayX = x + 80 + CGFloat(sin(time * 8.0)) * 35
        let trayY = 350 + CGFloat(sin(time * 5.0)) * 50
        strokeLine(context, CGPoint(x: trayX, y: trayY), CGPoint(x: trayX + 135, y: trayY + 36), width: 8, color: .systemOrange)
        drawText("CLANG!", at: CGPoint(x: trayX + 88, y: trayY + 42), size: 26, weight: .bold, color: .systemOrange, maxWidth: 140)
        drawMotionTicks(context, x: x - 100, y: 290, color: .systemBlue)
    } else {
        drawBubble(context, text: "Stay quiet.", x: 340, y: 500, w: 245, h: 84, tail: CGPoint(x: x + 20, y: 350), color: .systemBlue)
    }
}

func drawGym(_ context: CGContext, time: Double) {
    context.setFillColor(NSColor.white.cgColor)
    context.fill(CGRect(x: 0, y: 0, width: width, height: height))
    context.setStrokeColor(NSColor.black.cgColor)
    context.setLineWidth(6)
    context.stroke(CGRect(x: 120, y: 90, width: 1040, height: 480))
    context.strokeEllipse(in: CGRect(x: 520, y: 250, width: 230, height: 140))
    context.stroke(CGRect(x: 930, y: 330, width: 80, height: 60))
    let x = 150 + phase(time, 121, 136) * 870
    drawStick(context, x: x, y: 130, scale: 1.1, color: .systemBlue, pose: "run", label: "W", time: time)
    drawStick(context, x: x - 260, y: 130, scale: 1.1, color: .black, pose: "run", label: "Agent", time: time)
    for i in 0..<5 {
        drawStick(context, x: CGFloat(230 + i * 160), y: 420, scale: 0.8, color: .gray, pose: "frozen", time: 0)
    }
    context.setFillColor(NSColor.systemOrange.cgColor)
    context.fillEllipse(in: CGRect(x: 845, y: 385 + CGFloat(abs(sin(time * 5.5))) * 80, width: 42, height: 42))
    drawText("frozen mid-game", at: CGPoint(x: 400, y: 585), size: 34, weight: .bold, maxWidth: 500, align: .center)
}

func drawScience(_ context: CGContext, time: Double) {
    drawHallway(context, time: time, mode: "alert")
    drawText("SCIENCE WING", at: CGPoint(x: 820, y: 580), size: 42, weight: .heavy, color: .systemBlue)
    for i in 0..<6 {
        strokeLine(context, CGPoint(x: CGFloat(100 + i * 220), y: 610), CGPoint(x: CGFloat(360 + i * 220), y: 100), width: 7, color: NSColor.systemBlue.withAlphaComponent(0.35))
    }
    drawBubble(context, text: "The hum is behind that door.", x: 180, y: 470, w: 420, h: 95, tail: CGPoint(x: 620, y: 260), color: .systemBlue)
}

func drawLab(_ context: CGContext, time: Double, pull: Bool) {
    context.setFillColor(NSColor(calibratedWhite: 0.96, alpha: 1).cgColor)
    context.fill(CGRect(x: 0, y: 0, width: width, height: height))
    context.setStrokeColor(NSColor.black.cgColor)
    context.setLineWidth(6)
    context.stroke(CGRect(x: 430, y: 170, width: 420, height: 360))
    context.strokeEllipse(in: CGRect(x: 555, y: 270, width: 170, height: 170))
    drawText("PAUSE FIELD", at: CGPoint(x: 486, y: 475), size: 36, weight: .heavy)
    for i in 0..<8 {
        let angle = CGFloat(i) * .pi / 4 + CGFloat(time)
        strokeLine(context, CGPoint(x: 640, y: 355), CGPoint(x: 640 + cos(angle) * 330, y: 355 + sin(angle) * 190), width: 6, color: NSColor.systemBlue.withAlphaComponent(0.45))
    }
    let williamX = pull ? 300 + phase(time, 169, 183) * 470 : 300 + phase(time, 154, 169) * 140
    drawStick(context, x: williamX, y: 120, scale: 1.2, color: .systemBlue, pose: pull ? "reach" : "walk", label: "W", time: time)
    drawStick(context, x: 970, y: 120, scale: 1.15, color: .black, pose: pull ? "frozen" : "point", label: "Director", time: pull ? 0 : time)
    if !pull {
        drawBubble(context, text: "You were supposed to sleep.", x: 770, y: 505, w: 390, h: 96, tail: CGPoint(x: 980, y: 225))
    }
    if pull {
        context.stroke(CGRect(x: 830, y: 210, width: 120, height: 70))
        drawText("PULL", at: CGPoint(x: 850, y: 230), size: 30, weight: .heavy, color: .systemRed, maxWidth: 100)
        drawText("CLICK", at: CGPoint(x: 760, y: 310), size: 44, weight: .heavy, color: .systemRed, maxWidth: 160, align: .center)
    }
}

func drawEnding(_ context: CGContext, time: Double) {
    drawHallway(context, time: time, mode: "walk")
    drawStick(context, x: 360, y: 120, scale: 1.1, color: .systemBlue, pose: "walk", label: "W", time: time)
    drawStick(context, x: 560, y: 120, scale: 1.0, color: .systemGreen, pose: "walk", label: "Maya", time: time + 1.5)
    drawStick(context, x: 720, y: 120, scale: 1.0, color: .black, pose: "walk", label: "Jordan", time: time + 2.0)
    context.setFillColor(NSColor.white.cgColor)
    context.fill(CGRect(x: 845, y: 230, width: 190, height: 95))
    context.setStrokeColor(NSColor.black.cgColor)
    context.stroke(CGRect(x: 845, y: 230, width: 190, height: 95))
    drawText("YOU WERE\nNOT FIRST", at: CGPoint(x: 862, y: 260), size: 28, weight: .heavy, color: .systemBlue, maxWidth: 160, align: .center)
    drawBubble(context, text: "Did we just skip a whole minute?", x: 360, y: 460, w: 480, h: 94, tail: CGPoint(x: 565, y: 220), color: .systemGreen)
}

func drawSubtitle(_ context: CGContext, _ text: String) {
    let rect = CGRect(x: 70, y: 10, width: 1140, height: 122)
    context.setFillColor(NSColor.white.withAlphaComponent(0.92).cgColor)
    context.fill(rect)
    context.setStrokeColor(NSColor.black.cgColor)
    context.setLineWidth(4)
    context.stroke(rect)
    drawText(text, at: CGPoint(x: 110, y: -2), size: 38, weight: .bold, maxWidth: 1060, align: .center)
}

func drawTitle(_ context: CGContext, time: Double) {
    context.setFillColor(NSColor.white.cgColor)
    context.fill(CGRect(x: 0, y: 0, width: width, height: height))
    let colors: [NSColor] = [.systemBlue, .systemRed, .systemGreen, .systemOrange, .systemPurple]
    let letters = Array("SUBJECT AWAKE")
    var x: CGFloat = 170
    for (i, letter) in letters.enumerated() {
        let jump = max(0, sin((time * 5.0) - Double(i) * 0.35)) * 22
        let text = String(letter)
        let w: CGFloat = text == " " ? 38 : 68
        drawText(text, at: CGPoint(x: x, y: 385 + CGFloat(jump)), size: 88, weight: .heavy, color: colors[i % colors.count], maxWidth: w + 20, align: .center)
        x += w
    }
    drawStick(context, x: 350 + phase(time, 0, 5) * 600, y: 165, scale: 1.35, color: .systemBlue, pose: "run", label: "W", time: time)
    drawText("A clear reference-style rebuild", at: CGPoint(x: 330, y: 140), size: 34, weight: .bold, maxWidth: 620, align: .center)
}

func drawCard(_ context: CGContext, text: String, time: Double) {
    context.setFillColor(NSColor.white.cgColor)
    context.fill(CGRect(x: 0, y: 0, width: width, height: height))
    for i in 0..<8 {
        let x = CGFloat(95 + i * 150)
        let y = CGFloat(120 + (i % 2) * 390)
        strokeLine(context, CGPoint(x: x, y: y), CGPoint(x: x + 65 + wobble(time, Double(i), 6), y: y + 25), width: 5, color: NSColor.systemBlue.withAlphaComponent(0.35))
    }
    drawText(text, at: CGPoint(x: 190, y: 310), size: 78, weight: .heavy, color: .black, maxWidth: 900, align: .center)
}

func drawFrame(_ frame: Int, in context: CGContext) {
    let time = Double(frame) / Double(fps)
    let b = beat(at: time)
    switch b.scene {
    case "title":
        drawTitle(context, time: time)
    case "classroom":
        drawClassroom(context, time: time, mode: "normal")
    case "classroom_notice":
        drawClassroom(context, time: time, mode: "notice")
    case "freeze_wave":
        drawClassroom(context, time: time, mode: "pulse")
    case "freeze_room":
        drawClassroom(context, time: time, mode: "frozen")
    case "card":
        drawCard(context, text: b.subtitle, time: time)
    case "hallway_walk":
        drawHallway(context, time: time, mode: "walk")
    case "hallway_alert":
        drawHallway(context, time: time, mode: "alert")
    case "cafeteria_hide":
        drawCafeteria(context, time: time, chase: false)
    case "cafeteria_chase":
        drawCafeteria(context, time: time, chase: true)
    case "gym_escape":
        drawGym(context, time: time)
    case "science":
        drawScience(context, time: time)
    case "lab_reveal":
        drawLab(context, time: time, pull: false)
    case "lab_pull":
        drawLab(context, time: time, pull: true)
    case "ending":
        drawEnding(context, time: time)
    default:
        drawClassroom(context, time: time, mode: "normal")
    }
    if b.scene != "title" && b.scene != "card" {
        drawSubtitle(context, b.subtitle)
    }
}

func renderBuffer(frame: Int) -> CVPixelBuffer {
    let buffer = makeBuffer()
    CVPixelBufferLockBaseAddress(buffer, [])
    defer { CVPixelBufferUnlockBaseAddress(buffer, []) }
    guard let base = CVPixelBufferGetBaseAddress(buffer) else { fatalError("No base address") }
    let bytesPerRow = CVPixelBufferGetBytesPerRow(buffer)
    guard let context = CGContext(data: base, width: width, height: height, bitsPerComponent: 8, bytesPerRow: bytesPerRow, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue) else {
        fatalError("Could not create context")
    }
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
    drawFrame(frame, in: context)
    NSGraphicsContext.restoreGraphicsState()
    return buffer
}

let writer = try AVAssetWriter(outputURL: outputURL, fileType: .mp4)
let settings: [String: Any] = [
    AVVideoCodecKey: AVVideoCodecType.h264,
    AVVideoWidthKey: width,
    AVVideoHeightKey: height,
    AVVideoCompressionPropertiesKey: [AVVideoAverageBitRateKey: 4_000_000]
]
let input = AVAssetWriterInput(mediaType: .video, outputSettings: settings)
let adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input, sourcePixelBufferAttributes: attrs)
guard writer.canAdd(input) else { fatalError("Cannot add writer input") }
writer.add(input)
writer.startWriting()
writer.startSession(atSourceTime: .zero)

for frame in 0..<totalFrames {
    while !input.isReadyForMoreMediaData {
        Thread.sleep(forTimeInterval: 0.004)
    }
    autoreleasepool {
        let buffer = renderBuffer(frame: frame)
        let time = CMTime(value: Int64(frame), timescale: fps)
        if !adaptor.append(buffer, withPresentationTime: time) {
            fatalError("Failed to append frame \(frame): \(writer.error?.localizedDescription ?? "unknown")")
        }
    }
}

input.markAsFinished()
writer.finishWriting {
    if writer.status == .completed {
        print("Wrote \(outputURL.path)")
        print("Duration: \(duration) seconds")
        print("Frames: \(totalFrames)")
    } else {
        print("Failed: \(writer.error?.localizedDescription ?? "unknown")")
        exit(1)
    }
    exit(0)
}
RunLoop.main.run()
