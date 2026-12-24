import Foundation
import Observation

/// The image folders opened most recently, for File ▸ Open Recent. The app is sandboxed, so a path is
/// not enough to read a folder again after a relaunch: each entry is a security-scoped bookmark, made
/// while the app still has the access the user granted by choosing or dropping the folder.
@MainActor
@Observable
final class RecentFolders {
    static let shared = RecentFolders()

    struct Entry: Codable, Identifiable, Equatable {
        let path: String
        let bookmark: Data
        var id: String { path }
        var name: String { URL(fileURLWithPath: path).lastPathComponent }
    }

    private static let defaultsKey = "recentFolders"
    private static let maxCount = 10

    private(set) var entries: [Entry]

    private init() {
        let data = UserDefaults.standard.data(forKey: Self.defaultsKey) ?? Data()
        entries = (try? JSONDecoder().decode([Entry].self, from: data)) ?? []
    }

    /// Menu title of an entry: the folder name, plus its parent when two entries share the name.
    func title(of entry: Entry) -> String {
        guard entries.filter({ $0.name == entry.name }).count > 1 else { return entry.name }
        let parent = URL(fileURLWithPath: entry.path).deletingLastPathComponent().lastPathComponent
        return "\(entry.name) — \(parent)"
    }

    /// Puts `url` at the top of the list. A folder that can't be bookmarked is left out.
    func note(_ url: URL) {
        guard let bookmark = try? url.bookmarkData(options: .withSecurityScope) else { return }
        // Compared without symbolic links: the same folder can come in with two paths (/tmp, /private/tmp).
        let resolved = url.resolvingSymlinksInPath().path
        entries.removeAll { URL(fileURLWithPath: $0.path).resolvingSymlinksInPath().path == resolved }
        entries.insert(Entry(path: url.path, bookmark: bookmark), at: 0)
        entries = Array(entries.prefix(Self.maxCount))
        save()
    }

    /// The folder's URL (its access not started yet), or nil when it no longer exists.
    func resolve(_ entry: Entry) -> URL? {
        var isStale = false   // a stale bookmark still resolves; opening the folder makes a new one
        return try? URL(resolvingBookmarkData: entry.bookmark, options: .withSecurityScope,
                        relativeTo: nil, bookmarkDataIsStale: &isStale)
    }

    func remove(_ entry: Entry) {
        entries.removeAll { $0.id == entry.id }
        save()
    }

    func clear() {
        entries = []
        save()
    }

    private func save() {
        UserDefaults.standard.set(try? JSONEncoder().encode(entries), forKey: Self.defaultsKey)
    }
}
