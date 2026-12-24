import Foundation

/// Serializable "development profile" for a folder of HDR images: the source folder,
/// the producing app version, and — only for images that carry something (non-default
/// tone-mapping or the "ready for export" mark) — their per-image state.
/// Images left at default are omitted entirely, so the file stays sparse.
///
/// The same format serves the user-saved profiles (Save / Open Tone-Mapping Parameters) and the
/// per-folder autosave (`SettingsAutosave`).
///
/// These DTOs live in the app target only (the CLI does not import/export profiles). They
/// are intentionally separate from the `@Observable` `ProcessingSettings` so that only the
/// *core* tone-mapping fields are persisted and the Observation machinery is not involved.

// MARK: - Core settings DTO

/// Sparse, Codable snapshot of the core tone-mapping fields. Every field is optional:
/// only the ones that differ from `ProcessingSettings()` defaults are populated, and the
/// synthesized `Codable` conformance omits `nil` fields (via `encodeIfPresent`).
struct CoreSettingsDTO: Codable {
    var sourceHeadroomMethod: ProcessingSettings.SourceHeadroomMethod?
    var tonemapRatio: Float?
    var percentile: Float?
    var directSourceHeadroom: Float?
    var adjustTargetHeadroom: Bool?
    var targetHeadroom: Float?

    /// True when no field is populated (i.e. the image is entirely at defaults).
    var isEmpty: Bool {
        sourceHeadroomMethod == nil
            && tonemapRatio == nil
            && percentile == nil
            && directSourceHeadroom == nil
            && adjustTargetHeadroom == nil
            && targetHeadroom == nil
    }
}

// MARK: - Per-image entry

struct ImageSettingsEntry: Codable {
    /// File name *with* extension (`url.lastPathComponent`), used to match on import.
    var fileName: String
    var settings: CoreSettingsDTO
    /// User "ready for export" flag. Optional & omitted when nil (backward compatible: older
    /// profiles without this field decode as nil → unmarked).
    var isMarked: Bool? = nil
    /// Read from files written up to 2.3.0, never written: the suffix is now one per folder
    /// (`SettingsProfile.exportSuffix`).
    var filenameSuffix: String? = nil
    /// Fingerprint of the source file when this entry was written (size in bytes, modification time
    /// in seconds since 1970). The autosave restore skips an entry whose file no longer matches —
    /// e.g. re-exported from Lightroom — instead of applying parameters tuned for other pixels.
    /// Optional (older profiles have none → no check).
    var fileSize: Int64? = nil
    var modifiedAt: Double? = nil
}

// MARK: - Profile file

struct SettingsProfile: Codable {
    /// Schema version of the file format, distinct from `appVersion`. Bump when the on-disk
    /// shape changes in an incompatible way; readers reject files newer than they understand.
    static let currentSchemaVersion = 1

    var schemaVersion: Int
    var appVersion: String
    var exportedAt: Date
    var folderPath: String
    var folderName: String
    /// Filename suffix last used to export several images of this folder; omitted when empty.
    var exportSuffix: String? = nil
    var images: [ImageSettingsEntry]

    /// `exportSuffix`, or the one suffix all the entries of an older file share.
    var effectiveExportSuffix: String {
        if let exportSuffix { return exportSuffix }
        let perImage = Set(images.map { $0.filenameSuffix ?? "" })
        return perImage.count == 1 ? perImage.first! : ""
    }
}

// MARK: - ProcessingSettings <-> DTO bridging

extension ProcessingSettings {
    /// Builds a sparse DTO containing only the core fields that differ from the defaults.
    /// Returns `nil` when everything is at default, so callers can omit the image entirely.
    func makeCoreDTO() -> CoreSettingsDTO? {
        var dto = CoreSettingsDTO()

        if sourceHeadroomMethod != .peakMax {
            dto.sourceHeadroomMethod = sourceHeadroomMethod
        }
        if tonemapRatio != Self.defaultTonemapRatio {
            dto.tonemapRatio = tonemapRatio
        }
        if percentile != Self.defaultPercentile {
            dto.percentile = percentile
        }
        if let direct = directSourceHeadroom {
            dto.directSourceHeadroom = direct
        }
        // `targetHeadroom` only affects the pipeline when the adjustment is enabled, so we
        // persist it only alongside `adjustTargetHeadroom == true`. This also avoids storing
        // the harmless 1.0 that the UI may write when the toggle is turned off.
        if adjustTargetHeadroom {
            dto.adjustTargetHeadroom = true
            if let target = targetHeadroom {
                dto.targetHeadroom = target
            }
        }

        return dto.isEmpty ? nil : dto
    }

    /// Applies the fields present in `dto`; absent fields are left untouched (a freshly
    /// created `ProcessingSettings` already holds the defaults).
    func applyCoreDTO(_ dto: CoreSettingsDTO) {
        if let method = dto.sourceHeadroomMethod { sourceHeadroomMethod = method }
        if let ratio = dto.tonemapRatio { tonemapRatio = ratio }
        if let pct = dto.percentile { percentile = pct }
        if let direct = dto.directSourceHeadroom { directSourceHeadroom = direct }
        if let adjust = dto.adjustTargetHeadroom { adjustTargetHeadroom = adjust }
        if let target = dto.targetHeadroom { targetHeadroom = target }
    }
}
