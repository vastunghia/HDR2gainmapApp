import SwiftUI
import AppKit

/// Routes left/right arrow keys to callbacks, mirroring `EscapeToClose`'s local-monitor approach.
/// Does not steal the arrow keys while the user is editing text (e.g. the filename-suffix field) or
/// while a slider / segmented control has the keyboard focus, where they move the cursor or the value.
/// `isActive` limits it to the caller's own windows: a local monitor sees the whole app's key events.
struct ArrowKeyNavigation: ViewModifier {
    let isActive: (NSWindow?) -> Bool
    let onLeft: () -> Void
    let onRight: () -> Void

    @State private var monitor: Any?

    func body(content: Content) -> some View {
        content
            .onAppear {
                monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
                    guard isActive(event.window) else { return event }
                    // Let text fields/views handle arrows themselves (NSTextField uses an
                    // NSTextView field editor; both are NSText subclasses), and focused controls too.
                    let responder = event.window?.firstResponder
                    if responder is NSText || responder is NSSlider || responder is NSSegmentedControl {
                        return event
                    }
                    switch event.keyCode {
                    case 123: onLeft();  return nil  // left arrow
                    case 124: onRight(); return nil  // right arrow
                    default:  return event
                    }
                }
            }
            .onDisappear {
                if let m = monitor {
                    NSEvent.removeMonitor(m)
                    monitor = nil
                }
            }
    }
}

extension View {
    func arrowKeyNavigation(isActive: @escaping (NSWindow?) -> Bool,
                            onLeft: @escaping () -> Void, onRight: @escaping () -> Void) -> some View {
        modifier(ArrowKeyNavigation(isActive: isActive, onLeft: onLeft, onRight: onRight))
    }
}
