import SwiftUI
import AppKit

/// The panes of the Settings window. The open one is remembered (`storageKey`), and set by the commands
/// that lead to a specific pane.
enum SettingsPane: String {
    case general, export

    static let storageKey = "settingsPane"

    /// Makes this the pane shown when the window opens (or now, if it is open).
    func select() { UserDefaults.standard.set(rawValue, forKey: Self.storageKey) }
}

/// Opens Settings on a given pane (`SettingsLink` can only open the last one).
struct SettingsPaneButton: View {
    let title: String
    let pane: SettingsPane
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        Button(title) {
            pane.select()
            openSettings()
        }
    }
}

struct PreferencesView: View {
    @AppStorage(SettingsPane.storageKey) private var pane = SettingsPane.general

    var body: some View {
        TabView(selection: $pane) {
            GeneralSettingsPane()
                .tabItem { Label("General", systemImage: "gearshape") }
                .tag(SettingsPane.general)
            ExportSettingsPane()
                .tabItem { Label("Export", systemImage: "square.and.arrow.up") }
                .tag(SettingsPane.export)
        }
        .settingsWindowBehavior()
    }
}

// MARK: - General

private struct GeneralSettingsPane: View {
    /// Percent of pixels Auto may leave clipped in any single channel.
    @AppStorage("autoClipTolerancePercent") private var autoClipTolerancePercent = 1.0
    /// Percent of actual pixels: 100 = 1 image px : 1 point.
    @AppStorage("pixelPeepZoomLevel") private var pixelPeepZoomLevel = 200
    /// Look for a newer release on GitHub at launch, at most once a day.
    @AppStorage("automaticUpdateCheck") private var automaticUpdateCheck = true

    /// The stops of the slider; the middle one is the default.
    private static let autoClipValues: [Double] = [0.25, 0.5, 1.0, 2.0, 4.0]

    private var isDefault: Bool {
        autoClipTolerancePercent == 1.0 && pixelPeepZoomLevel == 200 && automaticUpdateCheck
    }

    var body: some View {
        SettingsPaneLayout(isDefault: isDefault, restoreDefaults: {
            autoClipTolerancePercent = 1.0
            pixelPeepZoomLevel = 200
            automaticUpdateCheck = true
        }) {
            Section {
                SettingsSlider(
                    title: "Auto clipping limit",
                    valueText: String(format: "%g%%", autoClipTolerancePercent),
                    value: Binding(
                        get: { Double(Self.autoClipValues.firstIndex(of: autoClipTolerancePercent) ?? 2) },
                        set: { autoClipTolerancePercent = Self.autoClipValues[Int($0.rounded())] }
                    ),
                    range: 0...Double(Self.autoClipValues.count - 1),
                    step: 1,
                    low: "Darker SDR image",
                    high: "Brighter SDR image",
                    caption: "Auto makes the SDR image as bright as it can with no more than this share of "
                        + "pixels clipped in any color channel."
                )
            }

            Section {
                SettingsChoice(title: "Zoom when clicking the image",
                               caption: "At 100%, one image pixel takes one point on the screen.",
                               selection: $pixelPeepZoomLevel,
                               options: [(100, "100%"), (200, "200%"), (400, "400%")])
            }

            Section {
                Toggle(isOn: $automaticUpdateCheck) {
                    SettingLabel("Check for updates automatically",
                                 caption: "Asks GitHub when the app opens, at most once a day.")
                }
                .accessibilityLabel("Check for updates automatically")
                HStack {
                    Text("Controluce \(UpdateChecker.currentVersion)")
                        .foregroundStyle(Color.detailText)
                    Spacer()
                    Button("Check Now") { UpdateChecker.checkManually() }
                }
            }
        }
    }
}

// MARK: - Export

private struct ExportSettingsPane: View {
    @AppStorage("heicExportQuality") private var quality = HDRProcessor.ExportOptions.defaultQuality
    /// 1 = full resolution, 2 = half.
    @AppStorage("gainMapSubsampleFactor") private var subsampleFactor = 1
    /// 3-channel (RGB) gain map instead of a luma (monochrome) one.
    @AppStorage("gainMapRGB") private var rgbGainMap = true
    /// Reproduces the structure of the iPhone's own HDR photos. Forces a luma gain map at half resolution:
    /// the two pickers then show the forced values, disabled; the stored choices are untouched and come
    /// back when this is turned off (`ExportOptions` applies the same rule).
    @AppStorage("appleNativeMatch") private var appleNativeMatch = false

