#if DEBUG
import AppKit
import SwiftUI

// DEBUG-only helpers for screenshot runs: launch arguments that open a screen,
// and placing a window on the built-in display without taking focus, so a
// capture run never disturbs the main screen or the frontmost app.
@MainActor
public enum DebugCapture {
    /// Set once `--show-port` has been applied, so it only fires on first open.
    public static var didShowPort = false

    /// The value after `flag` in the launch arguments, or nil when absent.
    public static func argument(after flag: String) -> String? {
        let arguments = ProcessInfo.processInfo.arguments
        guard let index = arguments.firstIndex(of: flag), index + 1 < arguments.count else { return nil }
        return arguments[index + 1]
    }

    /// Centres `window` on the built-in display and orders it in without
    /// activating the app. Logs and leaves it closed when there is none.
    public static func showOnBuiltInDisplay(_ window: NSWindow, label: String) {
        let screenNumberKey = NSDeviceDescriptionKey("NSScreenNumber")
        let builtIn = NSScreen.screens.first { screen in
            guard let id = screen.deviceDescription[screenNumberKey] as? CGDirectDisplayID else { return false }
            return CGDisplayIsBuiltin(id) != 0
        }
        guard let builtIn else {
            NSLog("WhatPort capture: no built-in display; not opening %@", label)
            return
        }
        let visible = builtIn.visibleFrame
        let size = window.frame.size
        window.setFrameOrigin(NSPoint(x: visible.midX - size.width / 2, y: visible.midY - size.height / 2))
        window.orderFrontRegardless()
        NSLog("WhatPort capture: opened %@ on %@ as window %d", label, builtIn.localizedName, window.windowNumber)
    }
}
/// `--log-layout`: logs a view's global y and height whenever either
/// changes, so card movement during live polling can be measured.
private struct DebugLayoutLog: ViewModifier {
    let label: String

    func body(content: Content) -> some View {
        content.background(
            GeometryReader { proxy in
                let frame = proxy.frame(in: .global)
                Color.clear
                    .onAppear { log(frame) }
                    .onChange(of: frame) { _, newFrame in log(newFrame) }
            }
        )
    }

    private func log(_ frame: CGRect) {
        NSLog("WhatPort layout: %@ y=%.1f h=%.1f", label, frame.minY, frame.height)
    }
}

public extension View {
    @ViewBuilder
    func debugLayoutLog(_ label: String) -> some View {
        if ProcessInfo.processInfo.arguments.contains("--log-layout") {
            modifier(DebugLayoutLog(label: label))
        } else {
            self
        }
    }
}
#endif
