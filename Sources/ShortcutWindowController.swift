import Cocoa

final class ShortcutWindowController: NSWindowController, NSWindowDelegate {
    private let hint = NSTextField(labelWithString: "Press the keys you want")
    private let display = NSTextField(labelWithString: "")
    private var monitor: Any?
    private var captured: Shortcut?

    /// Returns false when the shortcut was refused (taken by macOS or another app).
    var onSave: ((Shortcut) -> Bool)?
    var onClear: (() -> Void)?

    init(current: Shortcut?) {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 340, height: 170),
            styleMask: [.titled, .closable],
            backing: .buffered,
            defer: false
        )
        window.title = "Set Shortcut"
        window.level = .floating
        window.isReleasedWhenClosed = false
        super.init(window: window)
        window.delegate = self
        captured = current
        buildContent()
        display.stringValue = current?.label ?? "None"
    }

    required init?(coder: NSCoder) { fatalError("not used") }

    private func buildContent() {
        hint.alignment = .center
        hint.textColor = .secondaryLabelColor
        display.alignment = .center
        display.font = NSFont.systemFont(ofSize: 28, weight: .medium)

        let save = NSButton(title: "Save", target: self, action: #selector(save(_:)))
        save.keyEquivalent = "\r"
        let clear = NSButton(title: "Clear", target: self, action: #selector(clear(_:)))
        let buttons = NSStackView(views: [clear, save])
        buttons.orientation = .horizontal
        buttons.spacing = 12

        let stack = NSStackView(views: [hint, display, buttons])
        stack.orientation = .vertical
        stack.alignment = .centerX
        stack.spacing = 14
        stack.edgeInsets = NSEdgeInsets(top: 20, left: 20, bottom: 20, right: 20)
        stack.translatesAutoresizingMaskIntoConstraints = false

        let content = NSView()
        window?.contentView = content
        content.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: content.topAnchor),
            stack.bottomAnchor.constraint(equalTo: content.bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: content.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: content.trailingAnchor),
        ])
    }

    func show() {
        window?.center()
        NSApp.activate(ignoringOtherApps: true)
        window?.makeKeyAndOrderFront(nil)
        if monitor == nil {
            monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
                guard let self = self, self.window?.isKeyWindow == true else { return event }
                return self.handle(event)
            }
        }
    }

    private func handle(_ event: NSEvent) -> NSEvent? {
        if event.keyCode == 53 { // Escape
            close()
            return nil
        }
        let mods = event.modifierFlags.intersection([.command, .option, .control, .shift])
        let isFunctionKey = Shortcut.functionKeyNames[event.keyCode] != nil
        if !isFunctionKey && mods.isDisjoint(with: [.command, .option, .control]) {
            hint.stringValue = "Add ⌘, ⌥ or ⌃ — or use an F-key"
            hint.textColor = .secondaryLabelColor
            return event
        }
        guard let name = Shortcut.keyName(for: event) else { return event }
        let shortcut = Shortcut(
            keyCode: event.keyCode,
            modifiers: mods.rawValue,
            label: Shortcut.modifierSymbols(mods) + name
        )
        captured = shortcut
        display.stringValue = shortcut.label
        display.textColor = .labelColor
        hint.stringValue = "Press Save to keep it"
        hint.textColor = .secondaryLabelColor
        return nil
    }

    @objc private func save(_ sender: Any?) {
        guard let shortcut = captured else {
            close()
            return
        }
        if onSave?(shortcut) == true {
            close()
        } else {
            hint.stringValue = "Taken by macOS or another app — try another"
            hint.textColor = .systemRed
            display.textColor = .systemRed
        }
    }

    @objc private func clear(_ sender: Any?) {
        onClear?()
        close()
    }

    func windowWillClose(_ notification: Notification) {
        if let monitor = monitor {
            NSEvent.removeMonitor(monitor)
            self.monitor = nil
        }
    }
}
