#!/usr/bin/env swift
// Checks that a gain-map HEIC looks like its own SDR base when the system renders its HDR version for an
// SDR display (headroom 1), which is what Preview does. A bad tone-curve profile or an excessive declared
// headroom shows up here (blown-out or dark picture) while the full-headroom HDR rendition stays correct.
// The result depends on the macOS version that READS the file: macOS 26 and 27 fail any file without an
// embedded tone curve (they derive a too bright one), so run it on macOS 15.
// Usage: swift Scripts/verify_sdr_rendition.swift <file.heic> ...     (exit 0 = all files pass)

import CoreGraphics
import Foundation
import ImageIO

let tolerance = 0.15   // stops; good files, iPhone photos included, stay below 0.1
let labels = ["median", "90th pct", "99th pct"]
let linearP3 = CGColorSpace(name: CGColorSpace.extendedLinearDisplayP3)!

/// Luma percentiles of the picture rendered with the given headroom.
func percentiles(_ image: CGImage) -> [Double]? {
    let w = max(1, image.width / 8), h = max(1, image.height / 8)
    let info = CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.floatComponents.rawValue
        | CGBitmapInfo.byteOrder32Little.rawValue
    guard let context = CGContext(data: nil, width: w, height: h, bitsPerComponent: 32, bytesPerRow: w * 16,
                                  space: linearP3, bitmapInfo: info),
          context.setEDRTargetHeadroom(1) else { return nil }
    context.interpolationQuality = .none
    context.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
    guard let p = context.data?.assumingMemoryBound(to: Float.self) else { return nil }
    var luma = [Float](repeating: 0, count: w * h)
    for i in 0..<(w * h) { luma[i] = 0.22897 * p[i * 4] + 0.69174 * p[i * 4 + 1] + 0.07929 * p[i * 4 + 2] }
    luma.sort()
    return [0.5, 0.9, 0.99].map { Double(luma[Int($0 * Double(luma.count - 1))]) }
}

var failed = CommandLine.arguments.count < 2
for path in CommandLine.arguments.dropFirst() {
    let name = (path as NSString).lastPathComponent
    let toHDR = [kCGImageSourceDecodeRequest: kCGImageSourceDecodeToHDR] as CFDictionary
    guard let source = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil),
          let base = CGImageSourceCreateImageAtIndex(source, 0, nil).flatMap(percentiles),
          let hdr = CGImageSourceCreateImageAtIndex(source, 0, toHDR).flatMap(percentiles) else {
        print("❌ \(name): cannot be rendered")
        failed = true
        continue
    }
    let offsets = zip(hdr, base).map { log2(($0 + 0.001) / ($1 + 0.001)) }
    let ok = offsets.allSatisfy { abs($0) <= tolerance }
    if !ok { failed = true }
    let details = labels.indices.map {
        String(format: "%@ %.3f vs %.3f (%+.2f stops)", labels[$0], hdr[$0], base[$0], offsets[$0])
    }
    print("\(ok ? "✅" : "❌") \(name): SDR rendition vs base: \(details.joined(separator: ", "))")
}
exit(failed ? 1 : 0)
