import SwiftUI
import AppKit

/// What the user enters in the folder panel of an export of several images.
@MainActor
@Observable
final class ExportPanelInput {
    var suffix: String
    init(suffix: String) { self.suffix = suffix }
}

/// Lower part of that panel: the filename suffix, and the format the images are written in.
struct ExportPanelAccessory: View {
    @Bindable var input: ExportPanelInput
    /// Output file name of the first image with a given suffix.
    let example: (String) -> String

    // Observed so that the format follows a change made in Settings while the panel is open.
    @AppStorage("heicExportQuality") private var quality = HDRProcessor.ExportOptions.defaultQuality
    @AppStorage("gainMapSubsampleFactor") private var subsampleFactor = 1
    @AppStorage("gainMapRGB") private var rgbGainMap = true
    @AppStorage("appleNativeMatch") private var appleNativeMatch = false

    var body: some View {
        Grid(alignment: .leadingFirstTextBaseline, horizontalSpacing: 10, verticalSpacing: 10) {
            GridRow {
                Text("Filename suffix:")
                    .gridColumnAlignment(.trailing)
                HStack(spacing: 12) {
                    TextField("Filename suffix", text: $input.suffix, prompt: Text("None"))
                        .labelsHidden()
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 150)
                    Text(example(input.suffix))
                        .font(.callout)
                        .foregroundStyle(Color.detailText)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
            }
            GridRow {
                Text("Format:")
                HStack(spacing: 12) {
                    Text(format)
                    Spacer()
                    Button("Settings…", action: Self.openSettings)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .frame(width: 560)
    }

    private var format: String {
        let q = String(format: "quality %.2f", quality)
        if appleNativeMatch { return "HEIC, iPhone HDR photo format, \(q)" }
        return "HEIC, \(rgbGainMap ? "RGB" : "monochrome") gain map, "
            + "\(subsampleFactor == 2 ? "half" : "full") resolution, \(q)"
    }

    /// `SettingsLink` needs a SwiftUI scene, which a panel is not: this uses the app menu's own item.
    private static func openSettings() {
        SettingsPane.export.select()
        guard let menu = NSApp.mainMenu?.items.first?.submenu,
              let index = menu.items.firstIndex(where: { $0.keyEquivalent == "," }) else { return }
        menu.performActionForItem(at: index)
    }
}
