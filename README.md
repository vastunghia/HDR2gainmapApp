<p align="center">
  <img width="160" height="160" src="HDR2gainmapApp/Assets.xcassets/AppIcon.appiconset/AppIcon_512.png">
</p>

<h1 align="center">Controluce</h1>

<p align="center"><b>HDR Gain Mapper</b></p>

<p align="center">
  <b>Take full creative control of your HDR photos and export them as gain-map HEICs that look right across your Apple devices — iPhone, iPad, Mac, iCloud and Safari.</b>
</p>

<p align="center">
  🎉🎨 <img src="https://img.shields.io/badge/NOW_WITH_RGB_GAIN_MAPS!-d50000?style=for-the-badge" alt="Now with RGB gain maps!"> 🎨🎉
</p>

<p align="center">
  <a href="https://github.com/vastunghia/HDR2gainmapApp/releases/latest"><img src="https://img.shields.io/github/v/release/vastunghia/HDR2gainmapApp?label=latest%20release&sort=semver" alt="Latest release"></a>
  <a href="https://github.com/vastunghia/HDR2gainmapApp/releases"><img src="https://img.shields.io/github/downloads/vastunghia/HDR2gainmapApp/total?label=downloads" alt="Downloads"></a>
  <img src="https://img.shields.io/badge/platform-macOS%2015%2B-blue" alt="Platform macOS 15+">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue" alt="License: MIT"></a>
</p>

<p align="center">
  <a href="https://github.com/vastunghia/HDR2gainmapApp/releases/latest"><b>⬇️ Download the latest release</b></a>
</p>

<picture><source media="(prefers-color-scheme: dark)" srcset="screenshots/dark/screenshot.png"><img alt="Controluce Screenshot" src="screenshots/light/screenshot.png"></picture>

## The problem

Modern Apple devices can show **true HDR photos** using a *gain map*: an SDR
base image plus a recipe to reconstruct the HDR rendition on capable displays. The catch is getting
there. Export HDR from your editor and you typically end up with one of two bad outcomes — a flat SDR
file that throws away your highlights, or an HDR file whose gain map gets **stripped the moment it
syncs through iCloud** or opened by non-Apple software.

**Controluce** (formerly *HDR2gainmap App*) closes that gap. It takes a pure HDR file — a 16-bit PNG
or TIFF with a PQ/HLG transfer — and writes a
**HEIC with an embedded, standards-based gain map** — the same ISO 21496-1 format Apple itself writes
for native HDR captures. Crucially, it gives you **full creative control over how the HDR is
tone-mapped to the SDR base**, so the photo looks exactly how you want it on *both* HDR and SDR
displays — and survives iCloud sync intact.

This is the tail end of a real photographer's workflow: **shoot RAW → edit in HDR (e.g. Lightroom) →
export an HDR PNG/TIFF → Controluce → a gain-map HEIC you can drop straight into your iCloud library.**

## Who is it for

- **Photographers shooting and editing in HDR** (Lightroom HDR and similar) who want their work to
  display as true HDR across their devices.
- **Anyone in the Apple ecosystem** who needs HDR photos that sync through iCloud without losing the
  gain map, and render correctly in Photos, Preview, Safari, and QuickLook.
- **People who care about standards** — the gain map follows ISO 21496-1 rather than a proprietary
  Apple scheme, so non-Apple software that reads HEIC and supports ISO gain maps (e.g. Adobe's Gain
  Map Demo App) shows it too.
- **Anyone who wants the SDR base to look good**, not just the HDR — with precise, visual control
  over tone-mapping instead of a black-box automatic conversion.

## Highlights (pun intended)

- **🎛️ Full creative control of the SDR base** — three tone-mapping methods (Peak Max, Percentile,
  Direct) let you decide exactly how HDR highlights roll off into SDR, instead of accepting whatever
  an automatic converter produces.
- **🎨 RGB gain maps (new!)** — reconstruct each color channel independently for truer highlight
  colors, not just a single luminance curve — and now the default (a monochrome gain map is still
  available).
- **👁️ See every stage, live** — a multi-view preview switches between **HDR Input**, **Tonemapped
  SDR**, **Gain Map**, **SDR + Gain Map (Final Output)** and **Reconstruction Error**, all updating in
  real time as you drag the sliders. A draggable **comparison slider** wipes between any two views.
- **🌟 True HDR (EDR) preview** — on HDR-capable displays, highlights are shown with real headroom,
  with a live readout of how much display headroom you currently have (in stops).
- **📦 Standards-based, sync-safe output** — **ISO 21496-1 gain maps** recognized across the Apple
  ecosystem *and* by standards-compliant non-Apple software, with original metadata preserved.
- **📊 Lightroom-style histograms** — split-axis HDR/SDR histograms with always-on clipping
  statistics and an interactive clipping legend.
