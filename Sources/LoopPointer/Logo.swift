import AppKit

/// 자기 꼬리를 물려는 뱀(우로보로스) 로고. 손으로 그린 스케치의 찌그러진 고리를 그대로 살렸다.
enum Logo {
    /// 꼬리 끝에서 머리까지. 스케치 좌표(y는 아래로 증가).
    private static let body: [CGPoint] = [
        (254, 91), (292, 99), (335, 120), (375, 146), (400, 172), (402, 200), (386, 232), (355, 262),
        (315, 283), (268, 300), (230, 299), (192, 287), (158, 256), (141, 222), (138, 188), (146, 146),
        (158, 114), (184, 92),
    ].map { CGPoint(x: $0.0, y: $0.1) }
    private static let bounds = CGRect(x: 122, y: 44, width: 296, height: 272)

    /// `rect` 안에 로고를 그린다. `weight`는 몸통의 가장 굵은 두께, `mouth`는 입 크기 배율이다.
    static func draw(in rect: CGRect, weight: CGFloat, tail: CGFloat, mouth: CGFloat, color: NSColor) {
        guard let context = NSGraphicsContext.current?.cgContext else { return }
        let scale = min(rect.width / bounds.width, rect.height / bounds.height)
        func place(_ p: CGPoint) -> CGPoint {
            CGPoint(x: rect.midX + (p.x - bounds.midX) * scale, y: rect.midY - (p.y - bounds.midY) * scale)
        }
        context.saveGState()
        defer { context.restoreGState() }
        context.setFillColor(color.cgColor)
        context.setStrokeColor(color.cgColor)
        context.setLineCap(.round)
        context.setLineJoin(.round)

        // 몸통: 꼬리에서 머리로 갈수록 굵어진다.
        let points = smooth(body)
        for i in 1..<points.count {
            let t = min(CGFloat(i) / CGFloat(points.count) * 1.8, 1)
            context.setLineWidth(tail + (weight - tail) * t)
            context.move(to: place(points[i - 1]))
            context.addLine(to: place(points[i]))
            context.strokePath()
        }

        // 벌린 입: 꼬리 끝을 위아래로 감싼다.
        let jaw = body[body.count - 1]
        context.setLineWidth(weight)
        context.move(to: place(CGPoint(x: jaw.x + 33 * mouth, y: jaw.y - 33 * mouth)))
        context.addLine(to: place(jaw))
        context.addLine(to: place(CGPoint(x: jaw.x + 40 * mouth, y: jaw.y + 25 * mouth)))
        context.strokePath()
    }

    /// 메뉴 막대용. 템플릿 이미지라 밝은 모드와 어두운 모드에 맞춰 색이 바뀐다.
    static func menuBarImage() -> NSImage {
        let image = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { rect in
            draw(in: rect.insetBy(dx: 0.5, dy: 0.5), weight: 1.6, tail: 1.1, mouth: 1.3, color: .black)
            return true
        }
        image.isTemplate = true
        image.accessibilityDescription = "LoopPointer"
        return image
    }

    /// Catmull-Rom 곡선으로 점들을 부드럽게 잇는다.
    private static func smooth(_ p: [CGPoint]) -> [CGPoint] {
        var out = [p[0]]
        for i in 0..<(p.count - 1) {
            let a = p[max(i - 1, 0)], b = p[i], c = p[i + 1], d = p[min(i + 2, p.count - 1)]
            for step in 1...16 {
                let t = CGFloat(step) / 16, t2 = t * t, t3 = t2 * t
                func f(_ a: CGFloat, _ b: CGFloat, _ c: CGFloat, _ d: CGFloat) -> CGFloat {
                    0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t2 + (3 * b - a - 3 * c + d) * t3)
                }
                out.append(CGPoint(x: f(a.x, b.x, c.x, d.x), y: f(a.y, b.y, c.y, d.y)))
            }
        }
        return out
    }
}
