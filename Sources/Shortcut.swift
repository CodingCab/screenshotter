import Cocoa

struct Shortcut: Codable, Equatable {
    var keyCode: UInt16
    var modifiers: UInt
    var label: String

    var flags: NSEvent.ModifierFlags { NSEvent.ModifierFlags(rawValue: modifiers) }

    static let defaultShortcut = Shortcut(
        keyCode: 1, // S
        modifiers: NSEvent.ModifierFlags([.control, .option, .command]).rawValue,
        label: "⌃⌥⌘S"
    )

    static let functionKeyNames: [UInt16: String] = [
        122: "F1", 120: "F2", 99: "F3", 118: "F4", 96: "F5", 97: "F6", 98: "F7",
        100: "F8", 101: "F9", 109: "F10", 103: "F11", 111: "F12", 105: "F13",
        107: "F14", 113: "F15", 106: "F16", 64: "F17", 79: "F18", 80: "F19", 90: "F20",
    ]

    static let specialKeyNames: [UInt16: String] = [
        49: "Space", 36: "↩", 48: "⇥", 51: "⌫", 117: "⌦",
        123: "←", 124: "→", 125: "↓", 126: "↑",
        115: "↖", 119: "↘", 116: "⇞", 121: "⇟",
    ]

    static func keyName(for event: NSEvent) -> String? {
        if let name = functionKeyNames[event.keyCode] { return name }
        if let name = specialKeyNames[event.keyCode] { return name }
        guard let c = event.charactersIgnoringModifiers?.first,
              c.isLetter || c.isNumber || c.isPunctuation || c.isSymbol else { return nil }
        return String(c).uppercased()
    }

    static func modifierSymbols(_ flags: NSEvent.ModifierFlags) -> String {
        var s = ""
        if flags.contains(.control) { s += "⌃" }
        if flags.contains(.option) { s += "⌥" }
        if flags.contains(.shift) { s += "⇧" }
        if flags.contains(.command) { s += "⌘" }
        return s
    }
}
