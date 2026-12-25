import AppKit

/// The app's Apple Help Book, built from `docs/GUIDE.md` by `Scripts/build_help_book.py`.
enum HelpBook {
    /// A heading of the guide, by its anchor (lowercase, hyphens for spaces).
    enum Page: String {
        case adjustingTheSDRImage = "adjusting-the-sdr-image"
    }

    static func open(_ page: Page) {
        guard let book = Bundle.main.object(forInfoDictionaryKey: "CFBundleHelpBookName") as? String else { return }
        NSHelpManager.shared.openHelpAnchor(page.rawValue, inBook: book)
    }
}