- **🗂️ Batch-friendly** — batch export with progress tracking; every image's tone-mapping parameters
  are saved automatically, and can also be saved to a profile to share a look or move to another Mac.
- **⌨️ Command-line tool included** — a companion CLI (`controluce`) runs the same conversion
  engine headlessly, for scripting and batch automation.

## Full feature list

<details>
<summary><b>Preview &amp; inspection</b></summary>

- **Multi-view preview**: switch the preview between five live views — **HDR Input**, **Tonemapped
  SDR**, **Gain Map**, **SDR + Gain Map (Final Output)** and **Reconstruction Error** — to inspect the
  HDR source, your SDR base, the gain map itself, the *actual reconstructed export*, and where that
  export departs from the original, before you write a single file.
- **True HDR (EDR) preview** on HDR-capable displays, with a live **Display Headroom** readout in
  stops, so you can judge highlights as they will really appear.
- **Image comparison slider**: place any two of the views side by side with a draggable divider
  (e.g. *HDR Input* vs *Final Output*) to spot differences directly.
- **Pixel-peeping zoom** (100 % / 200 % / 400 %, configurable) with click-to-zoom and drag-to-pan,
  available in every view.
- **Real-time clipped-pixel overlay** (multi-color visualization highlighting which channels are
  being clipped) with adjustable opacity.
- **Live HDR and SDR histograms** with a Lightroom-style split-axis layout (sRGB curve for SDR,
  logarithmic for HDR), each with its key number: the peak of the HDR input in stops, and the share of
  clipped pixels in the SDR base.
- **Detailed clipping statistics**, channel by channel, in an interactive legend window.

</details>

<details>
<summary><b>Tone-mapping control</b></summary>

- **Three tone-mapping control methods** for precise control over SDR rendering (more info below):
  - **Peak Max**: Most intuitive, high-level control.
  - **Percentile**: Sets the headroom by luminance percentile, e.g. so that the brightest 0.1% of
    pixels lie above it.
  - **Direct**: Low-level control allowing you to manually select source / target headroom.

</details>

<details>
<summary><b>Output &amp; metadata</b></summary>

- **ISO 21496-1 compliant gain maps** — the standards-based format Apple itself writes for native HDR
  captures, recognized both across the Apple ecosystem and by standards-compliant non-Apple software.
- **RGB or monochrome gain maps** — a per-channel **RGB** gain map by default, which reconstructs each
  channel independently for truer highlight colors, or a smaller single-luminance **monochrome** one.
- **Configurable gain map resolution** (full 1× by default for maximum fidelity, or half ½× to shrink the file).
- **Metadata preserved** in output files.

</details>

<details>
<summary><b>Workflow &amp; navigation</b></summary>

- **Batch export** of all the images or only the ones you marked, with progress tracking and an optional
  filename suffix; the running batch can be **cancelled** at any time (it stops promptly — the image being
  processed is not written — and a summary reports what was done). Exports run in the background, so
  the app stays responsive; an existing output file is only replaced once the new one has been fully
  encoded, so a failed or cancelled export never destroys a previous one. Two images that would
  produce the same output name (e.g. `photo.png` and `photo.tif`) get their original format in it
  (`photo-png.heic`, `photo-tif.heic`). At the end, a short summary takes you to the files in the
  Finder and lists only the images that need attention.
- **Automatic saving of tone-mapping parameters**: every change (parameters, the "ready for export"
  flag, the export filename suffix) is saved automatically for the folder, and restored when you open the
  same folder again — nothing to remember, nothing lost when you quit.
- **Save / open tone-mapping parameters**: save the per-image tone-mapping parameters of a
  whole folder to a portable JSON profile and re-apply them later — ideal for sharing a look or moving
  your work to another machine (only images you actually customized are stored; any images listed in
  the profile but missing from the folder are reported when opening it).
- **Open Folder and Open Recent**: open another folder at any time from the **File menu** (⌘O), pick one
  of the last ten from **Open Recent**, or drop a folder on the window.
- **Everything from the keyboard**: the views (⌘1–5), Compare (⇧⌘C), zoom (⌘+ / ⌘0), export (⌘E / ⇧⌘E),
  Auto (⌘U) and the rest are in the **View**, **Image** and **File** menus with their shortcuts.
- **Fast thumbnail navigation**: browse images from the bottom thumbnail bar, or move to the
  previous/next image with the **←/→ arrow keys** (the selected thumbnail scrolls into view). While a
  slider has the keyboard focus, the arrow keys adjust it instead.
- **Thumbnail status badges**: a **"tone-mapping parameters modified"** badge flags thumbnails whose
  tone-mapping differs from the defaults, and a user-toggled **"ready for export"** flag (press the
  **M** key on the current image, or click the circle on any thumbnail) lets you mark the shots you have
  finished, then export just those with **Export Marked Images** — the flag is saved automatically with
  the folder's parameters (and in saved profiles).
