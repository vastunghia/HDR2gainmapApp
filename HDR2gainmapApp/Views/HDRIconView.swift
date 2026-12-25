import SwiftUI
import MetalKit
import CoreImage

/// The app icon of the initial window: `IconHDR.heic`, where a gain map brightens the right half of the sun, or the
/// plain icon when that cannot be shown (no Metal).
struct HDRIconView: View {
    /// Side of the whole icon, including the empty margin that macOS leaves around the tile.
    let size: CGFloat

    var body: some View {
        if let renderer = HDRIconRenderer.shared {
            HDRIconMetalView(renderer: renderer)
                .frame(width: size * Self.tileShare, height: size * Self.tileShare)
                .shadow(color: .black.opacity(0.3), radius: size * 0.01, y: size * 0.01)
                .frame(width: size, height: size)
                .accessibilityHidden(true)
        } else if let icon = NSImage(named: "AppIcon") {
            Image(nsImage: icon)
                .resizable()
                .interpolation(.high)
                .frame(width: size, height: size)
                .accessibilityHidden(true)
        }
    }

    /// Share of an app icon's side taken by its tile (measured on macOS 15).
    private static let tileShare: CGFloat = 411.0 / 512.0
}

/// Applies the icon's gain map for a given display headroom: at 1 the result is the SDR base, untouched; above, the
/// sun follows the headroom up to the gain map's own, so it never clips. (Handing the display the full HDR image
/// would clip it wherever the headroom is lower.)
private final class HDRIconRenderer {
    static let shared = HDRIconRenderer()

    let device: MTLDevice
    static let colorSpace = CGColorSpace(name: CGColorSpace.extendedLinearDisplayP3)!
    private let commandQueue: MTLCommandQueue
    private let context: CIContext
    private let base: CIImage
    private let gainMap: CIImage

    private init?() {
        guard let url = Bundle.main.url(forResource: "IconHDR", withExtension: "heic"),
              let base = CIImage(contentsOf: url),
              let gainMap = CIImage(contentsOf: url, options: [.auxiliaryHDRGainMap: true]),
              let device = MTLCreateSystemDefaultDevice(),
              let commandQueue = device.makeCommandQueue() else { return nil }
        self.device = device
        self.commandQueue = commandQueue
        self.base = base
        self.gainMap = gainMap
        context = CIContext(mtlDevice: device, options: [.workingColorSpace: Self.colorSpace])
    }

    func draw(headroom: CGFloat, in view: MTKView) {
        let size = view.drawableSize
        guard size.width > 0, size.height > 0,
              let drawable = view.currentDrawable,
              let commandBuffer = commandQueue.makeCommandBuffer() else { return }
        let bounds = CGRect(origin: .zero, size: size)
        let scale = CGAffineTransform(scaleX: size.width / base.extent.width, y: size.height / base.extent.height)
        let image = base
            .applyingGainMap(gainMap, headroom: Float(max(1, headroom)))
            .transformed(by: scale, highQualityDownsample: true)
            .composited(over: CIImage(color: .clear).cropped(to: bounds))
        context.render(image, to: drawable.texture, commandBuffer: commandBuffer,
                       bounds: bounds, colorSpace: Self.colorSpace)
        commandBuffer.present(drawable)
        commandBuffer.commit()
    }
}

private struct HDRIconMetalView: NSViewRepresentable {
    let renderer: HDRIconRenderer

    func makeNSView(context: Context) -> HDRIconMTKView { HDRIconMTKView(renderer: renderer) }
    func updateNSView(_ view: HDRIconMTKView, context: Context) {}
}

/// Draws only when something changes: size, display, or the headroom the display gives. The EDR layer alone makes macOS
/// raise the headroom, in small steps over about two seconds, each one notified: the sun lights up gradually.
private final class HDRIconMTKView: MTKView {
    private let renderer: HDRIconRenderer

    init(renderer: HDRIconRenderer) {
        self.renderer = renderer
        super.init(frame: .zero, device: renderer.device)
        colorPixelFormat = .rgba16Float
        isPaused = true
        enableSetNeedsDisplay = true
        framebufferOnly = false   // Core Image writes into the drawable's texture
        if let metalLayer = layer as? CAMetalLayer {
            metalLayer.isOpaque = false
            metalLayer.wantsExtendedDynamicRangeContent = true
            metalLayer.colorspace = HDRIconRenderer.colorSpace
        }
        let center = NotificationCenter.default
        center.addObserver(self, selector: #selector(displayChanged),
                           name: NSApplication.didChangeScreenParametersNotification, object: nil)
        center.addObserver(self, selector: #selector(displayChanged),
                           name: NSWindow.didChangeScreenNotification, object: nil)
    }

    @available(*, unavailable)
    required init(coder: NSCoder) { fatalError("init(coder:) is not used") }

    @objc private func displayChanged(_ notification: Notification) { needsDisplay = true }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        needsDisplay = true
    }

    override func draw(_ dirtyRect: NSRect) {
        renderer.draw(headroom: window?.screen?.maximumExtendedDynamicRangeColorComponentValue ?? 1, in: self)
    }
}
