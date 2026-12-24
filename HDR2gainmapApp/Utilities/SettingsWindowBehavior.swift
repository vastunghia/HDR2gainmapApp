import SwiftUI
import AppKit

/// What the Settings window adds to the standard one: it stays above the main window, so that the effect
/// of a change can be watched, and Esc closes it. The key monitor sees the whole app's events: it acts
/// on this window's only.
private struct SettingsWindowBehavior: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView { Helper() }
    func updateNSView(_ nsView: NSView, context: Context) {}

    final class Helper: NSView {
        private var monitor: Any?

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            if let monitor { NSEvent.removeMonitor(monitor) }
            monitor = nil
            guard let window else { return }
            window.level = .floating
            monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak window] event in
                guard event.keyCode == 53, let window, event.window === window else { return event }   // 53 = Esc
                window.performClose(nil)
                return nil
            }
        }
    }
}

extension View {
    func settingsWindowBehavior() -> some View { background(SettingsWindowBehavior()) }
}
