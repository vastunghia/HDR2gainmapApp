// agcdiag <match.heic> <outdir>: which way of asking ImageIO for the tone-curve ICC gives a good SDR rendition?
import Foundation
import ImageIO
import CoreGraphics
let path = CommandLine.arguments[1], out = CommandLine.arguments[2]
try? FileManager.default.createDirectory(atPath: out, withIntermediateDirectories: true)
let P3 = CGColorSpace(name: CGColorSpace.extendedLinearDisplayP3)!
let src = CGImageSourceCreateWithURL(URL(fileURLWithPath: path) as CFURL, nil)!
let base = CGImageSourceCreateImageAtIndex(src, 0, nil)!
let iso = CGImageSourceCopyAuxiliaryDataInfoAtIndex(src, 0, kCGImageAuxiliaryDataTypeISOGainMap) as! [CFString: Any]
let d = iso[kCGImageAuxiliaryDataInfoDataDescription] as! [String: Any]
let gw = d["Width"] as! Int, gh = d["Height"] as! Int
func pct(_ im: CGImage, _ t: Float) -> String {
    let W = im.width / 4, H = im.height / 4
    let c = CGContext(data: nil, width: W, height: H, bitsPerComponent: 32, bytesPerRow: W * 16, space: P3,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.floatComponents.rawValue | CGBitmapInfo.byteOrder32Little.rawValue)!
    _ = c.setEDRTargetHeadroom(t); c.interpolationQuality = .none
    c.draw(im, in: CGRect(x: 0, y: 0, width: W, height: H))
    let q = c.data!.assumingMemoryBound(to: Float.self)
    let l = (0..<W * H).map { 0.22897 * q[$0 * 4] + 0.69174 * q[$0 * 4 + 1] + 0.07929 * q[$0 * 4 + 2] }.sorted()
    return [0.1, 0.5, 0.9, 0.99].map { String(format: "%.3f", l[Int(Double(l.count - 1) * $0)]) }.joined(separator: " ")
}
func hdr(_ s: CGImageSource) -> CGImage {
    CGImageSourceCreateImageAtIndex(s, 0, [kCGImageSourceDecodeRequest: kCGImageSourceDecodeToHDR] as CFDictionary)!
}
func encode(_ b: CGImage, _ cs: CGColorSpace?) -> Data {
    var aux = iso; aux[kCGImageAuxiliaryDataInfoColorSpace] = cs
    let m = NSMutableData(), dst = CGImageDestinationCreateWithData(m, "public.heic" as CFString, 1, nil)!
    CGImageDestinationAddImage(dst, b, [kCGImageDestinationLossyCompressionQuality: 0.95] as CFDictionary)
    CGImageDestinationAddAuxiliaryDataInfo(dst, kCGImageAuxiliaryDataTypeISOGainMap, aux as CFDictionary)
    return CGImageDestinationFinalize(dst) ? m as Data : Data()
}
let ctx = CGContext(data: nil, width: gw, height: gh, bitsPerComponent: 8, bytesPerRow: 0, space: base.colorSpace!,
                    bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
ctx.interpolationQuality = .none; ctx.draw(base, in: CGRect(x: 0, y: 0, width: gw, height: gh))
let half = ctx.makeImage()!
print("OS \(ProcessInfo.processInfo.operatingSystemVersionString)")
print("base                 \(pct(base, 1))")
print("input file  hr1      \(pct(hdr(src), 1))")
let pq = CGColorSpace(name: CGColorSpace.itur_2100_PQ)!, p3pq = CGColorSpace(name: CGColorSpace.displayP3_PQ)!
for (n, b, cs) in [("half2100", half, pq), ("halfP3PQ", half, p3pq), ("full2100", base, pq), ("fullP3PQ", base, p3pq), ("halfNone", half, nil)] as [(String, CGImage, CGColorSpace?)] {
    let data = encode(b, cs)
    guard let s = CGImageSourceCreateWithData(data as CFData, nil) else { print("\(n): encode failed"); continue }
    let im = hdr(s), c = im.colorSpace!
    let icc = c.copyICCData() as Data? ?? Data()
    let curve = icc.range(of: Data("hdgm".utf8)) != nil
    try? icc.write(to: URL(fileURLWithPath: "\(out)/\(n).icc"))
    print("\(n)  proxy hr1    \(pct(im, 1))  hdgm \(curve) \(String(describing: c).suffix(75))")
    if curve {   // the derived profile on the real picture
        let f = encode(base, c); try? f.write(to: URL(fileURLWithPath: "\(out)/\(n).heic"))
        if let fs = CGImageSourceCreateWithData(f as CFData, nil) { print("\(n)  applied hr1  \(pct(hdr(fs), 1))") }
    }
}
