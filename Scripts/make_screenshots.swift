// Takes every screenshot of the README, always from the same photos, parameters, settings and window size,
// so that new ones differ from the old ones only where the app (or macOS) changed.
//
//   swift Scripts/make_screenshots.swift [options]
//     --app PATH       use this build of the app (default: build it, ad-hoc signed, with its own preferences)
//     --out FOLDER     where the folders "light" and "dark" go (default: screenshots/)
//     --only A,B       only these images, by file name without "screenshot_" (e.g. settings,histograms;
//                      "main" is the first one of the README)
//     --display NAME   take them on this display (default: the main one)
//     --appearance X   only "light" or only "dark" (default: both, each in its folder; the README shows the one that
//                      matches the reader's; dark needs macOS in dark mode, light does not depend on it)
//
// Needs, for the app it is run from (Terminal): System Settings > Privacy & Security > Accessibility and
// Screen Recording. Hands off mouse and keyboard while it runs, about three minutes.
// Photos and their parameters: TestAssets/for_screenshots/. A normal clone leaves out the photos (600 MB); get them with
//   git lfs pull --include="TestAssets/for_screenshots" --exclude=""

import AppKit
import ApplicationServices
import ImageIO
import UniformTypeIdentifiers

// MARK: - Fixed conditions

/// The narrowest window; the height is then adjusted to the main photo, which fills the preview without borders.
let windowSize = CGSize(width: 960, height: 1240)
let bundleID = "it.vastunghia.HDR2gainmapApp.screenshots"
let accentColor = "4"        // blue
/// Name the folder of the photos has in the images.
let folderName = "Grossglockner 2025"
/// The photo most images are taken with.
let mainPhoto = "5D3_0372-HDR"
/// Fixed, so that Auto, whose result depends on the macOS version, is not involved.
let parametersFile = "settings_for_screenshots.json"
let settings = ["-heicExportQuality", "0.95", "-gainMapRGB", "YES", "-gainMapSubsampleFactor", "1",
                "-appleNativeMatch", "NO", "-pixelPeepZoomLevel", "200", "-autoClipTolerancePercent", "1",
                "-automaticUpdateCheck", "YES", "-rightPanelWidth", "300",
                "-reconstructionErrorMetric", "worstChannel",
                "-AppleLanguages", "(en)", "-AppleLocale", "en_US", "-AppleAccentColor", accentColor,
                "-AppleShowScrollBars", "WhenScrolling", "-ApplePersistenceIgnoreState", "YES"]

// MARK: - Helpers

func fail(_ message: String) -> Never {
    FileHandle.standardError.write(Data("error: \(message)\n".utf8))
    launched?.terminate()
    exit(1)
}

func pause(_ seconds: Double) { RunLoop.current.run(until: Date(timeIntervalSinceNow: seconds)) }

@discardableResult
func run(_ tool: String, _ arguments: [String], quiet: Bool = true) -> (status: Int32, output: String) {
    let process = Process(), pipe = Pipe()
    process.executableURL = URL(fileURLWithPath: tool)
    process.arguments = arguments
    process.standardOutput = pipe
    process.standardError = quiet ? FileHandle.nullDevice : FileHandle.standardError
    do { try process.run() } catch { fail("\(tool): \(error.localizedDescription)") }
    let data = pipe.fileHandleForReading.readDataToEndOfFile()
    process.waitUntilExit()
    return (process.terminationStatus, String(decoding: data, as: UTF8.self))
}

/// One element of the app's interface.
struct Element {
    let ref: AXUIElement

    func value(_ key: String) -> CFTypeRef? {
        var v: CFTypeRef?
        AXUIElementCopyAttributeValue(ref, key as CFString, &v)
        return v
    }
    func string(_ key: String) -> String { value(key) as? String ?? "" }
    var role: String { string("AXRole") }
    var texts: [String] { [string("AXTitle"), string("AXDescription"), string("AXValue")] }
    var children: [Element] { ((value("AXChildren") as? [AXUIElement]) ?? []).map(Element.init) }
    var frame: CGRect {
        var p = CGPoint.zero, s = CGSize.zero
        if let v = value("AXPosition") { AXValueGetValue(v as! AXValue, .cgPoint, &p) }
        if let v = value("AXSize") { AXValueGetValue(v as! AXValue, .cgSize, &s) }
        return CGRect(origin: p, size: s)
    }
    /// All the elements under this one, itself included.
    var all: [Element] { [self] + children.flatMap(\.all) }

