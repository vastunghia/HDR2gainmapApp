// Makes the HDR version of the app icon shown in the initial window, from the same Icon Composer document as the icon:
// the SDR base is its Default rendition, the ISO 21496-1 gain map brightens the right half of the sun and its glow.
//
//   swift Scripts/make_hdr_icon.swift [output.heic]      (default: HDR2gainmapApp/IconHDR.heic)
//
// Run it again after every change to AppIcon.icon. The shapes come from the layers' SVG files, so moving the sun or a
// ridge needs no change here; renaming a layer does.

import AppKit
import ImageIO

/// Gain of the sun's right half, in stops: also the headroom above which the icon gets no brighter.
let maxStops = 2.0
/// Gain of the glow next to the sun, as a share of `maxStops`; it fades out with the glow.
let glowShare = 0.55
/// The icon is shown about 206 points wide.
let size = 512

func fail(_ message: String) -> Never {
    FileHandle.standardError.write(Data("error: \(message)\n".utf8))
    exit(1)
}

let repo = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
let icon = repo.appendingPathComponent("HDR2gainmapApp/AppIcon.icon")
let output = CommandLine.arguments.count > 1
    ? URL(fileURLWithPath: CommandLine.arguments[1])
    : repo.appendingPathComponent("HDR2gainmapApp/IconHDR.heic")

// MARK: - SDR base

