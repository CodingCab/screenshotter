import Cocoa

enum ScreenCapture {
    static var hasPermission: Bool { CGPreflightScreenCaptureAccess() }

    static func requestPermission() {
        CGRequestScreenCaptureAccess()
    }

    /// Captures the display the mouse is on, PNG to the clipboard, with the camera sound.
    static func captureDisplayUnderMouse(completion: @escaping (Bool) -> Void) {
        let mouse = NSEvent.mouseLocation
        guard let primary = NSScreen.screens.first else { completion(false); return }
        let screen = NSScreen.screens.first { $0.frame.contains(mouse) } ?? NSScreen.main ?? primary

        // screencapture -R takes global points with the origin at the primary display's top-left;
        // NSScreen frames have their origin at the primary display's bottom-left.
        let f = screen.frame
        let x = Int(f.origin.x.rounded())
        let y = Int((primary.frame.height - (f.origin.y + f.height)).rounded())
        let rect = "\(x),\(y),\(Int(f.width.rounded())),\(Int(f.height.rounded()))"

        DispatchQueue.global(qos: .userInitiated).async {
            let process = Process()
            process.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
            process.arguments = ["-c", "-R", rect]
            do {
                try process.run()
                process.waitUntilExit()
                let ok = process.terminationStatus == 0
                DispatchQueue.main.async { completion(ok) }
            } catch {
                DispatchQueue.main.async { completion(false) }
            }
        }
    }
}
