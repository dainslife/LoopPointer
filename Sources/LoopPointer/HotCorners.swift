import Foundation
import LoopCore

/// 시스템 설정에서 기능이 지정된 핫코너. 설정을 바꾸면 바로 반영되도록 필요할 때마다 읽는다.
enum HotCorners {
    private static let dock = UserDefaults(suiteName: "com.apple.dock")

    static var active: Set<ScreenCorner> {
        Set(ScreenCorner.allCases.filter { corner in
            // 0과 1은 "지정 안 함"이다.
            (dock?.integer(forKey: "wvous-\(key(corner))-corner") ?? 0) > 1
        })
    }

    private static func key(_ corner: ScreenCorner) -> String {
        switch corner {
        case .topLeft: return "tl"
        case .topRight: return "tr"
        case .bottomLeft: return "bl"
        case .bottomRight: return "br"
        }
    }
}