    func find(_ role: String? = nil, _ matches: (String) -> Bool) -> Element? {
        all.first { e in (role == nil || e.role == role) && e.texts.contains(where: matches) }
    }
    func find(_ role: String? = nil, _ text: String) -> Element? { find(role) { $0 == text } }
    func press() { AXUIElementPerformAction(ref, "AXPress" as CFString) }
}

var launched: NSRunningApplication?
var app: Element { Element(ref: AXUIElementCreateApplication(launched!.processIdentifier)) }
var windows: [Element] { ((app.value("AXWindows") as? [AXUIElement]) ?? []).map(Element.init) }

func wait<T>(_ what: String, seconds: Double = 20, _ body: () -> T?) -> T {
    let end = Date(timeIntervalSinceNow: seconds)
    while Date() < end {
        if let found = body() { return found }
        pause(0.2)
    }
    fail("timed out waiting for \(what)")
}

func window(_ title: String) -> Element { wait("the window “\(title)”") { windows.first { $0.string("AXTitle").hasPrefix(title) } } }
var mainWindow: Element { window(folderName) }

/// Chooses a menu item, by its title (or the beginning of it).
func menu(_ name: String, _ item: String) {
    let bar = Element(ref: app.value("AXMenuBar") as! AXUIElement)
    guard let top = bar.children.first(where: { $0.string("AXTitle") == name }),
          let entry = top.children.first?.children.first(where: { $0.string("AXTitle").hasPrefix(item) })
    else { fail("no menu item \(name) > \(item)") }
    entry.press()
    pause(0.6)
}

func click(_ point: CGPoint) {
    for (type, delay) in [(CGEventType.mouseMoved, 0.1), (.leftMouseDown, 0.06), (.leftMouseUp, 0.4)] {
        CGEvent(mouseEventSource: nil, mouseType: type, mouseCursorPosition: point, mouseButton: .left)?.post(tap: .cghidEventTap)
        pause(delay)
    }
}
func click(_ element: Element) { click(CGPoint(x: element.frame.midX, y: element.frame.midY)) }

func key(_ code: CGKeyCode, _ flags: CGEventFlags = []) {
    for down in [true, false] {
        let event = CGEvent(keyboardEventSource: nil, virtualKey: code, keyDown: down)
        event?.flags = flags
        event?.post(tap: .cghidEventTap)
        pause(0.05)
    }
}

/// Types without depending on the keyboard layout.
func type(_ text: String) {
    for character in text {
        let units = Array(String(character).utf16)
        for down in [true, false] {
            let event = CGEvent(keyboardEventSource: nil, virtualKey: 0, keyDown: down)
            event?.flags = []
            event?.keyboardSetUnicodeString(stringLength: units.count, unicodeString: units)
            event?.post(tap: .cghidEventTap)
        }
        pause(0.012)
    }
}

/// Confirms an open panel, after going to `path` when given.
func openPanel(path: String? = nil) {
    _ = wait("the open panel") { windows.first { $0.string("AXTitle") == "Open" }?.find("AXButton", "Open") }
    pause(0.6)
    if let path {
        key(5, [.maskCommand, .maskShift])   // G: Go to Folder
        pause(1)
        type(path)
        pause(0.6)
        key(36)
        pause(1.2)
    }
    guard let button = windows.first(where: { $0.string("AXTitle") == "Open" })?.find("AXButton", "Open")
    else { fail("the open panel closed too early") }
    button.press()
    pause(1)
}

// MARK: - Images

