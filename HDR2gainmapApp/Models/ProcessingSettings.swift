import Foundation
import Observation

/// Processing settings for a single image.
@Observable
class ProcessingSettings {
    
    // MARK: - Default values
    static let defaultTonemapRatio: Float = 0.2  // UI displays as 0.8 (reversed)
    static let defaultPercentile: Float = 0.999  // 99.900%
    static let defaultTargetHeadroom: Float = 1.0
    
    // MARK: - Tone mapping
    
    /// Method for determining source headroom
    enum SourceHeadroomMethod: String, Codable, CaseIterable {
        case peakMax     = "Peak Max"
        case percentile  = "Percentile"
        case direct      = "Direct"
    }
    
    /// Source headroom method
    var sourceHeadroomMethod: SourceHeadroomMethod = .peakMax
    
    // MARK: - Source headroom parameters
    
    /// Peak Max parameter: In [0, 1] — 0 = no clipping; 1 = headroom = 1 (no tone mapping toward SDR).
    var tonemapRatio: Float = defaultTonemapRatio
    
    /// Percentile parameter: Percentile in [0, 1] — e.g. 0.999 = 99.9th.
    var percentile: Float = defaultPercentile
    
    /// Direct parameter: If nil, uses a dynamic default (source = measuredHeadroom).
    var directSourceHeadroom: Float? = nil
    
    // MARK: - Target headroom parameters
    
    /// Whether to allow adjusting target headroom (advanced option)
    var adjustTargetHeadroom: Bool = false
    
    /// Target headroom value: If nil, uses default of 1.0 (SDR).
    var targetHeadroom: Float? = nil
    
    /// Whether the image's tone-mapping parameters differ from the defaults — drives the
    /// "modified" thumbnail badge and whether Reset is available.
    var isModifiedFromDefaults: Bool {
        switch sourceHeadroomMethod {
        case .peakMax:
            if tonemapRatio != Self.defaultTonemapRatio { return true }
        case .percentile, .direct:
            return true  // not the default (Peak Max) method
        }
        if adjustTargetHeadroom { return true }
        return false
    }

    /// Back to the state of a photo never touched, method included (not the overlay opacity, a display
    /// preference). nil = the dynamic defaults: measured source headroom, target 1.0.
    func resetDefaults() {
        sourceHeadroomMethod = .peakMax
        tonemapRatio = Self.defaultTonemapRatio
        percentile = Self.defaultPercentile
        directSourceHeadroom = nil
        adjustTargetHeadroom = false
        targetHeadroom = nil
    }

    /// Target headroom from the slider or its field; 1 is the default (a normal SDR image).
    func setTargetHeadroom(_ value: Float) {
        adjustTargetHeadroom = value != Self.defaultTargetHeadroom
        targetHeadroom = value
    }

    // MARK: - Visualization
    /// Opacity of the colorized clipped-pixel overlay on the SDR preview: 0 = hidden,
    /// 1 = fully opaque. Purely a display preference (not part of `isModifiedFromDefaults`
    /// nor the exported settings profile).
    var overlayOpacity: Float = 0.8
    var overlayColor: String = "magenta"
    
    init() {}
}
