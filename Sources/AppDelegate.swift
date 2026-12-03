import Cocoa
import ServiceManagement

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private let hotKey = HotKeyManager()
    private let settings = Settings()
    private var shortcutWindow: ShortcutWindowController?

    private let idleImage = NSImage(systemSymbolName: "camera", accessibilityDescription: "Screenshotter")
    private let firedImage = NSImage(systemSymbolName: "camera.fill", accessibilityDescription: "Screenshotter")

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = statusItem.button {
            button.image = idleImage
            button.target = self
            button.action = #selector(statusItemClicked(_:))
            button.sendAction(on: [.leftMouseUp, .rightMouseUp])
            button.toolTip = "Click: screenshot to clipboard. Right-click: options."
        }

        hotKey.onPress = { [weak self] in self?.takeScreenshot() }

        if !settings.shortcutConfigured {
            settings.shortcut = Shortcut.defaultShortcut
            settings.shortcutConfigured = true
        }
        if let shortcut = settings.shortcut {
            hotKey.register(shortcut)
        }

        if !settings.loginConfigured {
            _ = try? SMAppService.mainApp.register()
            settings.loginConfigured = true
        }

        if !ScreenCapture.hasPermission {
            ScreenCapture.requestPermission()
        }
    }

    // MARK: - Status item

    @objc private func statusItemClicked(_ sender: Any?) {
        if NSApp.currentEvent?.type == .rightMouseUp {
            showMenu()
        } else {
            takeScreenshot()
        }
    }

    private func showMenu() {
        let menu = NSMenu()

        let title = settings.shortcut.map { "Take Screenshot    \($0.label)" } ?? "Take Screenshot"
        let take = NSMenuItem(title: title, action: #selector(takeScreenshotFromMenu(_:)), keyEquivalent: "")
        take.target = self
        menu.addItem(take)

        menu.addItem(.separator())

        let shortcut = NSMenuItem(title: "Set Shortcut…", action: #selector(openShortcutWindow(_:)), keyEquivalent: "")
        shortcut.target = self
        menu.addItem(shortcut)

        let login = NSMenuItem(title: "Start at Login", action: #selector(toggleLogin(_:)), keyEquivalent: "")
        login.target = self
        login.state = SMAppService.mainApp.status == .enabled ? .on : .off
        menu.addItem(login)

        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Quit Screenshotter", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))

        statusItem.menu = menu
        statusItem.button?.performClick(nil)
        statusItem.menu = nil
    }

    // MARK: - Actions

    @objc private func takeScreenshotFromMenu(_ sender: Any?) {
        takeScreenshot()
    }

    private func takeScreenshot() {
        guard ScreenCapture.hasPermission else {
            ScreenCapture.requestPermission()
            showPermissionAlert()
            return
        }
        ScreenCapture.captureDisplayUnderMouse { [weak self] ok in
            guard let self = self else { return }
            if ok {
                self.blink()
            } else {
                self.showCaptureFailedAlert()
            }
        }
    }

    private func blink() {
        guard let button = statusItem.button else { return }
        button.image = firedImage
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { [weak self] in
            self?.statusItem.button?.image = self?.idleImage
        }
    }

    @objc private func openShortcutWindow(_ sender: Any?) {
        let controller = ShortcutWindowController(current: settings.shortcut)
        controller.onSave = { [weak self] shortcut in
            guard let self = self else { return false }
            let previous = self.settings.shortcut
            if self.hotKey.register(shortcut) {
                self.settings.shortcut = shortcut
                return true
            }
            if let previous = previous {
                self.hotKey.register(previous)
            }
            return false
        }
        controller.onClear = { [weak self] in
            self?.hotKey.unregister()
            self?.settings.shortcut = nil
        }
        shortcutWindow = controller
        controller.show()
    }

    @objc private func toggleLogin(_ sender: Any?) {
        let service = SMAppService.mainApp
        do {
            if service.status == .enabled {
                try service.unregister()
            } else {
                try service.register()
            }
        } catch {
            let alert = NSAlert()
            alert.messageText = "Could not change Start at Login"
            alert.informativeText = error.localizedDescription
            NSApp.activate(ignoringOtherApps: true)
            alert.runModal()
        }
    }

    // MARK: - Alerts

    private func showPermissionAlert() {
        let alert = NSAlert()
        alert.messageText = "Screen Recording permission needed"
        alert.informativeText = "Allow Screenshotter under System Settings → Privacy & Security → Screen Recording, then click the camera again."
        alert.addButton(withTitle: "Open System Settings")
        alert.addButton(withTitle: "Later")
        NSApp.activate(ignoringOtherApps: true)
        if alert.runModal() == .alertFirstButtonReturn,
           let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture") {
            NSWorkspace.shared.open(url)
        }
    }

    private func showCaptureFailedAlert() {
        let alert = NSAlert()
        alert.messageText = "Screenshot failed"
        alert.informativeText = "macOS refused the capture. Check Screen Recording permission for Screenshotter."
        NSApp.activate(ignoringOtherApps: true)
        alert.runModal()
    }
}