func windowID(of element: Element) -> CGWindowID {
    wait("“\(element.string("AXTitle"))” to be on screen", seconds: 5) {
        let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID) as? [[String: Any]] ?? []
        let frame = element.frame
        return list.first { info in
            guard info[kCGWindowOwnerPID as String] as? pid_t == launched!.processIdentifier,
                  let bounds = info[kCGWindowBounds as String] as? NSDictionary,
                  let rect = CGRect(dictionaryRepresentation: bounds) else { return false }
            return abs(rect.minX - frame.minX) < 2 && abs(rect.minY - frame.minY) < 2 && abs(rect.width - frame.width) < 2
        }?[kCGWindowNumber as String] as? CGWindowID
    }
}

let temporary = FileManager.default.temporaryDirectory.appendingPathComponent("controluce-screenshots-\(getpid())")

func capture(_ element: Element) -> CGImage {
    let file = temporary.appendingPathComponent("capture.png")
    run("/usr/sbin/screencapture", ["-x", "-o", "-l\(windowID(of: element))", file.path])
    guard let data = try? Data(contentsOf: file), let source = CGImageSourceCreateWithData(data as CFData, nil),
          let image = CGImageSourceCreateImageAtIndex(source, 0, [kCGImageSourceShouldCacheImmediately: true] as CFDictionary)
    else { fail("no capture: allow Screen Recording for this terminal, then reopen it") }
    return image
}

/// Captures a window once it has stopped changing.
func settled(_ element: Element) -> CGImage {
    // Off the controls (bottom right corner of the main window), which change under the pointer.
    let corner = CGPoint(x: mainWindow.frame.maxX - 20, y: mainWindow.frame.maxY - 20)
    CGEvent(mouseEventSource: nil, mouseType: .mouseMoved, mouseCursorPosition: corner, mouseButton: .left)?.post(tap: .cghidEventTap)
    pause(0.8)
    var last: Data?
    for _ in 0..<60 {
        let image = capture(element)
        let data = image.dataProvider?.data as Data?
        let loading = element.find("AXStaticText") { $0.hasPrefix("Loading") || $0.hasPrefix("Measuring") } != nil
        if data == last, !loading { return image }
        last = data
        pause(0.7)
    }
    fail("the window keeps changing")
}

/// The images that show a photo are heavy, and the screenshots are bundled in the app: they are made smaller.
func reduced(_ image: CGImage, width: Int = 1600) -> CGImage {
    guard image.width > width else { return image }
    let height = Int((Double(image.height) * Double(width) / Double(image.width)).rounded())
    let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                            space: image.colorSpace ?? CGColorSpace(name: CGColorSpace.sRGB)!,
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.interpolationQuality = .high
    context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
    return context.makeImage()!
}

/// Two windows next to each other, aligned at the top, on a transparent background.
func sideBySide(_ left: CGImage, _ right: CGImage) -> CGImage {
    let gap = Int(16 * screen.backingScaleFactor), height = max(left.height, right.height)
    let context = CGContext(data: nil, width: left.width + gap + right.width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                            space: left.colorSpace ?? CGColorSpace(name: CGColorSpace.sRGB)!,
                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    context.draw(left, in: CGRect(x: 0, y: height - left.height, width: left.width, height: left.height))
    context.draw(right, in: CGRect(x: left.width + gap, y: height - right.height, width: right.width, height: right.height))
    return context.makeImage()!
}

func write(_ image: CGImage, _ name: String) {
    let url = output.appendingPathComponent(appearance).appendingPathComponent(name + ".png")
    guard let destination = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil)
    else { fail("cannot write \(url.path)") }
    CGImageDestinationAddImage(destination, image, nil)
    guard CGImageDestinationFinalize(destination) else { fail("cannot write \(url.path)") }
    print("  \(name).png  \(image.width) × \(image.height)")
}

/// Part of a window's capture; `area` is in screen points.
func part(_ image: CGImage, of element: Element, _ area: CGRect) -> CGImage {
    let scale = CGFloat(image.width) / element.frame.width
    let r = area.offsetBy(dx: -element.frame.minX, dy: -element.frame.minY)
    guard let cropped = image.cropping(to: CGRect(x: r.minX * scale, y: r.minY * scale, width: r.width * scale,
                                                  height: r.height * scale).integral)
    else { fail("empty crop") }
    return cropped
}

