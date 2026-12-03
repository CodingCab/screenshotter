import Foundation

final class Settings {
    private let defaults = UserDefaults.standard

    var shortcut: Shortcut? {
        get {
            defaults.data(forKey: "shortcut").flatMap { try? JSONDecoder().decode(Shortcut.self, from: $0) }
        }
        set {
            if let value = newValue, let data = try? JSONEncoder().encode(value) {
                defaults.set(data, forKey: "shortcut")
            } else {
                defaults.removeObject(forKey: "shortcut")
            }
        }
    }

    var shortcutConfigured: Bool {
        get { defaults.bool(forKey: "shortcutConfigured") }
        set { defaults.set(newValue, forKey: "shortcutConfigured") }
    }

    var loginConfigured: Bool {
        get { defaults.bool(forKey: "loginConfigured") }
        set { defaults.set(newValue, forKey: "loginConfigured") }
    }
}
