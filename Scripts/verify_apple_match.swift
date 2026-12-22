#!/usr/bin/env swift
// Checks that a HEIC exported with `--apple-match` has the structure of an iPhone HDR photo.
// Usage: swift Scripts/verify_apple_match.swift <file.heic>     (exit 0 = all required checks pass)

import Foundation
import ImageIO

guard CommandLine.arguments.count == 2,
      let source = CGImageSourceCreateWithURL(URL(fileURLWithPath: CommandLine.arguments[1]) as CFURL, nil),
      let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any] else {
    print("❌ Usage: verify_apple_match.swift <file.heic> (or the file is unreadable)")
    exit(1)
}

var failed = false
func check(_ ok: Bool, _ label: String) {
    print("\(ok ? "✅" : "❌") \(label)")
    if !ok { failed = true }
}

func gainMap(_ type: CFString) -> (info: [CFString: Any], width: Int, height: Int, format: Int)? {
    guard let info = CGImageSourceCopyAuxiliaryDataInfoAtIndex(source, 0, type) as? [CFString: Any],
          let d = info[kCGImageAuxiliaryDataInfoDataDescription] as? [String: Any],
          let w = d["Width"] as? Int, let h = d["Height"] as? Int, let f = d["PixelFormat"] as? Int else { return nil }
    return (info, w, h, f)
}

let width = properties[kCGImagePropertyPixelWidth] as? Int ?? 0
let height = properties[kCGImagePropertyPixelHeight] as? Int ?? 0
func isHalf(_ part: Int, of full: Int) -> Bool { part > 0 && abs(part * 2 - full) <= 3 }  // rounded down to even

let depth = properties[kCGImagePropertyDepth] as? Int ?? 0
check(depth == 8, "SDR base is 8-bit (found \(depth))")

let iso = gainMap(kCGImageAuxiliaryDataTypeISOGainMap)
let apple = gainMap(kCGImageAuxiliaryDataTypeHDRGainMap)
for (name, map) in [("ISO 21496-1", iso), ("Apple", apple)] {
    check(map != nil, "\(name) gain map present")
    guard let map else { continue }
    check(map.format == 0x4C303038, "\(name) gain map is monochrome (L008)")
    check(isHalf(map.width, of: width) && isHalf(map.height, of: height),
          "\(name) gain map is half resolution (\(map.width)×\(map.height) for \(width)×\(height))")
}

let maker = properties[kCGImagePropertyMakerAppleDictionary] as? [String: Any]
check(maker?["33"] != nil && maker?["48"] != nil, "MakerNote headroom tags 33 & 48 present")

let thumbnail = CGImageSourceCreateThumbnailAtIndex(
    source, 0, [kCGImageSourceCreateThumbnailFromImageIfAbsent: false] as CFDictionary)
check(thumbnail != nil, "Embedded thumbnail present")

// Not required: the engine falls back to a plain PQ tag when ImageIO derives no tone curve.
var hasToneCurve = false
if let value = iso?.info[kCGImageAuxiliaryDataInfoColorSpace] {
    let icc = (value as! CGColorSpace).copyICCData() as Data?
    hasToneCurve = icc?.range(of: Data("hdgm".utf8)) != nil
}
print(hasToneCurve ? "✅ Tone-curve ICC profile (hdgm) on the ISO gain map"
                   : "::warning::No tone-curve ICC profile (hdgm) on the ISO gain map: PQ fallback used")

exit(failed ? 1 : 0)