// MARK: - Options and checks

var options: [String: String] = [:]
var arguments = Array(CommandLine.arguments.dropFirst())
while let option = arguments.first {
    arguments.removeFirst()
    switch option {
    case "--app", "--out", "--only", "--display", "--appearance":
        guard let value = arguments.first else { fail("\(option) needs a value") }
        options[option] = value
        arguments.removeFirst()
    default: fail("unknown option \(option)")
    }
}
setvbuf(stdout, nil, _IOLBF, 0)   // progress shows line by line, piped too
let repo = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
let output = options["--out"].map { URL(fileURLWithPath: $0) } ?? repo.appendingPathComponent("screenshots")
let only = options["--only"].map { Set($0.split(separator: ",").map(String.init)) }
let appearances = options["--appearance"].map { [$0] } ?? ["light", "dark"]
guard Set(appearances).isSubset(of: ["light", "dark"]) else { fail("--appearance is light or dark") }
func wanted(_ names: String...) -> Bool { only == nil || !only!.isDisjoint(with: names) }

guard AXIsProcessTrusted() else {
    fail("allow Accessibility for this terminal in System Settings > Privacy & Security, then reopen it")
}
if appearances.contains("dark"), UserDefaults.standard.string(forKey: "AppleInterfaceStyle") != "Dark" {
    fail("macOS is in light mode: switch to dark in System Settings > Appearance, or use --appearance light")
}
if appearances.contains("dark"), !UserDefaults.standard.bool(forKey: "AppleReduceDesktopTinting") {
    print("note: dark windows take a slight tint from the wallpaper; to avoid it, turn off “Allow wallpaper tinting in windows” "
        + "in System Settings > Appearance")
}
if NSWorkspace.shared.runningApplications.contains(where: { $0.localizedName == "Controluce" }) {
    fail("Controluce is already open: close it first")
}
let screen: NSScreen = {
    guard let name = options["--display"] else { return NSScreen.screens[0] }
    guard let found = NSScreen.screens.first(where: { $0.localizedName.localizedCaseInsensitiveContains(name) })
    else { fail("no display “\(name)”; there are: " + NSScreen.screens.map(\.localizedName).joined(separator: ", ")) }
    return found
}()
if screen.backingScaleFactor < 2 {
    let id = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? CGDirectDisplayID ?? 0
    let modes = CGDisplayCopyAllDisplayModes(id, [kCGDisplayShowDuplicateLowResolutionModes: true] as CFDictionary) as? [CGDisplayMode] ?? []
    let retina = modes.filter { $0.pixelWidth == 2 * $0.width && $0.isUsableForDesktopGUI() }.sorted { $0.width < $1.width }
    var sharp: [String] = []
    for mode in retina where !sharp.contains("\(mode.width) × \(mode.height)") { sharp.append("\(mode.width) × \(mode.height)") }
    print("note: \(screen.localizedName) is at \(Int(screen.frame.width)) × \(Int(screen.frame.height)) without Retina scaling: images will "
        + "have half the detail. Sizes with Retina scaling: " + (sharp.isEmpty ? "none" : sharp.joined(separator: ", ")))
}
guard screen.visibleFrame.width >= windowSize.width, screen.visibleFrame.height >= windowSize.height else {
    fail("the window (\(Int(windowSize.width)) × \(Int(windowSize.height))) does not fit on \(screen.localizedName): "
        + "use a larger one with --display, or choose “More Space” in System Settings > Displays")
}

try? FileManager.default.createDirectory(at: temporary, withIntermediateDirectories: true)
for name in appearances {
    try? FileManager.default.createDirectory(at: output.appendingPathComponent(name), withIntermediateDirectories: true)
}

/// Read before the new images change the working copy.
let commit = run("/usr/bin/git", ["-C", repo.path, "describe", "--always", "--dirty"]).output
    .trimmingCharacters(in: .whitespacesAndNewlines)

// MARK: - App and photos

