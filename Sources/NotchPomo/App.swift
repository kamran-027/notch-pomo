import AppKit

@main
struct NotchPomoEntry {
    @MainActor
    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.accessory)
        app.run()
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let timer = PomodoroTimer()
    private var panelController: NotchPanelController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let controller = NotchPanelController(timer: timer) {
            NSApp.terminate(nil)
        }
        controller.show()
        panelController = controller
    }

    func applicationWillTerminate(_ notification: Notification) {
        timer.shutdown()
        panelController?.close()
    }
}
