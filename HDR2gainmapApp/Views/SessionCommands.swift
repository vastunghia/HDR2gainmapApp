import SwiftUI

/// File ▸ Export Image… / Export Marked Images… / Export All Images….
struct ExportCommands: Commands {
    @FocusedValue(\.mainViewModel) private var viewModel

    var body: some Commands {
        CommandGroup(after: .importExport) {
            Divider()
            Button("Export Image…") { viewModel?.exportCurrentImage() }
                .keyboardShortcut("e", modifiers: .command)
                .disabled(!(viewModel?.canEditCurrentImage ?? false))
            Button(viewModel?.exportMarkedTitle ?? "Export Marked Images…") { viewModel?.exportMarkedImages() }
                .disabled(!(viewModel?.acceptsCommands ?? false) || (viewModel?.markedImages.isEmpty ?? true))
            Button(viewModel?.exportAllTitle ?? "Export All Images…") { viewModel?.exportAllImages() }
                .keyboardShortcut("e", modifiers: [.command, .shift])
                .disabled(!(viewModel?.acceptsCommands ?? false))
        }
    }
}

/// View menu: the five views, Compare, zoom and the clipping legend.
struct PreviewCommands: Commands {
    @FocusedValue(\.mainViewModel) private var viewModel

    /// The legend is a window of its own, with no focused value when it is in front: ⌘L must close it too.
    private var legendViewModel: MainViewModel? { viewModel ?? SessionCoordinator.shared.activeViewModel }

    var body: some Commands {
        ToolbarCommands()
        CommandGroup(before: .toolbar) {
            let enabled = viewModel?.canChangeView ?? false
            ForEach(Array(PreviewMode.allCases.enumerated()), id: \.element) { index, mode in
                Toggle(mode.displayName, isOn: Binding(
                    get: { viewModel.map { !$0.isComparison && $0.previewMode == mode } ?? false },
                    set: { _ in viewModel?.showSingleView(mode) }
                ))
                .keyboardShortcut(KeyEquivalent(Character("\(index + 1)")), modifiers: .command)
                .disabled(!enabled)
            }
            Divider()
            Toggle("Compare", isOn: Binding(
                get: { viewModel?.isComparison ?? false },
                set: { viewModel?.toggleComparison($0) }
            ))
            .keyboardShortcut("c", modifiers: [.command, .shift])
            .disabled(!enabled)
            Divider()
            Button("Zoom In") { viewModel?.zoom(toUnitPoint: CGPoint(x: 0.5, y: 0.5)) }
                .keyboardShortcut("+", modifiers: .command)
                .disabled(!enabled || (viewModel?.isZoomed ?? false))
            Button("Zoom to Fit") { viewModel?.resetZoom() }
                .keyboardShortcut("0", modifiers: .command)
                .disabled(!enabled || !(viewModel?.isZoomed ?? false))
            Divider()
            Button((legendViewModel?.showLegendWindow ?? false) ? "Hide Clipping Legend" : "Show Clipping Legend") {
                legendViewModel?.showLegendWindow.toggle()
            }
            .keyboardShortcut("l", modifiers: .command)
            .disabled(!(legendViewModel?.canToggleLegend ?? false))
        }
    }
}

/// Image menu: what acts on the selected photo.
struct ImageCommands: Commands {
    @FocusedValue(\.mainViewModel) private var viewModel

    var body: some Commands {
        CommandMenu("Image") {
            let accepts = viewModel?.acceptsCommands ?? false
            let editable = (viewModel?.canEditCurrentImage ?? false) && !(viewModel?.isAutoTuning ?? false)

            Button("Previous Image") { viewModel?.advanceSelection(by: -1) }
                .keyboardShortcut(.leftArrow, modifiers: [])
                .disabled(!accepts || !(viewModel?.canAdvanceSelection(by: -1) ?? false))
            Button("Next Image") { viewModel?.advanceSelection(by: 1) }
                .keyboardShortcut(.rightArrow, modifiers: [])
                .disabled(!accepts || !(viewModel?.canAdvanceSelection(by: 1) ?? false))
            Divider()
            Button((viewModel?.selectedImage?.isMarked ?? false) ? "Unmark Image" : "Mark Image") {
                viewModel?.toggleMarkForSelected()
            }
            .keyboardShortcut("m", modifiers: [])
            .disabled(!accepts || viewModel?.selectedImage == nil)
            Divider()
            Button("Auto Source Headroom") { viewModel?.autoTuneSelectedImage() }
                .keyboardShortcut("u", modifiers: .command)
                .disabled(!editable)
            Button("Auto Source Headroom for All Images…") { viewModel?.autoTuneAllImages() }
                .keyboardShortcut("u", modifiers: [.command, .option])
                .disabled(!accepts || (viewModel?.isAutoTuning ?? false) || (viewModel?.images.count ?? 0) <= 1)
            Button("Reset to Defaults") { viewModel?.resetSelectedImageToDefaults() }
                .keyboardShortcut("r", modifiers: [.command, .shift])
                .disabled(!editable || !(viewModel?.selectedImage?.settings.isModifiedFromDefaults ?? false))
        }
    }
}