/// The Default rendition of the icon, rendered by Icon Composer's own tool.
func defaultRendition() -> CGImage {
    let xcodeSelect = Process(), pipe = Pipe()
    xcodeSelect.executableURL = URL(fileURLWithPath: "/usr/bin/xcode-select")
    xcodeSelect.arguments = ["-p"]
    xcodeSelect.standardOutput = pipe
    do { try xcodeSelect.run() } catch { fail("xcode-select: \(error.localizedDescription)") }
    xcodeSelect.waitUntilExit()
    let developer = String(decoding: pipe.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
        .trimmingCharacters(in: .whitespacesAndNewlines)

    let png = FileManager.default.temporaryDirectory.appendingPathComponent("icon-\(UUID().uuidString).png")
    defer { try? FileManager.default.removeItem(at: png) }
    let ictool = Process()
    ictool.executableURL = URL(fileURLWithPath: developer).deletingLastPathComponent()
        .appendingPathComponent("Applications/Icon Composer.app/Contents/Executables/ictool")
    ictool.arguments = [icon.path, "--export-image", "--output-file", png.path, "--platform", "macOS",
                        "--rendition", "Default", "--width", "1024", "--height", "1024", "--scale", "1"]
    ictool.standardOutput = FileHandle.nullDevice
    do { try ictool.run() } catch { fail("ictool (Xcode 26 or later is needed): \(error.localizedDescription)") }
    ictool.waitUntilExit()
    // Read into memory: the image is decoded only when drawn, and by then the file is gone.
    guard let data = try? Data(contentsOf: png), let source = CGImageSourceCreateWithData(data as CFData, nil),
          let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else { fail("ictool made no image") }
    return image
}

let bounds = CGRect(x: 0, y: 0, width: size, height: size)
guard let baseContext = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
                                  space: CGColorSpace(name: CGColorSpace.displayP3)!,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { fail("no bitmap") }
baseContext.interpolationQuality = .high
baseContext.draw(defaultRendition(), in: bounds)
guard let base = baseContext.makeImage() else { fail("no SDR base") }
guard let pixels = baseContext.data?.assumingMemoryBound(to: UInt8.self),
      pixels[(size / 2) * baseContext.bytesPerRow + (size / 2) * 4 + 3] == 255 else { fail("the SDR base is empty") }

// MARK: - Gain map

/// How much of each pixel a layer covers (0…1), top row first.
func coverage(of layer: String) -> [Double] {
    let url = icon.appendingPathComponent("Assets/\(layer).svg")
    guard let image = NSImage(contentsOf: url) else { fail("cannot read \(url.path)") }
    var pixels = [UInt8](repeating: 0, count: size * size * 4)
    pixels.withUnsafeMutableBytes { buffer in
        guard let context = CGContext(data: buffer.baseAddress, width: size, height: size, bitsPerComponent: 8,
                                      bytesPerRow: size * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { fail("no bitmap") }
        NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
        image.draw(in: bounds)
        NSGraphicsContext.current = nil
    }
    return stride(from: 3, to: pixels.count, by: 4).map { Double(pixels[$0]) / 255 }
}

let sun = coverage(of: "sun-hdr"), glow = coverage(of: "glow")
let ridge = coverage(of: "ridge"), farRidge = coverage(of: "ridge-far")
// Gamma 1: a value is the gain in stops divided by `maxStops`.
let gainMap = Data((0..<size * size).map { i -> UInt8 in
    let light = max(sun[i], glowShare * glow[i] * glow[i])
    return UInt8((light * (1 - ridge[i]) * (1 - farRidge[i]) * 255).rounded())
})
guard gainMap.max() == 255, gainMap.min() == 0 else { fail("the gain map is empty: did the layers change name?") }

/// Same metadata as the app's exports (`isoGainMapMetadata` in HDRProcessor.swift).
let stops = String(format: "%.6f", maxStops)
let xmp = """
<x:xmpmeta xmlns:x="adobe:ns:meta/" x:xmptk="XMP Core 6.0.0">
   <rdf:RDF xmlns:rdf="http://www.w3.org/1999/02/22-rdf-syntax-ns#">
      <rdf:Description rdf:about="" xmlns:HDRToneMap="http://ns.apple.com/HDRToneMap/1.0/">
         <HDRToneMap:Version>1</HDRToneMap:Version>
         <HDRToneMap:BaseHeadroom>0.000000</HDRToneMap:BaseHeadroom>
         <HDRToneMap:AlternateHeadroom>\(stops)</HDRToneMap:AlternateHeadroom>
         <HDRToneMap:ChannelMetadata><rdf:Seq>
               <rdf:li rdf:parseType="Resource">
                  <HDRToneMap:GainMapMin>0.000000</HDRToneMap:GainMapMin>
                  <HDRToneMap:GainMapMax>\(stops)</HDRToneMap:GainMapMax>
                  <HDRToneMap:Gamma>1.000000</HDRToneMap:Gamma>
                  <HDRToneMap:BaseOffset>0.000010</HDRToneMap:BaseOffset>
                  <HDRToneMap:AlternateOffset>0.000010</HDRToneMap:AlternateOffset>
               </rdf:li>
         </rdf:Seq></HDRToneMap:ChannelMetadata>
         <HDRToneMap:BaseColorIsWorkingColor>True</HDRToneMap:BaseColorIsWorkingColor>
      </rdf:Description>
   </rdf:RDF>
</x:xmpmeta>
"""
guard let metadata = CGImageMetadataCreateFromXMPData(Data(xmp.utf8) as CFData) else { fail("bad gain map metadata") }

// MARK: - File

let auxiliary: [CFString: Any] = [
    kCGImageAuxiliaryDataInfoData: gainMap,
    kCGImageAuxiliaryDataInfoDataDescription: [
        "PixelFormat": Int(kCVPixelFormatType_OneComponent8), "Width": size, "Height": size, "BytesPerRow": size,
    ],
    kCGImageAuxiliaryDataInfoMetadata: metadata,
    kCGImageAuxiliaryDataInfoColorSpace: CGColorSpace(name: CGColorSpace.itur_2100_PQ)!,
]
guard let destination = CGImageDestinationCreateWithURL(output as CFURL, "public.heic" as CFString, 1, nil) else {
    fail("cannot write \(output.path)")
}
CGImageDestinationAddImage(destination, base, [kCGImageDestinationLossyCompressionQuality: 0.95] as CFDictionary)
CGImageDestinationAddAuxiliaryDataInfo(destination, kCGImageAuxiliaryDataTypeISOGainMap, auxiliary as CFDictionary)
guard CGImageDestinationFinalize(destination) else { fail("cannot write \(output.path)") }
print("Written \(output.path)")
