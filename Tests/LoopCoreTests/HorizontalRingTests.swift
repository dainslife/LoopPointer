import CoreGraphics
import XCTest
@testable import LoopCore

final class HorizontalRingTests: XCTestCase {
    let external = CGRect(x: 0, y: 0, width: 2560, height: 1440)
    let macbook = CGRect(x: 2560, y: 131, width: 1710, height: 1107)
    lazy var ring = HorizontalRing(displays: [macbook, external])!

    func testRightEdgeGoesToLeftDisplay() {
        XCTAssertEqual(ring.destination(from: CGPoint(x: 4269.9, y: 700), deltaX: 5), CGPoint(x: 2, y: 700))
    }

    func testLeftEdgeGoesToRightDisplay() {
        XCTAssertEqual(ring.destination(from: CGPoint(x: 0, y: 700), deltaX: -5), CGPoint(x: 4267, y: 700))
    }

    func testHeightIsClampedToTargetDisplay() {
        XCTAssertEqual(ring.destination(from: CGPoint(x: 0, y: 10), deltaX: -5)?.y, 132)
        XCTAssertEqual(ring.destination(from: CGPoint(x: 0, y: 1430), deltaX: -5)?.y, 1236)
    }

    func testNoJumpWithoutOutwardMotionOrAwayFromOuterEdge() {
        XCTAssertNil(ring.destination(from: CGPoint(x: 4269, y: 700), deltaX: 0))
        XCTAssertNil(ring.destination(from: CGPoint(x: 4269, y: 700), deltaX: -5))
        XCTAssertNil(ring.destination(from: CGPoint(x: 0, y: 700), deltaX: 5))
        XCTAssertNil(ring.destination(from: CGPoint(x: 1000, y: 50), deltaX: 5))
    }

    func testMotionCutOffAtEdgeIsCarriedOver() {
        // 4170에서 150만큼 밀면 끝(4270)까지 100을 쓰고 50이 남는다.
        XCTAssertEqual(ring.destination(from: CGPoint(x: 4269.9, y: 700), deltaX: 150, previousX: 4170)?.x, 52)
        XCTAssertEqual(ring.destination(from: CGPoint(x: 0, y: 700), deltaX: -150, previousX: 100)?.x, 4217)
        // 남은 이동량이 없으면 끝에 놓고, 아무리 커도 화면 절반을 넘지 않는다.
        XCTAssertEqual(ring.destination(from: CGPoint(x: 0, y: 700), deltaX: -50, previousX: 100)?.x, 4267)
        XCTAssertEqual(ring.destination(from: CGPoint(x: 0, y: 700), deltaX: -9000, previousX: 0)?.x, 4267 - 855)
    }

    func testBlockedPartOfSeamPassesThrough() {
        XCTAssertEqual(ring.destination(from: CGPoint(x: 2559.9, y: 50), deltaX: 5), CGPoint(x: 2562, y: 132))
        XCTAssertEqual(ring.destination(from: CGPoint(x: 2559.9, y: 1400), deltaX: 5), CGPoint(x: 2562, y: 1236))
        XCTAssertEqual(ring.destination(from: CGPoint(x: 2559.9, y: 1400), deltaX: 80, previousX: 2510)?.x, 2592)
        // 맥북 쪽이 더 튀어나온 배치에서 반대 방향
        let ring = HorizontalRing(displays: [external, CGRect(x: 2560, y: -100, width: 1710, height: 1107)])!
        XCTAssertEqual(ring.destination(from: CGPoint(x: 2560, y: -50), deltaX: -5), CGPoint(x: 2557, y: 1))
    }

    func testOpenPartOfSeamIsLeftToSystem() {
        XCTAssertNil(ring.destination(from: CGPoint(x: 2559.9, y: 131), deltaX: 5))
        XCTAssertNil(ring.destination(from: CGPoint(x: 2559.9, y: 700), deltaX: 5))
        XCTAssertNil(ring.destination(from: CGPoint(x: 2560, y: 700), deltaX: -5))
        XCTAssertNil(ring.destination(from: CGPoint(x: 2559.9, y: 50), deltaX: -5))
    }

    func testOnlyAssignedHotCornersAreGuarded() {
        let corners: Set<ScreenCorner> = [.topRight, .bottomRight]
        func go(_ x: CGFloat, _ y: CGFloat, _ dx: CGFloat) -> CGPoint? {
            ring.destination(from: CGPoint(x: x, y: y), deltaX: dx, hotCorners: corners)
        }
        XCTAssertNil(go(4269, 140, 5))
        XCTAssertNil(go(4269, 1230, 5))
        XCTAssertNil(go(2559, 20, 5)) // 막힌 구간 쪽 모서리도 보호
        XCTAssertNil(go(2559, 1430, 5))
        XCTAssertNotNil(go(4269, 171, 5)) // 보호 범위 밖
        XCTAssertNotNil(go(2559, 60, 5))
        XCTAssertNotNil(go(0, 5, -5)) // 지정되지 않은 왼쪽 모서리
        XCTAssertNotNil(go(0, 1435, -5))
    }

    func testDisplayWithNegativeOrigin() {
        let ring = HorizontalRing(displays: [CGRect(x: 0, y: 0, width: 1710, height: 1107),
                                             CGRect(x: -2560, y: 0, width: 2560, height: 1440)])!
        XCTAssertEqual(ring.destination(from: CGPoint(x: -2560, y: 500), deltaX: -1), CGPoint(x: 1707, y: 500))
    }

    func testUnsupportedLayouts() {
        XCTAssertNil(HorizontalRing(displays: [external]))
        XCTAssertNil(HorizontalRing(displays: [external, macbook, macbook]))
        XCTAssertNil(HorizontalRing(displays: [external, CGRect(x: 0, y: 1440, width: 1710, height: 1107)]))
    }
}
