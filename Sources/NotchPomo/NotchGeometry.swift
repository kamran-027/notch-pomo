import AppKit

/// Computes physical notch metrics (or a clean top-center pill fallback on non-notch displays).
struct NotchMetrics: Equatable {
    let screenFrame: NSRect
    let hasNotch: Bool
    /// Physical width of the camera housing cutout (or compact pill width when there is no notch).
    let notchWidth: CGFloat
    /// Physical height of the notch / menu bar strip.
    let notchHeight: CGFloat

    /// Horizontal space reserved on each side of the notch in the collapsed state.
    let collapsedWingWidth: CGFloat = 76
    /// Total panel canvas width (always fits the expanded card + ambient glow cleanly without resizing jitter).
    static let panelWidth: CGFloat = 490
    /// Total panel canvas height (fits the expanded card + soft shadow comfortably).
    static let panelHeight: CGFloat = 240

    var collapsedWidth: CGFloat {
        hasNotch ? (notchWidth + collapsedWingWidth * 2) : 168
    }

    var collapsedHeight: CGFloat {
        hasNotch ? notchHeight : 32
    }

    var expandedWidth: CGFloat {
        max(notchWidth + 236, 428)
    }

    var expandedHeight: CGFloat {
        notchHeight + 136
    }

    /// Fixed top-center window frame covering the largest (expanded) area.
    var panelFrame: NSRect {
        let x = screenFrame.midX - Self.panelWidth / 2
        let y = screenFrame.maxY - Self.panelHeight
        return NSRect(x: round(x), y: round(y), width: Self.panelWidth, height: Self.panelHeight)
    }

    static func resolve(for screen: NSScreen? = preferredScreen()) -> NotchMetrics {
        guard let screen else {
            return NotchMetrics(
                screenFrame: NSRect(x: 0, y: 0, width: 1440, height: 900),
                hasNotch: false,
                notchWidth: 0,
                notchHeight: 28
            )
        }

        let topInset = screen.safeAreaInsets.top
        if topInset > 0,
           let leftArea = screen.auxiliaryTopLeftArea,
           let rightArea = screen.auxiliaryTopRightArea {
            let computedNotchWidth = max(0, screen.frame.width - leftArea.width - rightArea.width)
            return NotchMetrics(
                screenFrame: screen.frame,
                hasNotch: computedNotchWidth > 40,
                notchWidth: computedNotchWidth,
                notchHeight: topInset
            )
        }

        let menuBarHeight = max(28, screen.frame.maxY - screen.visibleFrame.maxY)
        return NotchMetrics(
            screenFrame: screen.frame,
            hasNotch: false,
            notchWidth: 0,
            notchHeight: min(menuBarHeight, 34)
        )
    }

    /// Prefers a notched display (typically the MacBook built-in screen), otherwise falls back to main.
    static func preferredScreen() -> NSScreen? {
        if let notched = NSScreen.screens.first(where: { $0.safeAreaInsets.top > 0 }) {
            return notched
        }
        return NSScreen.main ?? NSScreen.screens.first
    }
}
