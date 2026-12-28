import AppKit
import CoreGraphics
import Foundation

// Generates a crisp macOS AppIcon.icns matching the NotchPomo + Cadence Labs aesthetic.
let args = CommandLine.arguments
guard args.count >= 2 else {
    fputs("Usage: swift generate-icon.swift <output-icns-path>\n", stderr)
    exit(1)
}

let outputICNS = URL(fileURLWithPath: args[1])
let workDir = FileManager.default.temporaryDirectory
    .appendingPathComponent("NotchPomoIcon-\(UUID().uuidString)")
let tempDir = workDir.appendingPathComponent("AppIcon.iconset")

try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
defer { try? FileManager.default.removeItem(at: workDir) }

func renderIcon(size: Int) -> Data {
    let s = CGFloat(size)
    let colorSpace = CGColorSpaceCreateDeviceRGB()
    let ctx = CGContext(
        data: nil,
        width: size,
        height: size,
        bitsPerComponent: 8,
        bytesPerRow: 0,
        space: colorSpace,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )!

    ctx.setAllowsAntialiasing(true)
    ctx.setShouldAntialias(true)

    // macOS icon safe inset (~10%) so it aligns naturally in Finder & /Applications
    let inset = s * 0.095
    let cardRect = CGRect(x: inset, y: inset, width: s - inset * 2, height: s - inset * 2)
    let cornerRadius = cardRect.width * 0.225
    let cardPath = CGPath(roundedRect: cardRect, cornerWidth: cornerRadius, cornerHeight: cornerRadius, transform: nil)

    // Soft outer drop shadow
    ctx.saveGState()
    ctx.setShadow(
        offset: CGSize(width: 0, height: -s * 0.018),
        blur: s * 0.04,
        color: CGColor(red: 0, green: 0, blue: 0, alpha: 0.45)
    )
    ctx.addPath(cardPath)
    ctx.setFillColor(CGColor(red: 0.03, green: 0.03, blue: 0.035, alpha: 1.0))
    ctx.fillPath()
    ctx.restoreGState()

    // Clip to rounded icon squircle
    ctx.saveGState()
    ctx.addPath(cardPath)
    ctx.clip()

    // Deep obsidian vertical gradient
    let bgColors = [
        CGColor(red: 0.08, green: 0.08, blue: 0.095, alpha: 1.0),
        CGColor(red: 0.015, green: 0.015, blue: 0.02, alpha: 1.0)
    ] as CFArray
    let bgGrad = CGGradient(colorsSpace: colorSpace, colors: bgColors, locations: [0.0, 1.0])!
    ctx.drawLinearGradient(
        bgGrad,
        start: CGPoint(x: s / 2, y: cardRect.maxY),
        end: CGPoint(x: s / 2, y: cardRect.minY),
        options: []
    )

    // Warm coral ambient aura from center
    let auraColors = [
        CGColor(red: 1.0, green: 0.36, blue: 0.28, alpha: 0.28),
        CGColor(red: 1.0, green: 0.36, blue: 0.28, alpha: 0.0)
    ] as CFArray
    let auraGrad = CGGradient(colorsSpace: colorSpace, colors: auraColors, locations: [0.0, 1.0])!
    ctx.drawRadialGradient(
        auraGrad,
        startCenter: CGPoint(x: s / 2, y: s / 2),
        startRadius: s * 0.04,
        endCenter: CGPoint(x: s / 2, y: s / 2),
        endRadius: s * 0.42,
        options: []
    )

    // Subtle top notch silhouette accent molded into the top of the icon
    let notchW = cardRect.width * 0.34
    let notchH = cardRect.height * 0.085
    let notchRect = CGRect(
        x: (s - notchW) / 2,
        y: cardRect.maxY - notchH + notchH * 0.25,
        width: notchW,
        height: notchH
    )
    let notchPath = CGPath(roundedRect: notchRect, cornerWidth: notchH * 0.45, cornerHeight: notchH * 0.45, transform: nil)
    ctx.addPath(notchPath)
    ctx.setFillColor(CGColor(red: 0, green: 0, blue: 0, alpha: 0.92))
    ctx.fillPath()

    // Progress ring track
    let center = CGPoint(x: s / 2, y: s * 0.475)
    let radius = cardRect.width * 0.295
    let lineWidth = cardRect.width * 0.068

    ctx.setLineWidth(lineWidth)
    ctx.setLineCap(.round)
    ctx.addArc(center: center, radius: radius, startAngle: 0, endAngle: .pi * 2, clockwise: false)
    ctx.setStrokeColor(CGColor(red: 1, green: 1, blue: 1, alpha: 0.11))
    ctx.strokePath()

    // Active Pomodoro progress arc (~72%) in warm coral
    ctx.saveGState()
    ctx.setShadow(
        offset: .zero,
        blur: s * 0.045,
        color: CGColor(red: 1.0, green: 0.36, blue: 0.28, alpha: 0.65)
    )
    let startAngle = CGFloat.pi / 2
    let endAngle = startAngle - CGFloat.pi * 2 * 0.72
    ctx.addArc(center: center, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: true)
    ctx.setStrokeColor(CGColor(red: 1.0, green: 0.36, blue: 0.28, alpha: 1.0))
    ctx.strokePath()
    ctx.restoreGState()

    // Cadence Labs 3-bar pulse mark centered inside the ring
    let barWidth = cardRect.width * 0.044
    let barSpacing = cardRect.width * 0.042
    let barHeights: [CGFloat] = [
        cardRect.width * 0.115,
        cardRect.width * 0.205,
        cardRect.width * 0.148
    ]
    let barAlphas: [CGFloat] = [0.76, 1.0, 0.88]
    let totalBarsWidth = barWidth * 3 + barSpacing * 2
    var barX = center.x - totalBarsWidth / 2

    for i in 0..<3 {
        let h = barHeights[i]
        let rect = CGRect(x: barX, y: center.y - h / 2, width: barWidth, height: h)
        let path = CGPath(roundedRect: rect, cornerWidth: barWidth / 2, cornerHeight: barWidth / 2, transform: nil)
        ctx.addPath(path)
        ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: barAlphas[i]))
        ctx.fillPath()
        barX += barWidth + barSpacing
    }

    // Crisp inner specular rim
    ctx.addPath(cardPath)
    ctx.setLineWidth(max(1.0, s * 0.008))
    ctx.setStrokeColor(CGColor(red: 1, green: 1, blue: 1, alpha: 0.14))
    ctx.strokePath()

    ctx.restoreGState()

    let cgImage = ctx.makeImage()!
    let rep = NSBitmapImageRep(cgImage: cgImage)
    return rep.representation(using: .png, properties: [:])!
}

let specs: [(String, Int)] = [
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024)
]

for (filename, size) in specs {
    let data = renderIcon(size: size)
    try data.write(to: tempDir.appendingPathComponent(filename))
}

let process = Process()
process.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
process.arguments = ["-c", "icns", tempDir.path, "-o", outputICNS.path]
try process.run()
process.waitUntilExit()

guard process.terminationStatus == 0 else {
    fputs("iconutil failed with status \(process.terminationStatus)\n", stderr)
    exit(process.terminationStatus)
}

print("Generated \(outputICNS.path)")
