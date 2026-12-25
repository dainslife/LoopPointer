// 앱 아이콘(Resources/AppIcon.icns)을 만든다. 실행: ./Tools/make-icon.sh
import AppKit

func icon(_ pixels: Int) -> Data {
    let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels, bitsPerSample: 8, samplesPerPixel: 4,
        hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let s = CGFloat(pixels) / 1024
    let plate = CGRect(x: 100 * s, y: 100 * s, width: 824 * s, height: 824 * s)
    let shape = NSBezierPath(roundedRect: plate, xRadius: 185 * s, yRadius: 185 * s)
    NSGradient(starting: NSColor(white: 0.19, alpha: 1), ending: NSColor(white: 0.09, alpha: 1))!
        .draw(in: shape, angle: -90)
    let small = pixels <= 64
    Logo.draw(
        in: plate.insetBy(dx: (small ? 90 : 130) * s, dy: (small ? 90 : 130) * s),
        weight: (small ? 62 : 36) * s, tail: (small ? 44 : 16) * s, mouth: small ? 1.3 : 1.2, color: .white)
    return rep.representation(using: .png, properties: [:])!
}

let folder = URL(fileURLWithPath: CommandLine.arguments[1])
for size in [16, 32, 128, 256, 512] {
    try icon(size).write(to: folder.appendingPathComponent("icon_\(size)x\(size).png"))
    try icon(size * 2).write(to: folder.appendingPathComponent("icon_\(size)x\(size)@2x.png"))
}
