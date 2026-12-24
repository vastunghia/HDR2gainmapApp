import SwiftUI
import AppKit

/// Window toolbar of the main view: which view the preview shows, Compare, and Export. Every item is
/// also a menu command (`SessionCommands.swift`).
struct MainToolbar: ToolbarContent {
    let viewModel: MainViewModel

    var body: some ToolbarContent {
        ToolbarItem(placement: .principal) {
            HStack(spacing: 8) {
                // No segment is selected in Compare; choosing one goes back to that single view.
                PreviewModeControl(selection: viewModel.isComparison ? nil : viewModel.previewMode,
                                   onSelect: { viewModel.showSingleView($0) })
                    .fixedSize()

                Toggle(isOn: Binding(get: { viewModel.isComparison },
                                     set: { viewModel.toggleComparison($0) })) {
                    Label("Compare", systemImage: "rectangle.split.2x1")
                        .labelStyle(.iconOnly)
                }
                .toggleStyle(.button)
                .help("Compare two views side by side")
            }
            .disabled(!viewModel.canChangeView)
        }

        if #available(macOS 26.0, *) {
            // The button has its own background: no glass behind it.
            exportItem.sharedBackgroundVisibility(.hidden)
        } else {
            exportItem
        }
    }

    private var exportItem: some ToolbarContent {
        ToolbarItem(placement: .primaryAction) {
            ExportButton(canExportImage: viewModel.isCurrentImageValid,
                         exportImage: { viewModel.exportCurrentImage() }) { exportItems }
                .disabled(!viewModel.acceptsCommands)
        }
    }

    @ViewBuilder
    private var exportItems: some View {
        Button("Export Image…") { viewModel.exportCurrentImage() }
            .disabled(!viewModel.isCurrentImageValid)
        Button(viewModel.exportMarkedTitle) { viewModel.exportMarkedImages() }
            .disabled(viewModel.markedImages.isEmpty)
        Button(viewModel.exportAllTitle) { viewModel.exportAllImages() }
        Divider()
        SettingsPaneButton(title: "Export Settings…", pane: .export)
    }
}

/// The toolbar's one prominent item: click = export the current image, arrow = the rest. Drawn here
/// because macOS 15 toolbars ignore `.borderedProminent`.
private struct ExportButton<Items: View>: View {
    let canExportImage: Bool
    let exportImage: () -> Void
    @ViewBuilder let items: () -> Items

    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.controlActiveState) private var windowState

    private var isActive: Bool { windowState != .inactive }

    var body: some View {
        HStack(spacing: 0) {
            Button(action: exportImage) {
                Text("Export")
                    .padding(.leading, 12)
                    .padding(.trailing, 10)
                    .frame(height: 28)
                    .contentShape(Rectangle())
            }
            .disabled(!canExportImage)
            .help("Export the current image")
            .accessibilityLabel("Export")

            Rectangle()
                .fill(.primary.opacity(0.35))
                .frame(width: 1, height: 16)

            Menu(content: items) {
                Label("Export Options", systemImage: "chevron.down")
                    .labelStyle(.iconOnly)
                    .font(.system(size: 10, weight: .semibold))
                    .frame(width: 26, height: 28)
                    .contentShape(Rectangle())
            }
            .menuStyle(.button)
            .menuIndicator(.hidden)
            .help("Export the marked images or all of them, or change the export settings")
        }
        .accessibilityElement(children: .contain)   // else both take the last label
        .buttonStyle(.plain)
        .fixedSize()
        .foregroundStyle(isActive ? Color.white : Color.primary)
        // Gray in a window in the background, like the system's prominent buttons.
        .background(RoundedRectangle(cornerRadius: 6)
            .fill(isActive ? Color.accentColor : Color.secondary.opacity(0.25)))
        .opacity(isEnabled ? 1 : 0.5)
    }
}

/// The five views as one segmented control. AppKit's own, for the two things SwiftUI's `Picker` lacks:
/// no selection at all (Compare) and a tooltip per segment (the labels are short forms of the names).
private struct PreviewModeControl: NSViewRepresentable {
    let selection: PreviewMode?
    let onSelect: (PreviewMode) -> Void

    private static let modes = PreviewMode.allCases

    func makeCoordinator() -> Coordinator { Coordinator(onSelect: onSelect) }

    func makeNSView(context: Context) -> NSSegmentedControl {
        let control = NSSegmentedControl(labels: Self.modes.map(\.shortName), trackingMode: .selectOne,
                                         target: context.coordinator, action: #selector(Coordinator.changed(_:)))
        control.segmentDistribution = .fillEqually
        control.setAccessibilityLabel("View")
        for (i, mode) in Self.modes.enumerated() { control.setToolTip(mode.displayName, forSegment: i) }
        return control
    }

    func updateNSView(_ control: NSSegmentedControl, context: Context) {
        context.coordinator.onSelect = onSelect
        control.isEnabled = context.environment.isEnabled
        control.selectedSegment = selection.flatMap { Self.modes.firstIndex(of: $0) } ?? -1
    }

    @MainActor
    final class Coordinator: NSObject {
        var onSelect: (PreviewMode) -> Void
        init(onSelect: @escaping (PreviewMode) -> Void) { self.onSelect = onSelect }

        @objc func changed(_ sender: NSSegmentedControl) {
            guard PreviewModeControl.modes.indices.contains(sender.selectedSegment) else { return }
            onSelect(PreviewModeControl.modes[sender.selectedSegment])
        }
    }
}

private extension PreviewMode {
    /// Toolbar label: five of them must fit the smallest window.
    var shortName: String {
        switch self {
        case .sdrTonemapped: return "SDR"
        case .finalOutput: return "Final Output"
        case .reconstructionError: return "Error"
        case .hdrInput, .gainMap: return displayName
        }
    }
}
