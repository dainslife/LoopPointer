import AppKit
import LoopCore

/// 마우스 이동을 지켜보다가 화면 끝에 막히면 포인터를 건너편 화면으로 옮긴다.
/// 마우스 이벤트 관찰과 포인터 이동만 하므로 손쉬운 사용 권한이 필요 없다.
final class PointerLooper {
    private(set) var ring: HorizontalRing?
    private var monitor: Any?
    private var previousX: CGFloat?

    func refreshDisplays() {
        var ids = [CGDirectDisplayID](repeating: 0, count: 16)
        var count: UInt32 = 0
        guard CGGetActiveDisplayList(UInt32(ids.count), &ids, &count) == .success else {
            ring = nil
            return
        }
        ring = HorizontalRing(displays: ids.prefix(Int(count)).map(CGDisplayBounds))
    }

    func start(includingDrags: Bool) {
        stop()
        var mask: NSEvent.EventTypeMask = [.mouseMoved]
        if includingDrags { mask.insert(.leftMouseDragged) }
        monitor = NSEvent.addGlobalMonitorForEvents(matching: mask) { [weak self] event in
            self?.handle(event)
        }
    }

    func stop() {
        if let monitor { NSEvent.removeMonitor(monitor) }
        monitor = nil
        previousX = nil
    }

    private func handle(_ event: NSEvent) {
        let lastX = previousX
        previousX = event.cgEvent?.location.x
        // 이벤트에 적힌 위치는 이미 옮기기 전의 것일 수 있어 현재 위치를 다시 읽는다.
        guard let ring,
              let location = CGEvent(source: nil)?.location,
              ring.destination(from: location, deltaX: event.deltaX) != nil,
              let target = ring.destination(
                  from: location, deltaX: event.deltaX, previousX: lastX, hotCorners: HotCorners.active)
        else { return }
        Self.disableWarpFreeze()
        CGWarpMouseCursorPosition(target)
        CGAssociateMouseAndMouseCursorPosition(1)
        previousX = target.x
    }

    /// macOS는 포인터를 강제로 옮긴 뒤 약 0.25초 동안 실제 마우스 입력을 무시한다.
    /// macOS 27에서 실측한 결과 이 구형 함수만 그 멈춤을 없앴다(약 275ms → 7ms).
    /// CGEventSource.localEventsSuppressionInterval과 CGAssociateMouseAndMouseCursorPosition은 효과가 없었다.
    /// Swift에는 노출되지 않아 직접 찾아 부르고, 사라진 버전에서는 멈춤만 되살아난다.
    private static func disableWarpFreeze() { _ = setSuppressionInterval?(0) }

    private typealias SetInterval = @convention(c) (Double) -> Int32
    private static let setSuppressionInterval: SetInterval? = {
        let defaultHandle = UnsafeMutableRawPointer(bitPattern: -2) // RTLD_DEFAULT
        return dlsym(defaultHandle, "CGSetLocalEventsSuppressionInterval")
            .map { unsafeBitCast($0, to: SetInterval.self) }
    }()
}
