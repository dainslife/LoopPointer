import AppKit
import ServiceManagement

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let looper = PointerLooper()
    private let defaults = UserDefaults.standard
    private var statusItem: NSStatusItem!

    private let enabledItem = NSMenuItem(title: "", action: #selector(toggleEnabled), keyEquivalent: "")
    private let dragItem = NSMenuItem(title: "Loop While Dragging", action: #selector(toggleDrag), keyEquivalent: "")
    private let loginItem = NSMenuItem(title: "Launch at Login", action: #selector(toggleLogin), keyEquivalent: "")

    func applicationDidFinishLaunching(_ notification: Notification) {
        defaults.register(defaults: ["enabled": true, "drag": false])

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.button?.image = Logo.menuBarImage()
        let menu = NSMenu()
        menu.delegate = self
        for item in [enabledItem, dragItem, loginItem] {
            item.target = self
            menu.addItem(item)
        }
        menu.addItem(.separator())
        menu.addItem(withTitle: "Quit LoopPointer", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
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
        apply()
    }

    @objc private func toggleEnabled() { toggle("enabled") }
    @objc private func toggleDrag() { toggle("drag") }

    @objc private func toggleLogin() {
        let service = SMAppService.mainApp
        do {
            if service.status == .enabled {
                try service.unregister()
            } else if service.status == .requiresApproval {
                SMAppService.openSystemSettingsLoginItems()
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
        // 켜고 끄는 체크박스가 지금 상태도 함께 말해 준다.
        enabledItem.title = !enabled ? "You're not looping"
            : active ? "You're looping now" : "You'll loop with two side-by-side displays"
        enabledItem.state = enabled ? .on : .off
        enabledItem.toolTip = "Hold ⌥ to stop at the edge for a moment"
        dragItem.state = defaults.bool(forKey: "drag") ? .on : .off
        let login = SMAppService.mainApp.status
        loginItem.title = login == .requiresApproval ? "Launch at Login (needs approval)" : "Launch at Login"
        loginItem.state = login == .enabled ? .on : login == .requiresApproval ? .mixed : .off
        statusItem.button?.appearsDisabled = !active
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
