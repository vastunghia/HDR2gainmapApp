import SwiftUI

/// Formats a percentage with two significant digits (up to 6 decimals).
/// Examples: 23 -> "23%"; 5 -> "5.0%"; 0.45 -> "0.45%"; 0.00104 -> "0.0010%".
func formatPercentTwoSig(_ pct: Double) -> String {
    guard pct.isFinite, pct > 0 else { return "0%" }
    let decimals = min(max(1 - Int(log10(pct).rounded(.down)), 0), 6)
    return String(format: "%.\(decimals)f%%", pct)
}

extension View {
    /// From macOS 26 a segmented picker is only as wide as its labels: this makes it fill the space it is given,
    /// as it does by itself before.
    @ViewBuilder
    func segmentsFillWidth() -> some View {
        if #available(macOS 26.0, *) { buttonSizing(.flexible) } else { self }
    }
}

/// The tone-mapping controls of the selected photo: Source Headroom, Target Headroom (closed until asked
/// for) and Reset. Everything fits the smallest window without scrolling while Target Headroom is closed.
struct ControlPanel: View {
    let viewModel: MainViewModel
    let panelWidth: CGFloat

    @State private var showsTargetHeadroom = false

    var body: some View {
        ScrollView {
            if let image = viewModel.selectedImage {
                VStack(alignment: .leading, spacing: 0) {
                    SourceHeadroomSection(settings: image.settings, viewModel: viewModel)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                    Divider()
                    TargetHeadroomSection(settings: image.settings, viewModel: viewModel,
                                          isExpanded: $showsTargetHeadroom)
                    Divider()
                    Button("Reset to Defaults") { viewModel.resetToDefaults(image) }
                        .disabled(!viewModel.isCurrentImageValid || viewModel.isAutoTuning
                                  || !image.settings.isModifiedFromDefaults)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                }
                // New controls for each photo: a value being typed can't end up on the next one.
                .id(image.id)
            } else {
                Text("Select an image to adjust its tone-mapping parameters")
                    .font(.subheadline)
                    .foregroundStyle(Color.detailText)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(40)
            }
        }
        .frame(width: panelWidth)
        .background(Color(nsColor: .windowBackgroundColor))
    }
}

// MARK: - Source Headroom

private struct SourceHeadroomSection: View {
    @Bindable var settings: ProcessingSettings
    @Bindable var viewModel: MainViewModel

