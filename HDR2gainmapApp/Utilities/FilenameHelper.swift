import Foundation

/// Helper to generate filenames with optional suffix
struct FilenameHelper {
    
    /// Generate a filename with optional suffix applied in a smart way
    static func generateFilename(baseName: String, suffix: String, extension ext: String) -> String {
        // Remove leading / trailing whitespace, and what can't be in a file name
        let trimmedSuffix = suffix.trimmingCharacters(in: .whitespaces)
            .replacingOccurrences(of: "/", with: "-")
            .replacingOccurrences(of: ":", with: "-")
        
        // If suffix is empty, return only base + extension
        guard !trimmedSuffix.isEmpty else {
            return "\(baseName).\(ext)"
        }
        
        // If suffix starts with underscore, use it as it is
        // Othwersie, add underscore
        let finalSuffix: String
        if trimmedSuffix.hasPrefix("_") {
            finalSuffix = trimmedSuffix
        } else {
            finalSuffix = "_\(trimmedSuffix)"
        }
        
        return "\(baseName)\(finalSuffix).\(ext)"
    }

    /// The output name of each of `sources`, in order. Sources that would share one (`photo.png` and
    /// `photo.tif`) get their own extension in it: `photo-png.heic`, `photo-tif.heic`. Pass the whole
    /// folder, also to export a part of it, so that a photo's name never depends on the selection.
    static func outputNames(for sources: [URL], suffix: String) -> [String] {
        func name(_ base: String) -> String { generateFilename(baseName: base, suffix: suffix, extension: "heic") }
        let plain = sources.map { name($0.deletingPathExtension().lastPathComponent) }
        let colliding = collidingNames(plain)
        return zip(sources, plain).map { source, plainName in
            guard colliding.contains(plainName.lowercased()) else { return plainName }
            return name("\(source.deletingPathExtension().lastPathComponent)-\(source.pathExtension.lowercased())")
        }
    }

    /// The output names that more than one entry of `names` would produce — e.g. `photo.png` and
    /// `photo.tif` both export to `photo.heic`. Compared case-insensitively, as on the default
    /// (case-insensitive) APFS/HFS+ volumes, where `Photo.heic` and `photo.heic` are the same file.
    /// Returns the colliding names lowercased.
    static func collidingNames(_ names: [String]) -> Set<String> {
        var seen = Set<String>(), colliding = Set<String>()
        for name in names {
            let key = name.lowercased()
            if !seen.insert(key).inserted { colliding.insert(key) }
        }
        return colliding
    }
}
