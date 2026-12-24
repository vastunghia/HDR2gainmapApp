import SwiftUI
import AppKit

extension Color {
    /// Color of small explanatory text (captions, hints, metadata labels). The system secondary and
    /// tertiary label colors fall below the 4.5:1 contrast minimum at these sizes (measured on this
    /// app's backgrounds: secondary 3.8:1 in light mode, tertiary 1.8–2.3:1 in both); this one stays
    /// above it in light and dark, and gets stronger with Increase Contrast.
    static let detailText = Color(nsColor: NSColor(name: nil) { appearance in
        switch appearance.bestMatch(from: [.aqua, .darkAqua, .accessibilityHighContrastAqua,
                                           .accessibilityHighContrastDarkAqua]) {
        case .darkAqua:                          return NSColor(white: 1, alpha: 0.62)
        case .accessibilityHighContrastDarkAqua: return NSColor(white: 1, alpha: 0.85)
        case .accessibilityHighContrastAqua:     return NSColor(white: 0, alpha: 0.85)
        default:                                 return NSColor(white: 0, alpha: 0.65)
        }
    })
}
