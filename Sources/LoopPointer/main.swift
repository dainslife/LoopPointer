import AppKit
import ServiceManagement

/// 시스템 언어가 한국어면 한국어, 아니면 영어.
private func localized(_ korean: String, _ english: String) -> String {
    Locale.preferredLanguages.first?.hasPrefix("ko") == true ? korean : english
}

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let looper = PointerLooper()
    private let defaults = UserDefaults.standard
    private var statusItem: NSStatusItem!

    private let statusLine = NSMenuItem(title: "", action: nil, keyEquivalent: "")
    private let enabledItem = NSMenuItem(title: localized("환형 이동 켜기", "Wrap Around Edges"), action: #selector(toggleEnabled), keyEquivalent: "")
    private let dragItem = NSMenuItem(title: localized("드래그 중에도 이동", "Wrap While Dragging"), action: #selector(toggleDrag), keyEquivalent: "")
    private let loginItem = NSMenuItem(title: localized("맥 시작 시 자동 실행", "Launch at Login"), action: #selector(toggleLogin), keyEquivalent: "")

    func applicationDidFinishLaunching(_ notification: Notification) {
        defaults.register(defaults: ["enabled": true, "drag": false])

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        let menu = NSMenu()
        menu.delegate = self
        menu.addItem(statusLine)
        menu.addItem(.separator())
        for item in [enabledItem, dragItem, loginItem] {
            item.target = self
            menu.addItem(item)
        }
        menu.addItem(.separator())
        menu.addItem(withTitle: localized("종료", "Quit LoopPointer"), action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        statusItem.menu = menu

        NotificationCenter.default.addObserver(
            self, selector: #selector(displaysChanged),
            name: NSApplication.didChangeScreenParametersNotification, object: nil)
        looper.refreshDisplays()
        apply()
    }

    /// 메뉴 막대 정리 앱이 아이콘을 숨겨도 옵션을 쓸 수 있도록, 앱을 다시 열면 포인터 위치에 메뉴를 띄운다.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        // 메뉴가 열려 있는 동안은 반환되지 않으므로, 열기 요청에 먼저 응답한 뒤 띄운다.
        DispatchQueue.main.async { [self] in
            NSApp.activate(ignoringOtherApps: true)
            statusItem.menu?.popUp(positioning: nil, at: NSEvent.mouseLocation, in: nil)
            // 활성 앱으로 남으면 전역 모니터가 마우스 이동을 받지 못한다. 쓰던 앱으로 돌려준다.
            NSApp.hide(nil)
        }
        return false
    }

    func menuWillOpen(_ menu: NSMenu) { updateUI() }

    @objc private func displaysChanged() {
        looper.refreshDisplays()
        updateUI()
    }

    @objc private func toggleEnabled() { toggle("enabled") }
    @objc private func toggleDrag() { toggle("drag") }

    @objc private func toggleLogin() {
        let service = SMAppService.mainApp
        do {
            if service.status == .enabled {
                try service.unregister()
            } else {
                try service.register()
                if service.status == .requiresApproval { SMAppService.openSystemSettingsLoginItems() }
            }
        } catch {
            NSApp.activate(ignoringOtherApps: true)
            NSAlert(error: error).runModal()
            NSApp.hide(nil)
        }
        updateUI()
    }

    private func toggle(_ key: String) {
        defaults.set(!defaults.bool(forKey: key), forKey: key)
        apply()
    }

    private func apply() {
        if defaults.bool(forKey: "enabled") {
            looper.start(includingDrags: defaults.bool(forKey: "drag"))
        } else {
            looper.stop()
        }
        updateUI()
    }

    private func updateUI() {
        let enabled = defaults.bool(forKey: "enabled")
        let active = enabled && looper.ring != nil
        statusLine.title = !enabled ? localized("꺼짐", "Off")
            : active ? localized("작동 중", "Active") : localized("대기 중: 좌우로 놓인 모니터 2대가 필요합니다", "Waiting: needs two displays side by side")
        enabledItem.state = enabled ? .on : .off
        dragItem.state = defaults.bool(forKey: "drag") ? .on : .off
        loginItem.state = SMAppService.mainApp.status == .enabled ? .on : .off
        statusItem.button?.image = NSImage(
            systemSymbolName: "arrow.left.arrow.right.circle", accessibilityDescription: "LoopPointer")
        statusItem.button?.appearsDisabled = !active
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