    private var isDisabled: Bool { !viewModel.isCurrentImageValid || viewModel.isAutoTuning }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 4) {
                Text("Source Headroom")
                    .font(.headline)
                Button {
                    HelpBook.open(.adjustingTheSDRImage)
                } label: {
                    Image(systemName: "questionmark.circle")
                        .frame(width: 20, height: 20)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.borderless)
                .accessibilityLabel("Tone-Mapping Help")
                .help("What do these tone-mapping controls do?")

                Spacer()
                autoControls
            }
            .frame(minHeight: 22)

            if viewModel.isAutoTuning && !viewModel.autoTuneCurrentFile.isEmpty {
                Text("Auto-tuning \(viewModel.autoTuneCurrentFile)…")
                    .font(.caption)
                    .foregroundStyle(Color.detailText)
                    .lineLimit(1)
                    .truncationMode(.middle)
            }

            Picker("Method", selection: Binding(
                get: { settings.sourceHeadroomMethod },
                set: { settings.sourceHeadroomMethod = $0; viewModel.debouncedRefreshPreview() }
            )) {
                ForEach(ProcessingSettings.SourceHeadroomMethod.allCases, id: \.self) { method in
                    Text(method.rawValue).tag(method)
                }
            }
            .pickerStyle(.segmented)
            .segmentsFillWidth()
            .labelsHidden()
            .disabled(isDisabled)

            // Whatever the method, a higher source headroom (right) compresses more of the highlights:
            // they keep their detail, and the image gets darker.
            parameter
                .disabled(isDisabled)

            if let note = viewModel.autoTuneNote {
                Text(note)
                    .font(.caption)
                    .foregroundStyle(Color.detailText)
            }
        }
    }

    @ViewBuilder
    private var autoControls: some View {
        if viewModel.isAutoTuning {
            if viewModel.autoTuneCurrentFile.isEmpty {
                ProgressView().controlSize(.small)   // one image
            } else {
                ProgressView(value: viewModel.autoTuneProgress)
                    .controlSize(.small)
                    .frame(width: 60)
            }
            Button("Cancel") { viewModel.cancelAutoTune() }
        } else {
            Menu("Auto") {
                Button("Auto for All \(viewModel.images.count) Images…") { viewModel.autoTuneAllImages() }
                    .disabled(viewModel.images.count <= 1)
                Divider()
                SettingsPaneButton(title: "Auto Settings…", pane: .general)
            } primaryAction: {
                viewModel.autoTuneSelectedImage()
            }
            .menuStyle(.button)
            .fixedSize()
            .accessibilityLabel("Auto")
            .disabled(!viewModel.isCurrentImageValid || viewModel.isExporting)
            .help("Find the brightest SDR image that keeps clipping within the limit set in Settings")
            .confirmationDialog(
                viewModel.autoTuneModifiedCount == 1 ? "1 image is already adjusted."
                    : "\(viewModel.autoTuneModifiedCount) images are already adjusted.",
                isPresented: $viewModel.showAutoTuneConfirmation
            ) {
                Button("Adjust All Images") { viewModel.startAutoTuneAll(includeModified: true) }
                Button("Skip Adjusted Images") { viewModel.startAutoTuneAll(includeModified: false) }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Auto would replace \(viewModel.autoTuneModifiedCount == 1 ? "its" : "their") Source Headroom.")
            }
        }
    }

    @ViewBuilder
    private var parameter: some View {
        switch settings.sourceHeadroomMethod {
        case .peakMax:
            // Reversed: the UI shows 1 − the stored ratio, so that right keeps more highlights.
            let ratio = binding(get: { 1 - Double(settings.tonemapRatio) },
                                set: { settings.tonemapRatio = Float(1 - $0) })
            ParameterSlider(title: "Tonemap Ratio", position: ratio, range: 0...1, value: ratio, valueRange: 0...1,
                            format: "%.2f", footer: .ends)
        case .percentile:
            ParameterSlider(title: "Percentile",
                            position: binding(get: { PercentileScale.position(of: Double(settings.percentile)) },
                                              set: { settings.percentile = Float(PercentileScale.percentile(at: $0)) }),
                            range: 0...1,
                            value: binding(get: { Double(settings.percentile) * 100 },
                                           set: { settings.percentile = Float($0 / 100) }),
                            valueRange: PercentileScale.range.lowerBound * 100 ... PercentileScale.range.upperBound * 100,
                            format: "%.3f%%", footer: .ends)
        case .direct:
            // From 1: the tone-mapping filter treats any lower source headroom as 1. Not set yet = the
            // measured headroom.
            let headroom = binding(get: { Double(settings.directSourceHeadroom ?? max(1, viewModel.measuredHeadroom)) },
                                   set: { settings.directSourceHeadroom = Float($0) })
            let range = 1...max(1, Double(viewModel.measuredHeadroom)) * 2
            ParameterSlider(title: "Value", position: headroom, range: range, value: headroom, valueRange: range,
                            format: "%.3f", footer: .ends)
        }
    }

    private func binding(get: @escaping () -> Double, set: @escaping (Double) -> Void) -> Binding<Double> {
        Binding(get: { get() }, set: { set($0); viewModel.debouncedRefreshPreview() })
    }
}

/// Percentile slider scale: most of the track is spent near 100%, where the useful values are.
private enum PercentileScale {
    static let range = 0.95...0.99999

    /// p = min + (max − min) · (1 − (1 − s^⅓)³), for a slider position s in 0…1.
    static func percentile(at position: Double) -> Double {
        let s = min(max(position, 0), 1)
        let p = range.lowerBound + (range.upperBound - range.lowerBound) * (1 - pow(1 - cbrt(s), 3))
        return min(max(p, range.lowerBound), range.upperBound)
    }

    static func position(of percentile: Double) -> Double {
        // Float noise must not keep the thumb from reaching the ends.
        if percentile <= range.lowerBound + 1e-6 { return 0 }
        if percentile >= range.upperBound - 1e-6 { return 1 }
        let normalized = (percentile - range.lowerBound) / (range.upperBound - range.lowerBound)
        return pow(1 - cbrt(1 - normalized), 3)
    }
}

