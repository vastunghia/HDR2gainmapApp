import SwiftUI

struct ThumbnailBar: View {
    let viewModel: MainViewModel
    
    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: true) {
                LazyHStack(spacing: 12) {
                    ForEach(viewModel.images) { image in
                        ThumbnailItem(image: image, viewModel: viewModel)
                            .id(image.id)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            // Keep the selected thumbnail visible (e.g. when navigating with arrow keys).
            .onChange(of: viewModel.selectedImage?.id) { _, newID in
                guard let newID else { return }
                withAnimation(.easeInOut(duration: 0.2)) {
                    proxy.scrollTo(newID, anchor: .center)
                }
            }
        }
        .background(Color(nsColor: .controlBackgroundColor))
    }
}

// MARK: - Thumbnail Item

/// One photo of the bar: click to select it, click its circle to mark it, secondary click for its menu.
private struct ThumbnailItem: View {
    let image: HDRImage
    let viewModel: MainViewModel
    @State private var isHovered = false

    private var isSelected: Bool { viewModel.selectedImage?.id == image.id }

    var body: some View {
        Button {
            viewModel.userSelect(image)
        } label: {
            ThumbnailCell(image: image, isSelected: isSelected)
                .contentShape(Rectangle())
                .contentShape(.focusEffect, RoundedRectangle(cornerRadius: 6))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(image.fileName)
        .accessibilityValue(status)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityAction(named: markTitle) { image.isMarked.toggle() }
        .overlay(alignment: .topLeading) {
            if image.isMarked || isHovered { markButton }
        }
        .onHover { isHovered = $0 }
        .contextMenu { menuItems }
        .animation(.easeInOut(duration: 0.15), value: isHovered)
        .animation(.easeInOut(duration: 0.2), value: image.isMarked)
    }

    private var markTitle: String { image.isMarked ? "Unmark Image" : "Mark Image" }

    /// "Ready for export" flag: always there on a marked photo, on hover on the others.
    private var markButton: some View {
        Button { image.isMarked.toggle() } label: {
            Image(systemName: image.isMarked ? "checkmark.circle.fill" : "circle")
                .font(.callout)
                .symbolRenderingMode(.palette)
                .foregroundStyle(.white, .green)
                .background(Circle().fill(.black.opacity(image.isMarked ? 0 : 0.45)))
                .shadow(color: .black.opacity(0.4), radius: 1, y: 0.5)
                .frame(width: 24, height: 24)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .focusable(false)
        .help(image.isMarked ? "Marked as ready for export (M)" : "Mark as ready for export (M)")
        .accessibilityHidden(true)   // an action of the thumbnail
        .transition(.opacity)
    }

    @ViewBuilder
    private var menuItems: some View {
        Group {
            Button(markTitle) { image.isMarked.toggle() }
            Divider()
            Button("Auto Source Headroom") { viewModel.autoTuneImage(image) }
                .disabled(viewModel.isAutoTuning)
            Button("Reset to Defaults") { viewModel.resetToDefaults(image) }
                .disabled(viewModel.isAutoTuning || !image.settings.isModifiedFromDefaults)
            Divider()
            Button("Export Image…") { viewModel.exportImage(image) }
            Button("Show in Finder") { NSWorkspace.shared.activateFileViewerSelecting([image.url]) }
        }
        .disabled(!viewModel.acceptsCommands)
    }

    /// The badges in words, for VoiceOver.
    private var status: String {
        var parts: [String] = []
        if image.isMarked { parts.append("Ready for export") }
        if image.settings.isModifiedFromDefaults { parts.append("Tone-mapping parameters changed") }
        return parts.joined(separator: ", ")
    }
}

// MARK: - Thumbnail Cell

struct ThumbnailCell: View {
    let image: HDRImage
    let isSelected: Bool

    // Outer container: 120×80 for landscape/square, 80×120 for portrait.
    private func containerSize(for thumbnail: NSImage?) -> CGSize {
        guard let t = thumbnail else { return CGSize(width: 120, height: 80) }
        return (t.size.width >= t.size.height)
        ? CGSize(width: 120, height: 80)  // landscape (or square)
        : CGSize(width: 80,  height: 120) // portrait
    }
    
    var body: some View {
        // Compute sizes once.
        let thumb = image.thumbnailImage
        let outer = containerSize(for: thumb)
        
        VStack(spacing: 4) {
            ZStack {
                // Container "slot" background.
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.black.opacity(0.06))
                
                // Never crop: use .fit within the container.
                Group {
                    if let thumbnail = thumb {
                        Image(nsImage: thumbnail)
                            .resizable()
                            .interpolation(.high)
                            .antialiased(true)
                            .aspectRatio(contentMode: .fit) // <— NO CROP
                        // No need for a second "inner frame": .fit derives it automatically.
                    } else {
                        Color.gray.opacity(0.25)
                            .overlay {
                                ProgressView().scaleEffect(0.7)
                            }
                    }
                }
                .padding(4) // A bit of breathing room from the rounded corners.
            }
            .frame(width: outer.width, height: outer.height)
            .clipShape(RoundedRectangle(cornerRadius: 6))
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .strokeBorder(isSelected ? Color.accentColor : Color.clear, lineWidth: 3)
            )
            // "Tone-mapping parameters modified" badge: tone-mapping differs from the defaults.
            .overlay(alignment: .bottomLeading) {
                if image.settings.isModifiedFromDefaults {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(.black.opacity(0.7))
                        .padding(3)
                        .background(Circle().fill(Color(white: 0.8)))
                        .overlay(Circle().strokeBorder(.black.opacity(0.25), lineWidth: 0.5))
                        .padding(4)
                        .transition(.opacity)
                        .help("Tone-mapping parameters changed from defaults")
                }
            }
            .animation(.easeInOut(duration: 0.2), value: image.settings.isModifiedFromDefaults)
            
            // Filename: keep the label width aligned with the outer container.
            Text(image.fileName)
                .font(.caption)
                .lineLimit(1)
                .truncationMode(.middle)
                .frame(width: outer.width)
                .foregroundStyle(isSelected ? Color.primary : Color.detailText)
        }
    }
}