- **Thumbnail menu**: Control-click any thumbnail to mark it, run Auto on it, reset it, export it or show
  it in the Finder, without leaving the photo you are working on.

</details>

<details>
<summary><b>Performance</b></summary>

- **Background pre-loading**: when you select an image, its neighbours (next and previous) are warmed
  in the background so sequential browsing feels near-instant — without slowing down work on the
  current image.
- **Metal-accelerated** histogram and peak luminance calculation.

</details>

Where does the output work?

- **Across the entire Apple ecosystem** — the SDR or the HDR version is displayed correctly based on
  the viewer's display capability:
  - macOS (Photos, Preview, Safari, QuickLook)
  - iOS and iPadOS (Photos, Files, Safari)
  - iCloud Photo Library (sync will **not** strip gain maps, unlike many other methods)
  - any app that uses Apple's native image rendering pipeline
- **Non-Apple software** — software that reads HEIC *and* implements ISO 21496-1 gain maps (e.g.
  Adobe's Gain Map Demo App, see [Verifying Output](#verifying-output)).
- **Web browsers** — Safari only. Chrome and Firefox do not open HEIC files at all (their gain-map
  support covers JPEG and AVIF), so for the web the image has to be converted to one of those formats.

## Input Format Requirements

The application accepts **HDR PNG and TIFF files** with the following specifications:

- **Transfer function**: PQ (Perceptual Quantizer / ST.2084) or HLG — i.e. any ITU-R BT.2100 HDR transfer
- **Color Space**: wide-gamut (e.g. Display P3 or BT.2020); other primaries are converted automatically
- **Bit Depth**: 16-bit per channel (what HDR editors export; 8-bit files are not rejected, but 8 bits
  are too few for a PQ/HLG curve and band visibly)
- **Channels**: RGB or RGBA. Transparency is not kept: transparent areas become black in the exported
  file (partly transparent pixels are blended with black), and the app warns you when an image has any.
  Lightroom can leave some along the edges after a rotation or lens correction — crop them out first
- **File Extensions**: `.png`, `.tif`, `.tiff`

The HDR transfer function is detected directly from the file's color space, so HDR images
exported by editors that embed a custom (unnamed) ICC profile are recognized too.

### Verifying Your HDR Files

You can inspect a file's color space with macOS command-line tools:
```bash
sips -g all your_image.png | grep -E "space|profile"
```

A PQ-tagged file reports a `PQ` / `ST 2084` color space. Note that some editors export genuine
HDR with a generically named profile (e.g. just `Display P3`) — these are still accepted, as the
app reads the embedded transfer function rather than relying on the profile name.

## How It Works

### 1. Tone-Mapping (HDR → SDR Base Image)

The application uses Apple's `CIToneMapHeadroom` filter from Core Image to generate the SDR base image. This filter accepts two key parameters:

- **Source Headroom**: The relative headroom of the input HDR image (ratio of peak luminance to reference HDR paper white, typically 203 nits)
- **Target Headroom**: The desired headroom for the output (1.0 for standard SDR)

#### Understanding the controls

Two parameters shape the whole result — **Source Headroom** and **Target Headroom** — and everything else (the three methods, the sliders, the Auto button) is just a way to set them.

- **Target Headroom** should be left at **1.0** in almost every case; it is not the creative control. It lives in its own *Advanced* section (off by default) and you can tweak it to push the look into extreme/creative territory, but as a rule it stays put.
- **Source Headroom** is the key control. It decides **how many pixels clip** (exceed white) in the tone-mapped SDR base — which is exactly the trade-off you are dialing in:
  - **Few clipped pixels** (at the limit, zero) → a faithful reconstruction of the image, both in the SDR base and — above all — in the HDR result (SDR + gain map), but an SDR base that may look **too dark**.
  - **More clipped pixels** → an SDR base that is **brighter** on average, but the detail in the brightest parts of the image gets distorted ("mangled") in both the SDR base and the HDR reconstruction.

The three methods below are simply three ways to arrive at a Source Headroom value; they all act on **that parameter only**. For the same resulting Source Headroom the output is identical, whichever method you used — so pick whichever feels most intuitive. (Target Headroom is set independently, in its own section.)

> The same explanation is available in-app via the **?** button in the header of the *Tone-Mapping Parameters* section.

#### Source Headroom Methods

Whatever the method, the slider goes the same way: to the left the SDR image gets **brighter** and more
highlights clip; to the right it **keeps the highlights** and gets darker. You can also type an exact value in
the field above the slider. **Reset to Defaults** goes back to Peak Max at 0.80.

**Peak Max**

<picture><source media="(prefers-color-scheme: dark)" srcset="screenshots/dark/screenshot_slider_peakmax.png"><img alt="Controluce Screenshot - Peak Max Slider" src="screenshots/light/screenshot_slider_peakmax.png"></picture>

- Derives source headroom from the measured headroom `H` and the slider value `r`:
  `sourceHeadroom = 1 + H − H^(1 − r)`
- `r` = 0.0 → source headroom 1 (no compression: everything brighter than SDR white clips);
  `r` = 1.0 → source headroom `H` (full compression: the whole range is squeezed into SDR); default 0.8
- Provides intuitive creative control over highlight roll-off

**In a nutshell:** drag to the right to 'crunch' all pixels into the SDR space; drag to the left to leave pixels as they are, ending up with all original pixels brighter than standard white being clipped in the final SDR image.

**Percentile**

<picture><source media="(prefers-color-scheme: dark)" srcset="screenshots/dark/screenshot_slider_percentile.png"><img alt="Controluce Screenshot - Percentile Slider" src="screenshots/light/screenshot_slider_percentile.png"></picture>

- Builds a cumulative distribution function (CDF) from the image's luminance histogram
- Sets source headroom to the luminance at a user-selected percentile (e.g. at 99.9%, the default,
  the brightest 0.1% of pixels by luminance lie above it)
- Robust against outliers and specular highlights
- Uses a non-linear slider mapping for precise control in the 95-99.999% range

**In a nutshell:** picks the headroom by how many of the brightest pixels you are willing to sacrifice. Drag to the left (95%) to let the brightest 5% of pixels exceed it — a brighter SDR base, more clipping; drag to the right (99.999%) to keep all but the brightest 0.001% within it — a darker, more faithful base.

> The percentile ranks pixels by **luminance**, while a pixel counts as clipped as soon as **any one
> channel** reaches white — so the share of clipped pixels in the SDR base is usually larger than
> 100% minus the percentile, especially in saturated highlights (on one of our test images, 99.9% left
> about 0.75% of pixels clipped). Check the clipping readout above the SDR histogram for the real figure.

**Direct**

<picture><source media="(prefers-color-scheme: dark)" srcset="screenshots/dark/screenshot_slider_direct.png"><img alt="Controluce Screenshot - Direct Slider" src="screenshots/light/screenshot_slider_direct.png"></picture>

- Exposes the raw `CIToneMapHeadroom` source-headroom parameter directly
- Defaults to the measured peak luminance
- Useful for matching specific technical requirements or recreating known tone curves

**In a nutshell:** this control lets you set the Source Headroom value directly.

#### Target Headroom

Everything above sets the **Source Headroom**. The **Target Headroom** is a *different* parameter — it
is *not* one of the Source Headroom methods. It lives in its own section, closed by default, so it stays
out of the way until you deliberately reach for it.

<picture><source media="(prefers-color-scheme: dark)" srcset="screenshots/dark/screenshot_slider_target.png"><img alt="Controluce Screenshot - Target Headroom Slider" src="screenshots/light/screenshot_slider_target.png"></picture>

In normal use, **leave Target Headroom at 1.0** (standard SDR) — it is not the creative control. Its
slider works exactly like the **Direct** method does for Source Headroom: it sets the
`CIToneMapHeadroom` target parameter directly. You would only move it off 1.0 to push the look into
deliberately extreme/creative territory.

#### Automatic Source Headroom ("Auto")

The **Auto** button picks the Source Headroom for you. It searches for the **lowest** Source Headroom that still keeps clipping within a small tolerance — specifically the fraction of pixels clipped in **any single R/G/B channel**, capped at the *Auto clipping limit* set in Settings (default 1%).

<picture><source media="(prefers-color-scheme: dark)" srcset="screenshots/dark/screenshot_auto_mode.png"><img alt="Controluce Screenshot - Automatic Source Headroom (Auto)" src="screenshots/light/screenshot_auto_mode.png"></picture>

Working per channel (rather than on overall clipping) curbs single-channel clipping — for example a clipped red channel that would otherwise tint the highlights. As with setting it by hand, a **lower** limit yields a more faithful but darker SDR base, while a **higher** limit yields a brighter base with more clipping.

The value Auto finds is written into the currently active method's parameter, so you can keep fine-tuning from there. **Auto for All Images**, in the menu of its arrow, runs the same search on every loaded image (each with its own active method and target headroom), processed in parallel across the machine's CPU cores.

### 2. Gain Map Generation

After tone-mapping, the app builds the gain map from the pair of images:

- the base SDR image, prepared according to your taste
- the original HDR image, from which the gain map is derived

The gain map encodes the per-pixel boost needed to reconstruct the HDR rendition from the SDR base, so the image displays as the original HDR on capable displays and as the SDR base everywhere else.

The app computes the gain map itself, pixel by pixel, in linear Display P3: for each pixel it takes the ratio between the HDR and SDR values and stores it log-encoded and normalized to the image's peak, up to a maximum of 3 stops (8× SDR white). Apple's decoder caps the headroom at that value, and files declaring more came out darker than intended. By default this is done **per channel — an RGB gain map**, which reconstructs each channel independently and keeps highlight colors truer; you can instead choose a **single-luminance monochrome gain map** (smaller, but it scales all channels equally) in the Settings window. The computed gain map is then attached as a standards-based **ISO 21496-1** auxiliary image and written into the HEIC by ImageIO (see Section 3) — the same format Apple itself writes for native HDR captures on recent systems, recognized both across the Apple ecosystem and by standards-compliant non-Apple software.

> **Note:** computing the gain map directly is what makes the RGB option possible — on macOS 15 Core Image only emits a luminance gain map. Earlier versions let Core Image compute the (monochrome) gain map; that path has been removed.

> **Note:** earlier versions instead embedded the legacy Apple `HDRGainMap` scheme together with Maker Apple metadata (MakerNote tags 33 and 48). That path has been removed in favor of the ISO 21496-1 format.

### 3. Final Export

Once the gain map has been computed, the app writes the final HEIC by combining the SDR base, the gain map, and the preserved source metadata — in a **single write to disk**. The SDR base is encoded as the primary 10-bit image and the gain map is attached under the standard `kCGImageAuxiliaryDataTypeISOGainMap` slot (with matching ISO 21496-1 binary metadata) by ImageIO, all in one pass. The gain map is stored at full resolution by default, or subsampled if you pick half resolution in the Settings window. A small thumbnail (up to 416 px, about 35 KB) is embedded too, as in native iPhone photos. Original Exif/TIFF/GPS metadata is preserved: the app appends itself to the `Software` tag and strips the legacy Apple MakerNote headroom tags (33 & 48) so the modern ISO scheme is emitted rather than the legacy Apple one (the **Match iPhone HDR photo format** setting writes both).

> **Note:** earlier versions let Core Image compute and embed the gain map into an in-memory HEIC, then re-encoded that buffer into the ISO 21496-1 layout (and an even older one wrote the HEIC to disk twice); both gain-map kinds are now assembled directly as ISO 21496-1 in a single write.

The export and preview options (quality, gain map resolution, RGB vs monochrome, zoom level, …) live in the **Settings window** — see [The Settings window](#the-settings-window) below.

## Previewing & Inspecting Your Conversion

Crafting a good gain map is an iterative, visual process, so the app lets you inspect every stage of
the conversion in real time — not just the SDR base.

### Five live views

The view buttons in the toolbar (or **View** menu, ⌘1–5) switch the main preview between five views,
all of which update live (debounced) as you move the tone-mapping sliders:

<picture><source media="(prefers-color-scheme: dark)" srcset="screenshots/dark/screenshot_preview_modes.png"><img alt="Controluce Screenshot - The toolbar with the five views, Compare and Export" src="screenshots/light/screenshot_preview_modes.png"></picture>

- **HDR Input** — the original HDR source, rendered in true HDR on capable displays (see EDR below).
- **SDR** (Tonemapped SDR) — the SDR base image, with the multi-color clipped-pixel overlay (opacity
  adjustable, including fully hidden).
- **Gain Map** — the standalone gain map, so you can see exactly where (and how strongly) HDR detail
  is being encoded.
- **Final Output** (SDR + Gain Map) — the HDR rendition *reconstructed from the SDR base and the gain
  map*, i.e. what the exported HEIC will actually look like on an HDR display. This is rebuilt in
  memory from the same encoder used for export, so it faithfully previews the final result (encoded
  at maximum quality, so it does not show the compression of a lower Quality setting).
- **Error** (Reconstruction Error) — a heatmap of the difference between the HDR Input and the Final Output,
  drawn over a dimmed grayscale of the image, so you can see where the exported file departs from the
  original and by how much. Two measures, picked in the row under the image:
  - **Worst Channel** — the largest error among R, G and B, in stops (yellow → red): it shows color
    shifts as well as brightness errors.
  - **Luminance** — the brightness error alone, with its sign: blue where the exported file is
    darker than the original, red where it is brighter.

  The color reaches full strength at ½ stop. Next to the legend, two numbers summarize the whole
  image: the mean error and the share of pixels off by more than ¼ stop. Errors below about 2 nit are
  ignored. Typical sources of error are the gain map's resolution (½× softens edges), a monochrome
  gain map on saturated colors, and fine color texture.

### True HDR (EDR) preview

On HDR-capable displays, the HDR views are rendered through a dedicated Metal surface so the system's
**Extended Dynamic Range** is actually engaged — highlights are shown with real headroom rather than
tone-mapped down. With one of these views on screen, the row under the image ends with a live **Display
Headroom** readout (in stops), so you can tell at a glance how much HDR range your display is currently
providing; a warning icon means it is providing none. Hold the pointer on it to see the most the display
can give.

<picture><source media="(prefers-color-scheme: dark)" srcset="screenshots/dark/screenshot_EDR_readout.png"><img alt="Controluce Screenshot - Display Headroom readout" src="screenshots/light/screenshot_EDR_readout.png"></picture>

### Comparison slider

Press the **Compare** button in the toolbar (⇧⌘C) to put two views side by side, split by a draggable
divider. Pick what each half shows from the menu at its top corner (the prefilled pairing is
*HDR Input* vs *Final Output*), then drag the divider to wipe between them — the quickest way to
confirm the final output matches your intent. The divider is constrained to the image (it never
strays into the letterbox). To leave Compare, press the button again or click a view in the toolbar; your
current zoom is kept.

Each image remembers its own preview state: revisit one and it returns to exactly how you left it
(one view or Compare, which view(s), zoom level and position), while an image you have never opened
starts fresh on the tonemapped SDR base with the clipped-pixel overlay at 80% opacity.

### Pixel-peeping zoom

In any view, click the image to zoom toward the clicked point and click again to fit; while zoomed,
drag to pan. **View ▸ Zoom In** (⌘+) and **Zoom to Fit** (⌘0) do the same from the keyboard. The zoom factor (100 % / 200 % / 400 %, where 100 % is exact 1:1 pixels) is set in
Settings.

## Exporting

The **Export** button in the toolbar (⌘E) exports the current image. The arrow next to it opens the rest:
**Export Marked Images** writes the images marked as ready for export to the folder you choose, **Export All
Images** (⇧⌘E) every image of the folder, and **Export Settings** opens the options below.

The panel where you choose the folder also has the optional **filename suffix**, added to the name of every
exported image (`photo.png` with `web` becomes `photo_web.heic`) and remembered for that folder, and shows the
format the files will have. When you export a single image, you can edit its name directly.

## Saving & Reusing Tone-Mapping Parameters

**Your work is saved automatically.** Every change to an image — its tone-mapping parameters, the
"ready for export" flag — is saved a moment later (and right away when you close
the window, quit, or open another folder). When you open the same folder again, everything comes back
as you left it. The automatic save lives inside the app's own storage; nothing is written into your
image folders. Two details:

- If an image file has **changed on disk** since its parameters were tuned (for example, you
  re-exported it from Lightroom), its old parameters are *not* re-applied — they were tuned for
  different pixels — and the app tells you which images start from the defaults.
- Parameters are remembered per folder location: if you move or rename the folder, use a saved
  profile (below) to bring them along.

To share your parameters or carry them to another machine, save them to a **tone-mapping parameters
profile**, a small human-readable JSON file, and open it again later:

- **Save Tone-Mapping Parameters** writes a profile for the currently open folder. To keep the file
  compact, only images that carry something are stored (customized parameters or the "ready for export"
  flag); for each, only the parameters you actually changed are saved (method,
  and the relevant source/target-headroom values). The profile also records the source folder and the
  app version that produced it. If you save it next to the images (or in a folder that contains them, or
  inside theirs), the folder is recorded relative to the file: move them together, even to another Mac, and
  the profile still finds them.
- **Open Tone-Mapping Parameters** lets you pick a profile, then confirm the folder it refers to (the
  file picker is pre-positioned on the saved path or, if that does not exist on this Mac, on the folder of
  the profile itself). The matching images are reloaded with their
  parameters already applied. If the profile references images that are no longer in the folder
  (e.g. renamed or removed), you are notified with the list of missing files, and the remaining
  images are still applied.

> **Note:** the tone mapping itself is done by macOS, and Apple changed it in macOS 26: the same
> parameters give a **darker** SDR image there than on macOS 15. The preview always shows what you will
> export on the Mac you are using, so this only matters for parameters chosen under the other version,
> on another Mac or before a system update. In that case, check the preview before exporting.

Both actions are available from the **File menu** (Save Tone-Mapping Parameters ⌘S / Open
Tone-Mapping Parameters) and — for opening — directly from the **start screen**, so you can reopen a folder straight from a saved profile.

## The Settings window

Open **Controluce ▸ Settings…** (⌘,). The options are in two panes, each with its own **Restore Defaults**.

**General**

<picture><source media="(prefers-color-scheme: dark)" srcset="screenshots/dark/screenshot_settings_general.png"><img alt="Controluce Screenshot - Settings, General" src="screenshots/light/screenshot_settings_general.png"></picture>

- **Auto clipping limit** — how much the **Auto** button may clip (default 1%): the largest share of pixels
  clipped in any single color channel. Lower → a more faithful but darker SDR base; higher → brighter, with
  more clipping.
- **Zoom when clicking the image** — 100%, 200% (the default) or 400%. At 100%, one image pixel takes one
  point on the screen.
- **Check for updates automatically** — when on, the app asks GitHub for a newer release when it opens (at most
  once a day) and tells you only if there is one. **Check Now** does it on demand.

**Export**

<picture><source media="(prefers-color-scheme: dark)" srcset="screenshots/dark/screenshot_settings.png"><img alt="Controluce Screenshot - Settings, Export" src="screenshots/light/screenshot_settings.png"></picture>

- **Quality** — the HEIF compression quality (default: 0.95); higher quality produces larger files with better
  fidelity.
- **Gain Map: Color** — **RGB** (the default) reconstructs each channel independently, so highlight colors stay
  truer. **Monochrome** scales all channels equally: smaller files, but the colors of bright highlights can drift.
- **Gain Map: Resolution** — **Full** (the default) keeps every detail; **Half** shrinks the file but softens
  highlight detail, where the gain map does most of its work.
- **Match iPhone HDR photo format** — off by default. When on, exported files are structured like the
  HDR photos taken by an iPhone: 8-bit SDR base, monochrome half-resolution gain map stored both as ISO
  21496-1 and in Apple's own format, a matching HDR color profile, and Apple's headroom tags. It is not
  needed for HDR to work on Apple devices, and quality is slightly lower than with the defaults. While it
  is on, the two gain map settings are locked; your own choices come back when you turn it off.

## System Requirements

- **macOS 15.0** (Sequoia) or later — app and command-line tool alike
- **Tested on**: macOS 15.x on both Intel and Apple Silicon, and macOS 26.x on Apple Silicon
  (export + gain-map validation run on all three in CI)

## Verifying Output

To verify that your exported HEIC files contain valid gain maps and render correctly in HDR:

1. **Use Adobe's Gain Map Demo App**:  
   Download from [here](https://www.adobe.com/go/gainmap_demoapp_mac) and check for your output images to be reported as an "SDR photo with a Gain Map". Pressing ⌘+I should also report "Gain Map Type: ISO 21496-1"

2. **Test in Apple Photos**:
   - Import the HEIC file into Photos.app
   - View on an HDR-capable display (MacBook Pro with XDR display, Pro Display XDR, etc.)
   - The image should render with HDR highlights when viewed in Photos

3. **Test iCloud Sync**:
   - Add to iCloud Photo Library
   - Verify the image syncs and displays correctly on iPhone 12 or later (HDR display required)

## Building from Source

Most users should just **[download the latest release](https://github.com/vastunghia/HDR2gainmapApp/releases/latest)**. Build from source only if you want to modify it.

### Opening the downloaded app

The release build is code-signed but **not notarized**, so on first launch macOS Gatekeeper
will block it with a *"cannot be opened because the developer cannot be verified"* (or
*"damaged"*) warning. To open it anyway, do **one** of the following:

- **System Settings → Privacy & Security**: double-click the app once (it gets blocked), then
  open **System Settings → Privacy & Security**, scroll to the *Security* section, and click
  **Open Anyway** next to the message about `Controluce`. Confirm and authenticate.
  *(On macOS 15 Sequoia and later this is the required route — Apple removed the old
  Control-click → Open shortcut for non-notarized apps.)*
- **Or remove the quarantine flag** from Terminal (works on every macOS version):
  ```bash
  xattr -dr com.apple.quarantine /path/to/Controluce.app
  ```

If you'd rather avoid this entirely, [build from source](#clone-and-build) and run from Xcode.

### Prerequisites

- Xcode 26 or later (the code uses Swift 6.2 concurrency features and the macOS 26 SDK; the
  resulting app still runs on macOS 15)
- The Metal toolchain, which Xcode 26 installs separately: if the build fails with *missing Metal
  Toolchain*, run `xcodebuild -downloadComponent MetalToolchain`

### Clone and Build
```bash
git clone https://github.com/vastunghia/HDR2gainmapApp.git
cd HDR2gainmapApp
open HDR2gainmapApp.xcodeproj
```

Build and run using Xcode (⌘R).

### Command-line tool

The same Xcode project also builds **`controluce`**, a command-line version that drives the same
conversion engine headlessly — useful for scripting and batch jobs. Build the `HDR2gainmapCLI` scheme
(Release), then run it with an input and output path; run it with no arguments to print the full
option list:

```bash
controluce [OPTIONS] <input.png|tif> <output.heic>
```

Options include `--auto` (auto-pick the source headroom), `--source-headroom=N` (set it yourself),
`--gainmap-subsample=N` (gain map resolution), `--rgb` (emit an RGB gain map instead of the CLI's monochrome default), `--apple-match`
(structure the file like an iPhone HDR photo), and `--verify` (validate the output after writing).

## Technical Details

### Histogram Implementation

The application uses a **split-axis histogram** approach:

<picture><source media="(prefers-color-scheme: dark)" srcset="screenshots/dark/screenshot_histograms.png"><img alt="Controluce Screenshot - Split-axis HDR/SDR histograms" src="screenshots/light/screenshot_histograms.png"></picture>

- **SDR region** (0 to reference white ≈ 203 nits): Maps luminance values using an sRGB-shaped curve
- **HDR region** (reference white to maximum headroom): Maps luminance values logarithmically in stops

This provides optimal resolution for both SDR and HDR ranges within a compact visualization.

Bin edges are computed to ensure the last SDR bin width approximately matches the first HDR bin width, creating a visually continuous transition at the reference white boundary.

The histograms use a Lightroom-style presentation: an opaque measured-color palette, a robust Y-axis scale that ignores spikes, and render-time smoothing for clean curves. Clipping statistics (the count of clipped pixels by maxRGB) are always displayed, regardless of the active preview view.

### Clipping Visualization

The overlay uses a **multi-color scheme** to identify which channels are clipped:

<picture><source media="(prefers-color-scheme: dark)" srcset="screenshots/dark/screenshot_clipping_mask.png"><img alt="Controluce Screenshot - Multi-color clipped-pixel overlay" src="screenshots/light/screenshot_clipping_mask.png"></picture>

- **Primary colors** (Red, Green, Blue): Single channel clipping
- **Secondary colors** (Yellow, Magenta, Cyan): Two-channel clipping
- **Dim variants** (50% intensity): Channel clipping with luminance also at white
- **Black**: All three channels clipped (maxRGB at the SDR white ceiling) — listed as *All (R+G+B)*
  in the legend window, whose diagram shows them as white, following the additive color model

This allows precise diagnosis of clipping issues across the color gamut. A **Clipping Overlay**
slider (below the histograms) fades the overlay from fully opaque down to hidden, so you can
inspect the underlying SDR base without losing the always-on clipping readout.

### Clipping Legend & Statistics

Below the histograms, the **ⓘ** button (⌘L) opens the always-on-top **Clipping Legend &
Statistics** window — a reference for the overlay colors paired with a precise breakdown of the
clipping in the current image.

<picture><source media="(prefers-color-scheme: dark)" srcset="screenshots/dark/screenshots_stats_panel.png"><img alt="Controluce Screenshot - Clipping Legend & Statistics window" src="screenshots/light/screenshots_stats_panel.png"></picture>

- **Legend** — a color key (an RGB diagram) showing which overlay color corresponds to which clipped
  channel(s), matching the scheme above.
- **Statistics** — per-category clipped-pixel **counts and percentages**: single-channel (R / G / B),
  two-channel (Yellow / Magenta / Cyan), and all three, each split into bright and **dim**
  (luminance also at white) variants, plus a grand total of clipped pixels.

The window stays open and updates live as you adjust the tone-mapping, so you can watch exactly how
many pixels clip — and in which channels — while you work.

### Metal Acceleration

The application leverages Metal compute shaders for performance-critical operations:

- **HDR input analysis**: a single GPU pass over the linearized HDR image — the very pixels the
  tone-mapper consumes — yields the HDR histogram, the peak luminance (measured headroom) and the
  percentile CDF together. Because it reads the decoded image rather than the file's encoded samples,
  these are correct for PQ and HLG inputs alike, and for any source primaries.
- **SDR histogram**: computed on the GPU from the tone-mapped SDR base.

Metal acceleration is automatically detected and enabled when available, with graceful CPU fallback.

### Caching Strategy

The application implements multiple cache layers for performance:

- **CIImage cache**: Loaded HDR images (linear Display P3)
- **Source decode cache**: each decoded input file plus its metadata, so the linear image can be rebuilt without re-reading the disk
- **Measurement caches**: measured headroom, percentile CDF and HDR histogram per image (the CDF is
  the lookup table behind the real-time Percentile slider)
- **Preview cache**: Separate caches for base SDR and overlay variants
- **Metadata cache**: Image headers to avoid redundant disk I/O

### Navigation & Pre-loading

Selecting an image first switches the preview, then warms its neighbours (next and previous) in the background on a low-priority, cancellable task — so moving through a folder with the thumbnail bar or the ←/→ arrow keys is near-instant. The heavy work (image loading, tone-mapping, histograms, export) runs off the main thread, keeping the interface responsive.

The ⚡️ badge on a thumbnail reflects whether that image's pixel data is currently held in the in-memory cache (decoded source file or loaded image), so you can see at a glance which images will open instantly. Because the caches are bounded, distant images are eventually evicted to free memory, and the badge disappears accordingly — a lightweight poll keeps the badges in sync in real time.

## License

MIT

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## Acknowledgments & Related Projects

- Originally inspired by the [work of **chemharuka**](https://github.com/chemharuka/toGainMapHDR)
- Built upon my experience with the development of [a similar CLI tool](https://github.com/vastunghia/HDR2gainmap)
- Most of the code was written with the assistance of AI coding tools, under my guidance

## Support

For issues, questions, or feature requests, please open an issue on GitHub.

---

**Note**: This application is an independent project and is not affiliated with, endorsed by, or supported by Apple Inc. or Adobe Inc.
