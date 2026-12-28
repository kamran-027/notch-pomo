import AppKit
import SwiftUI

final class NotchPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
}

@MainActor
final class NotchPanelController {
    private let timer: PomodoroTimer
    private let onQuit: () -> Void
    private var panel: NotchPanel?
    private var screenObserver: NSObjectProtocol?

    init(timer: PomodoroTimer, onQuit: @escaping () -> Void) {
        self.timer = timer
        self.onQuit = onQuit
    }

    func show() {
        let metrics = NotchMetrics.resolve()
        let panel = makePanel(frame: metrics.panelFrame)
        let hostingView = NSHostingView(
            rootView: NotchView(timer: timer, metrics: metrics, onQuit: onQuit)
        )
        hostingView.wantsLayer = true
        hostingView.layer?.backgroundColor = NSColor.clear.cgColor
        panel.contentView = hostingView

        panel.orderFrontRegardless()
        self.panel = panel

        screenObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.reposition()
            }
        }
    }

    func reposition() {
        guard let panel else { return }
        let metrics = NotchMetrics.resolve()
        panel.setFrame(metrics.panelFrame, display: true)
        if let hosting = panel.contentView as? NSHostingView<NotchView> {
            hosting.rootView = NotchView(timer: timer, metrics: metrics, onQuit: onQuit)
        }
    }

    func close() {
        if let screenObserver {
            NotificationCenter.default.removeObserver(screenObserver)
            self.screenObserver = nil
        }
        panel?.close()
        panel = nil
    }

    private func makePanel(frame: NSRect) -> NotchPanel {
        let panel = NotchPanel(
            contentRect: frame,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.isFloatingPanel = true
        panel.level = NSWindow.Level(rawValue: NSWindow.Level.mainMenu.rawValue + 3)
        panel.collectionBehavior = [
            .canJoinAllSpaces,
            .stationary,
            .ignoresCycle,
            .fullScreenAuxiliary
        ]
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.isMovableByWindowBackground = false
        panel.hidesOnDeactivate = false
        panel.acceptsMouseMovedEvents = true
        return panel
    }
}