let appURL: URL
if let path = options["--app"] {
    appURL = URL(fileURLWithPath: path)
} else {
    print("Building the app…")
    let derived = repo.appendingPathComponent("build/screenshots")
    let result = run("/usr/bin/xcodebuild", [
        "-project", repo.appendingPathComponent("HDR2gainmapApp.xcodeproj").path, "-scheme", "HDR2gainmapApp",
        "-configuration", "Release", "-derivedDataPath", derived.path, "build", "ONLY_ACTIVE_ARCH=YES",
        "CODE_SIGN_IDENTITY=-", "CODE_SIGN_STYLE=Manual", "DEVELOPMENT_TEAM=", "PROVISIONING_PROFILE_SPECIFIER=",
        "PRODUCT_BUNDLE_IDENTIFIER=\(bundleID)"])
    guard result.status == 0 else { fail("the build failed:\n" + result.output.split(separator: "\n").suffix(15).joined(separator: "\n")) }
    appURL = derived.appendingPathComponent("Build/Products/Release/Controluce.app")
}

/// The app opens a copy of the folder (on APFS it takes no space), with the name to show.
let originals = repo.appendingPathComponent("TestAssets/for_screenshots")
let photoFolder = repo.appendingPathComponent("build/screenshots-photos/\(folderName)")
let profileFile = photoFolder.appendingPathComponent(parametersFile)
/// Not downloaded yet, a photo is a tiny Git LFS text file.
let photos = ((try? FileManager.default.contentsOfDirectory(atPath: originals.path)) ?? [])
    .filter { name in
        let size = try? originals.appendingPathComponent(name).resourceValues(forKeys: [.fileSizeKey]).fileSize
        return name.hasSuffix(".png") && (size ?? 0) > 10_000
    }.sorted()
do {
    let data = try Data(contentsOf: originals.appendingPathComponent(parametersFile))
    let profile = try JSONSerialization.jsonObject(with: data) as? [String: Any]
    let needed = (profile?["images"] as? [[String: Any]] ?? []).compactMap { $0["fileName"] as? String } + [mainPhoto + ".png"]
    let missing = Set(needed).subtracting(photos).sorted()
    if !missing.isEmpty {
        fail("missing photos: " + missing.joined(separator: ", ")
            + "\nget them with: git lfs pull --include=\"TestAssets/for_screenshots\" --exclude=\"\"")
    }
    // Made again each time: the photos may have changed.
    try? FileManager.default.removeItem(at: photoFolder)
    try FileManager.default.createDirectory(at: photoFolder, withIntermediateDirectories: true)
    for name in photos + [parametersFile] {
        try FileManager.default.copyItem(at: originals.appendingPathComponent(name), to: photoFolder.appendingPathComponent(name))
    }
} catch { fail(error.localizedDescription) }

// MARK: - Session

var appearance = ""   // the one being taken

