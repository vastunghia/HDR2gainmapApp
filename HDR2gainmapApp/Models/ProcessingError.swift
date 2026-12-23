import Foundation

enum ProcessingError: LocalizedError {
    case cannotReadHDR
    case invalidColorSpace(String?)
    case tonemapFailed
    case headroomCalculationFailed
    case gainMapGenerationFailed(String)
    case heicEncodingFailed(String)
    case gainMapExtractionFailed
    case clipMaskFailed
    case imageConversionFailed
    case histogramCalculationFailed
    case writeFailed(String)
    case previewKernelUnavailable

    var errorDescription: String? {
        switch self {
        case .cannotReadHDR: return "Cannot read HDR image"
        case .invalidColorSpace(let cs): return "Not an HDR image (no PQ/HLG transfer): \(cs ?? "nil")"
        case .tonemapFailed: return "Tonemapping failed"
        case .headroomCalculationFailed: return "Headroom calculation failed"
        case .gainMapGenerationFailed(let reason): return "Gain map generation failed: \(reason)"
        case .heicEncodingFailed(let reason): return "HEIC encoding failed: \(reason)"
        case .gainMapExtractionFailed: return "Gain map extraction failed"
        case .clipMaskFailed: return "Clip mask generation failed"
        case .imageConversionFailed: return "Image conversion failed"
        case .histogramCalculationFailed: return "Histogram calculation failed"
        case .writeFailed(let msg): return "Could not write the output file: \(msg)"
        case .previewKernelUnavailable: return "This view needs a Metal kernel that could not be loaded"
        }
    }
}