// MARK: - Target Headroom

private struct TargetHeadroomSection: View {
    let settings: ProcessingSettings
    let viewModel: MainViewModel
    @Binding var isExpanded: Bool

    private var target: Double { Double(settings.targetHeadroom ?? ProcessingSettings.defaultTargetHeadroom) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                isExpanded.toggle()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 10, weight: .semibold))
                        .rotationEffect(.degrees(isExpanded ? 90 : 0))
                        .frame(width: 10)
                    Text("Target Headroom")
                        .font(.headline)
                    Spacer()
                    Text(target == 1 ? "1.0 (default)" : String(format: "%.2f", target))
                        .font(.subheadline)
                        .foregroundStyle(Color.detailText)
                        .monospacedDigit()
                }
                .padding(.horizontal, 16)
                .frame(height: 36)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityValue(isExpanded ? "Expanded" : "Collapsed")

            if isExpanded {
                let range = 0.1...max(1, Double(viewModel.measuredHeadroom)) * 2
                ParameterSlider(title: "Value",
                                position: binding(snappingWithin: (range.upperBound - range.lowerBound) * 0.005),
                                range: range, value: binding(snappingWithin: 0), valueRange: range,
                                format: "%.3f", footer: .note("Leave at 1 for a normal SDR image"))
                    .disabled(!viewModel.isCurrentImageValid || viewModel.isAutoTuning)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 12)
            }
        }
    }

    /// The slider snaps to 1, the default, which could hardly be hit otherwise.
    private func binding(snappingWithin distance: Double) -> Binding<Double> {
        Binding(get: { target }, set: {
            settings.setTargetHeadroom(abs($0 - 1) <= distance ? 1 : Float($0))
            viewModel.debouncedRefreshPreview()
        })
    }
}

// MARK: - Parameter Slider

/// A slider with its name, its value in a field that can be typed in, and what its ends mean.
private struct ParameterSlider: View {
    enum Footer { case ends, note(String) }

    let title: String
    /// Slider position and range; `value` is what the field shows (another scale for the percentile).
    let position: Binding<Double>
    let range: ClosedRange<Double>
    let value: Binding<Double>
    let valueRange: ClosedRange<Double>
    let format: String
    let footer: Footer

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack {
                Text(title)
                    .font(.callout)
                Spacer()
                ValueField(title: title, value: value, range: valueRange, format: format)
            }
            Slider(value: position, in: range) { Text(title) }
                .labelsHidden()
                .accessibilityValue(String(format: format, value.wrappedValue))
            Group {
                switch footer {
                case .ends:
                    HStack {
                        Text("Brighter")
                        Spacer()
                        Text("Keeps highlights")
                    }
                case .note(let text):
                    Text(text)
                }
            }
            .font(.subheadline)
            .foregroundStyle(Color.detailText)
        }
    }
}

/// Numeric field: applies on Return or when it loses the focus, within `range`; anything that is not a
/// number is put back. Accepts both a point and a comma. Return also gives the arrows and M back to
/// the photos.
private struct ValueField: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let format: String

    @State private var text = ""
    @FocusState private var isFocused: Bool

    private var formatted: String { String(format: format, value) }

    var body: some View {
        TextField(title, text: $text)
            .textFieldStyle(.roundedBorder)
            .controlSize(.small)
            .multilineTextAlignment(.trailing)
            .monospacedDigit()
            .frame(width: 66)
            .labelsHidden()
            .focused($isFocused)
            .onSubmit { isFocused = false }
            .onExitCommand { text = formatted; isFocused = false }
            .onChange(of: isFocused) { if !isFocused { apply() } }
            .onAppear { text = formatted }
            .onChange(of: formatted) { text = formatted }
            .accessibilityLabel("\(title), exact value")
    }

    private func apply() {
        guard text != formatted else { return }
        let typed = text.replacingOccurrences(of: ",", with: ".")
            .trimmingCharacters(in: .whitespaces.union(CharacterSet(charactersIn: "%")))
        if let number = Double(typed), number.isFinite {
            value = min(max(number, range.lowerBound), range.upperBound)
        }
        text = formatted
    }
}

#Preview {
    ControlPanel(viewModel: MainViewModel(), panelWidth: 300)
        .frame(height: 800)
}