/// Opens the app, takes the images in the current appearance and closes it.
func takeImages() {
    var windowSize = windowSize   // adjusted below
    print("Opening the app (\(appearance)): hands off mouse and keyboard…")
    let configuration = NSWorkspace.OpenConfiguration()
    configuration.arguments = settings + (appearance == "light" ? ["-NSRequiresAquaSystemAppearance", "YES"] : [])
    configuration.createsNewApplicationInstance = true
    NSWorkspace.shared.openApplication(at: appURL, configuration: configuration) { running, error in
        let message = error?.localizedDescription
        DispatchQueue.main.async {
            if let running { launched = running } else { fail(message ?? "the app did not open") }
        }
    }
    _ = wait("the app") { launched }
    _ = wait("the first window") { windows.first }
    launched!.activate()
    pause(1)

    /// Top left corner of the window, centered on the display (in the coordinates of the interface, from the top).
    let origin = CGPoint(x: (screen.visibleFrame.midX - windowSize.width / 2).rounded(),
                         y: (NSScreen.screens[0].frame.maxY - screen.visibleFrame.maxY + 10).rounded())
    /// Moves and resizes a window; while it is busy a request can get lost, so it is repeated. The position can end up
    /// a little different: macOS keeps windows below the menu bar.
    func place(_ element: Element, at point: CGPoint, size: CGSize? = nil) {
        for _ in 0..<10 {
            var p = point
            AXUIElementSetAttributeValue(element.ref, "AXPosition" as CFString, AXValueCreate(.cgPoint, &p)!)
            if var s = size { AXUIElementSetAttributeValue(element.ref, "AXSize" as CFString, AXValueCreate(.cgSize, &s)!) }
            pause(0.5)
            let now = element.frame
            if abs(now.minX - p.x) < 60, abs(now.minY - p.y) < 60,
               size == nil || (abs(now.width - size!.width) < 1 && abs(now.height - size!.height) < 1) { return }
        }
        let now = element.frame
        fail("a window should be at \(point), size \(size.map { "\($0)" } ?? "any"), but it is at \(now.origin), size \(now.size): "
            + "the display may be too small")
    }

    menu("File", "Open Tone-Mapping Parameters")
    openPanel(path: profileFile.path)
    openPanel()   // the folder of the photos, already selected: the parameters are next to them
    place(mainWindow, at: origin, size: windowSize)

    /// Shows a photo, and checks that it is the current one.
    func show(_ photo: String) {
        let title = { mainWindow.string("AXTitle") + " " + mainWindow.string("AXDescription") }
        if title().contains("\(photo),") { return }
        guard let thumbnail = mainWindow.find("AXButton", photo) else { fail("no thumbnail for \(photo)") }
        click(thumbnail)
        _ = wait("the photo \(photo)") { title().contains("\(photo),") ? true : nil }
    }
    _ = wait("the thumbnails") { mainWindow.find("AXButton", (photos.last! as NSString).deletingPathExtension) }

    /// An element of the main window, by one of its texts.
    func item(_ text: String, _ role: String? = nil) -> Element {
        wait("“\(text)”", seconds: 8) { mainWindow.find(role) { $0.hasPrefix(text) } }
    }
    /// The side panel, from the top of one element to the bottom of another.
    func panel(_ top: String, _ bottom: String, margin: CGFloat = 12) -> CGRect {
        let w = mainWindow.frame, y = item(top).frame.minY - 11
        return CGRect(x: w.maxX - 299, y: y, width: 299, height: item(bottom).frame.maxY + margin - y)
    }
    func save(_ name: String, _ image: CGImage, _ area: CGRect) {
        write(part(image, of: mainWindow, area), "screenshot_" + name)
    }

    // The images

    show(mainPhoto)
    menu("View", "Tonemapped SDR")
    var frame: CGRect { mainWindow.frame }
    /// Where the photo is shown, and the row under it.
    let toolbarHeight = wait("the toolbar") { mainWindow.find("AXToolbar") { _ in true } }.frame.height
    func measuredPreview() -> CGRect {
        CGRect(x: frame.minX, y: frame.minY + toolbarHeight, width: frame.width - 300,
               height: item("Color Space").frame.minY - 15 - frame.minY - toolbarHeight)
    }
    let photoAspect: CGFloat = {
        guard let source = CGImageSourceCreateWithURL(photoFolder.appendingPathComponent(mainPhoto + ".png") as CFURL, nil),
              let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let w = properties[kCGImagePropertyPixelWidth] as? CGFloat, let h = properties[kCGImagePropertyPixelHeight] as? CGFloat
        else { fail("cannot read \(mainPhoto).png") }
        return w / h
    }()
    let current = measuredPreview()
    windowSize.height += (current.width / photoAspect - current.height).rounded()
    place(mainWindow, at: origin, size: windowSize)
    let previewArea = measuredPreview()
    print("Window: \(Int(frame.width)) × \(Int(frame.height)), photo: \(previewArea.width) × \(previewArea.height)")
    /// Upper part of the photo, where the clipped pixels are.
    let summit = CGRect(x: previewArea.minX, y: previewArea.minY + 1, width: previewArea.width, height: previewArea.height * 0.5)
    let infoRow = CGRect(x: frame.minX, y: previewArea.maxY, width: previewArea.width, height: 58)

    if wanted("histograms", "preview_modes", "clipping_mask", "auto_mode", "slider_peakmax") {
        let image = settled(mainWindow)
        if wanted("histograms") { save("histograms", image, panel("HDR Input", "Clipping Overlay")) }
        if wanted("preview_modes") {
            save("preview_modes", image, CGRect(x: frame.minX, y: frame.minY, width: frame.width, height: toolbarHeight))
        }
        if wanted("clipping_mask") { write(reduced(part(image, of: mainWindow, summit)), "screenshot_clipping_mask") }
        if wanted("auto_mode") { save("auto_mode", image, panel("Source Headroom", "Auto", margin: 7)) }
        if wanted("slider_peakmax") { save("slider_peakmax", image, panel("Source Headroom", "Brighter")) }
    }
    for (method, name) in [("Percentile", "slider_percentile"), ("Direct", "slider_direct")] where wanted(name) {
        click(item(method, "AXRadioButton"))
        save(name, settled(mainWindow), panel("Source Headroom", "Brighter"))
    }
    if wanted("slider_percentile", "slider_direct") { click(item("Peak Max", "AXRadioButton")) }
    if wanted("slider_target") {
        click(item("Target Headroom", "AXButton"))
        save("slider_target", settled(mainWindow), panel("Target Headroom", "Leave at 1"))
        click(item("Target Headroom", "AXButton"))
    }
    if wanted("EDR_readout") {
        menu("View", "HDR Input")
        save("EDR_readout", settled(mainWindow), infoRow)
    }
    if wanted("settings") {
        menu("Controluce", "Settings")
        for (pane, name) in [("General", "screenshot_settings_general"), ("Export", "screenshot_settings")] {
            let settingsWindow = wait("Settings") { windows.first { $0.find("AXToolbar") { _ in true }?.find("AXButton", pane) != nil } }
            place(settingsWindow, at: CGPoint(x: origin.x + 40, y: origin.y + 40))
            click(settingsWindow.find("AXButton", pane)!)
            write(settled(window(pane)), name)
        }
        click(wait("the close button") { windows.first { $0.string("AXTitle") == "Export" }?.all.first { $0.string("AXSubrole") == "AXCloseButton" } })
    }
    if wanted("stats_panel", "main") {
        _ = settled(mainWindow)   // no legend before the clipping is measured
        menu("View", "Show Clipping Legend")
        let legend = window("Clipping Legend")
        place(legend, at: CGPoint(x: origin.x + 40, y: origin.y + 40))
        let legendImage = settled(legend)
        if wanted("stats_panel") { write(legendImage, "screenshots_stats_panel") }
        click(legend.all.first { $0.string("AXSubrole") == "AXCloseButton" }!)
        if wanted("main") {
            menu("View", "Compare")
            _ = settled(mainWindow)
            let side = { mainWindow.all.first { $0.texts.contains { $0.hasPrefix("Right side") } } }
            click(wait("the menu of the right side") { side() })
            pause(0.4)
            for code in [125, 125, 36] { key(CGKeyCode(code)); pause(0.15) }   // second item: Tonemapped SDR
            _ = wait("SDR on the right side") { side()?.texts.contains { $0.contains("Tonemapped SDR") } == true ? true : nil }
            write(reduced(sideBySide(settled(mainWindow), legendImage), width: 1800), "screenshot")
        }
    }

    launched!.terminate()
    _ = wait("the app to quit") { launched!.isTerminated ? true : nil }
    launched = nil
}

for name in appearances {
    appearance = name
    takeImages()
}

// MARK: - The conditions they were taken in

if only == nil, appearances.count == 2 {
    let version = Bundle(url: appURL)?.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "?"
    let text = """
        Taken by Scripts/make_screenshots.swift
        Controluce \(version) (\(commit))
        macOS \(ProcessInfo.processInfo.operatingSystemVersionString)
        Display: \(screen.localizedName), scale \(Int(screen.backingScaleFactor)), HDR headroom up to \(String(format: "%.1f", screen.maximumPotentialExtendedDynamicRangeColorComponentValue))

        """
    try? text.write(to: output.appendingPathComponent("taken_with.txt"), atomically: true, encoding: .utf8)
}
try? FileManager.default.removeItem(at: temporary)
print("Done: \(output.path)")