    private var isDefault: Bool {
        quality == HDRProcessor.ExportOptions.defaultQuality && subsampleFactor == 1 && rgbGainMap && !appleNativeMatch
    }

    // One line each, so that a choice never moves the controls below.
    private var colorCaption: String {
        if appleNativeMatch { return "Set by the iPhone photo format." }
        return rgbGainMap ? "Keeps highlight colors accurate."
                          : "Smaller files, but highlight colors can drift."
    }

    private var resolutionCaption: String {
        if appleNativeMatch { return "Set by the iPhone photo format." }
        return subsampleFactor == 1 ? "Keeps fine detail in the highlights."
                                    : "Smaller files, but softer highlight detail."
    }

    var body: some View {
        SettingsPaneLayout(isDefault: isDefault, restoreDefaults: {
            quality = HDRProcessor.ExportOptions.defaultQuality
            subsampleFactor = 1
            rgbGainMap = true
            appleNativeMatch = false
        }) {
            Section {
                SettingsSlider(
                    title: "Quality",
                    valueText: String(format: "%.2f", quality),
                    value: $quality,
                    range: 0.5...1.0,
                    low: "Smaller files",
                    high: "Better quality"
                )
            }

            Section("Gain Map") {
                SettingsChoice(title: "Color", caption: colorCaption,
                               selection: appleNativeMatch ? .constant(false) : $rgbGainMap,
                               options: [(true, "RGB"), (false, "Monochrome")])
                    .disabled(appleNativeMatch)
                SettingsChoice(title: "Resolution", caption: resolutionCaption,
                               selection: appleNativeMatch ? .constant(2) : $subsampleFactor,
                               options: [(1, "Full"), (2, "Half")])
                    .disabled(appleNativeMatch)
            }

            Section {
                Toggle(isOn: $appleNativeMatch) {
                    SettingLabel("Match iPhone HDR photo format",
                                 caption: "Same file structure as iPhone photos, with an 8-bit SDR image. "
                                     + "Slightly lower quality; not needed to see HDR on Apple devices.")
                }
                .accessibilityLabel("Match iPhone HDR photo format")
            }
        }
    }
}

// MARK: - Building blocks

/// A pane: a grouped form as tall as its content (the window follows), and its own Restore Defaults.
private struct SettingsPaneLayout<Content: View>: View {
    let isDefault: Bool
    let restoreDefaults: () -> Void
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .trailing, spacing: 0) {
            Form { content }
                .formStyle(.grouped)
                .scrollDisabled(true)
                .fixedSize(horizontal: false, vertical: true)
            Button("Restore Defaults", action: restoreDefaults)
                .disabled(isDefault)
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
        }
        .frame(width: 540)
    }
}

/// Name of a setting with a short explanation under it.
private struct SettingLabel: View {
    let title: String
    let caption: String

    init(_ title: String, caption: String) {
        self.title = title
        self.caption = caption
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
            Text(caption)
                .font(.subheadline)
                .foregroundStyle(Color.detailText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// A choice among a few values, side by side.
private struct SettingsChoice<Value: Hashable>: View {
    let title: String
    let caption: String
    @Binding var selection: Value
    let options: [(value: Value, name: String)]

    var body: some View {
        LabeledContent {
            Picker(title, selection: $selection) {
                ForEach(options, id: \.value) { Text($0.name).tag($0.value) }
            }
            .pickerStyle(.segmented)
            .segmentsFillWidth()
            .labelsHidden()
            .frame(width: 200, alignment: .trailing)
        } label: {
            SettingLabel(title, caption: caption)
        }
    }
}

/// A slider that says what its ends do.
private struct SettingsSlider: View {
    let title: String
    let valueText: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    var step: Double?
    let low: String
    let high: String
    var caption: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                Spacer()
                Text(valueText).monospacedDigit()
            }
            .accessibilityHidden(true)   // the slider reads them

            Group {
                if let step {
                    Slider(value: $value, in: range, step: step) { Text(title) }
                } else {
                    Slider(value: $value, in: range) { Text(title) }
                }
            }
            .labelsHidden()
            .accessibilityValue(valueText)

            HStack {
                Text(low)
                Spacer()
                Text(high)
            }
            .font(.subheadline)
            .foregroundStyle(Color.detailText)

            if let caption {
                Text(caption)
                    .font(.subheadline)
                    .foregroundStyle(Color.detailText)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 2)
            }
        }
    }
}
