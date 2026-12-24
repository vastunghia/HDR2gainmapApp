import SwiftUI
import AppKit

/// Native NSWindow controller for the tone-mapping help panel. Mirrors
/// `ClippingLegendWindowController`: a non-modal auxiliary window the user can keep open while
/// adjusting the sliders. The content is static, so it needs no view model.
class TonemapHelpWindowController: NSWindowController {

    convenience init() {
        let screen = NSApp.mainWindow?.screen ?? NSScreen.main
        let availableHeight = (screen?.visibleFrame.height ?? 1000) - 40
        let defaultHeight: CGFloat = min(680, availableHeight)

        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 460, height: defaultHeight),
            styleMask: [.titled, .closable, .resizable, .miniaturizable],
            backing: .buffered,
            defer: false
        )

        window.title = "Understanding the Tone-Mapping Controls"
        window.isReleasedWhenClosed = false
        window.hidesOnDeactivate = false
        window.minSize = NSSize(width: 420, height: 460)

        // Position near the main window (to its right), else centered.
        if let mainWindow = NSApp.mainWindow {
            let mainFrame = mainWindow.frame
            let newOrigin = NSPoint(x: mainFrame.maxX + 20, y: mainFrame.maxY - defaultHeight)
            window.setFrameOrigin(newOrigin)
        } else {
            window.center()
        }

        self.init(window: window)
        window.contentView = NSHostingView(rootView: TonemapHelpView())
    }

    func show() {
        window?.makeKeyAndOrderFront(nil)
    }

    func hide() {
        window?.orderOut(nil)
    }
}

/// Static explanatory content for the tone-mapping parameters. Kept in sync with the
/// "Adjusting the SDR image" section of docs/GUIDE.md.
struct TonemapHelpView: View {

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {

                intro

                Divider()

                section(
                    "Source Headroom",
                    """
                    This is the main control: the brightness level that becomes white in the SDR image. \
                    Anything brighter clips.

                    • **Lower values** give a brighter SDR image, but more pixels clip and the highlights \
                    lose detail.

                    • **Higher values** keep the highlights, but the SDR image gets darker.

                    With a full-resolution gain map, which is the default, clipping costs detail only in \
                    the SDR image. With a half-resolution one, heavy clipping also makes the highlights of \
                    the HDR version less accurate.
                    """
                )

                section(
                    "Peak Max, Percentile and Direct",
                    """
                    These are three ways to set the same value. The same Source Headroom always gives the \
                    same image, so use the method you find easiest.

                    • **Peak Max** sets it from the peak brightness of the image and a ratio.
                    • **Percentile** sets it from the share of the brightest pixels that may go above white.
                    • **Direct** lets you set the value itself.
                    """
                )

                section(
                    "Auto",
                    """
                    Auto finds the brightest SDR image that keeps clipping within the *Auto clipping limit* \
                    chosen in Settings (1% by default). The limit applies to each color channel separately, \
                    because a single clipped channel can tint the highlights.

                    The result goes into the method you are using, so you can adjust it from there. \
                    **Auto for All Images**, in the menu next to the button, does the same for the whole folder.
                    """
                )

                section(
                    "Target Headroom",
                    """
                    Leave this at **1.0**, the value for a normal SDR image. Other values are for \
                    deliberately extreme looks.
                    """
                )
            }
            .padding(24)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var intro: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Tone-Mapping Controls")
                .font(.title3.weight(.bold))
            Text("""
                 An exported file holds an SDR image and a *gain map*. An HDR display combines the two to \
                 show the HDR version; an SDR display shows the SDR image alone. These controls decide how \
                 that SDR image looks.
                 """)
            .font(.callout)
            .foregroundStyle(Color.detailText)
        }
    }

    private func section(_ title: String, _ body: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.headline)
            Text(Self.attributed(body))
                .font(.callout)
                .foregroundStyle(Color.detailText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Parses inline markdown (**bold**, *italic*) while preserving the original line breaks and
    /// whitespace, so the multi-line bodies with "•" bullets lay out as written.
    private static func attributed(_ s: String) -> AttributedString {
        (try? AttributedString(
            markdown: s,
            options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace)
        )) ?? AttributedString(s)
    }
}
