import CoreGraphics

public enum ScreenCorner: CaseIterable {
    case topLeft, topRight, bottomLeft, bottomRight
}

/// 좌우로 놓인 두 화면의 바깥쪽 끝을 서로 잇고, 맞닿은 쪽에서 높이가 달라 막힌 구간도 통과시킨다.
/// 좌표는 CoreGraphics 전역 좌표(주 화면 왼쪽 위가 원점, y는 아래로 증가)를 쓴다.
public struct HorizontalRing: Equatable {
    public let left: CGRect
    public let right: CGRect

    /// 넘어간 직후 포인터를 끝에서 이만큼 안쪽에 둔다.
    static let inset: CGFloat = 2
    /// 핫코너가 지정된 모서리에서 위아래로 이만큼은 넘어가지 않는다.
    static let cornerGuard: CGFloat = 40

    /// 화면이 정확히 두 개이고 좌우로 배치된 경우에만 만들어진다.
    /// 3대 이상이나 상하 배치를 지원하려면 여기를 확장한다.
    public init?(displays: [CGRect]) {
        guard displays.count == 2 else { return nil }
        let sorted = displays.sorted { $0.minX < $1.minX }
        guard sorted[0].maxX <= sorted[1].minX else { return nil }
        left = sorted[0]
        right = sorted[1]
    }

    /// 화면 끝에서 더 바깥으로 미는 중이면 옮겨 갈 위치를, 아니면 nil을 돌려준다.
    /// `hotCorners`는 실제로 넘어갈 상황일 때만 읽는다.
    /// `previousX`는 직전 이벤트의 위치로, 끝에 막혀 잘려 나간 이동량을 건너편에 이어 주는 데 쓴다.
    public func destination(
        from point: CGPoint, deltaX: CGFloat, previousX: CGFloat? = nil, hotCorners: @autoclosure () -> Set<ScreenCorner> = []
    ) -> CGPoint? {
        guard deltaX != 0, let (source, target) = crossing(at: point, rightward: deltaX > 0),
              !Self.isGuarded(point.y, of: source, rightward: deltaX > 0, hotCorners: hotCorners())
        else { return nil }

        // 끝까지 남아 있던 거리를 쓰고도 남은 이동량.
        var carry: CGFloat = 0
        if let previousX {
            let room = deltaX > 0 ? source.maxX - previousX : previousX - source.minX
            carry = min(max(abs(deltaX) - max(room, 0), 0), target.width / 2)
        }
        // 높이는 그대로 유지하고, 상대 화면에 없는 높이면 가장 가까운 곳으로 맞춘다.
        return CGPoint(
            x: deltaX > 0 ? target.minX + Self.inset + carry : target.maxX - 1 - Self.inset - carry,
            y: min(max(point.y, target.minY + 1), target.maxY - 2))
    }

    /// 지금 위치에서 그 방향으로 밀 때 떠날 화면과 들어갈 화면.
    private func crossing(at point: CGPoint, rightward: Bool) -> (source: CGRect, target: CGRect)? {
        if rightward {
            if point.x >= right.maxX - 1 { return (right, left) }
            if abs(point.x - left.maxX) <= 1, !Self.spans(right, point.y) { return (left, right) }
        } else {
            if point.x < left.minX + 1 { return (left, right) }
            if abs(point.x - right.minX) <= 1, !Self.spans(left, point.y) { return (right, left) }
        }
        return nil
    }

    /// 맞닿은 쪽에서 이 높이에 상대 화면이 있으면 macOS가 알아서 넘겨준다.
    private static func spans(_ rect: CGRect, _ y: CGFloat) -> Bool {
        y >= rect.minY && y < rect.maxY
    }

    private static func isGuarded(
        _ y: CGFloat, of rect: CGRect, rightward: Bool, hotCorners: Set<ScreenCorner>
    ) -> Bool {
        (y < rect.minY + cornerGuard && hotCorners.contains(rightward ? .topRight : .topLeft))
            || (y >= rect.maxY - cornerGuard && hotCorners.contains(rightward ? .bottomRight : .bottomLeft))
    }
}
