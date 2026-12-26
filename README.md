<p align="center">
  <img width="160" height="160" src="docs/icon.png" alt="Controluce icon">
</p>

<h1 align="center">Controluce</h1>

<p align="center"><b>An HDR gain mapper</b><br>Formerly <b>HDR2gainmapApp</b></p>

<p align="center">
  Turn HDR photos into HEIC files that show HDR on capable displays and an SDR version you control everywhere else.
</p>

<p align="center">
  <a href="https://github.com/vastunghia/controluce/releases/latest"><img src="https://img.shields.io/github/v/release/vastunghia/controluce?label=latest%20release&sort=semver" alt="Latest release"></a>
  <a href="https://github.com/vastunghia/controluce/releases"><img src="https://img.shields.io/github/downloads/vastunghia/controluce/total?label=downloads" alt="Downloads"></a>
  <img src="https://img.shields.io/badge/platform-macOS%2015%2B-blue" alt="Platform macOS 15+">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue" alt="License: MIT"></a>
  <a href="https://ko-fi.com/vastunghia"><img src="https://img.shields.io/badge/Ko--fi-support%20Controluce-FF5E5B?logo=kofi&logoColor=white" alt="Support Controluce on Ko-fi"></a>
</p>

<p align="center">
  <a href="https://github.com/vastunghia/controluce/releases/latest"><b>Download the latest release</b></a>
  · <a href="docs/GUIDE.md">User guide</a>
  · <a href="docs/TECHNICAL.md">Technical notes</a>
  · <a href="https://vastunghia.github.io/controluce/">Website</a>
  · <a href="https://ko-fi.com/vastunghia">Support</a>
</p>

<picture><source media="(prefers-color-scheme: dark)" srcset="screenshots/dark/screenshot.png"><img alt="Controluce comparing the HDR input with the tone-mapped SDR image, next to the clipping statistics" src="screenshots/light/screenshot.png"></picture>

## What it does

Photo editors such as Lightroom can export HDR images, but a plain HDR file leaves the SDR version to
whatever software opens it. A file with a *gain map* carries both: an SDR image, plus the data needed to
rebuild the HDR one from it. Each display gets the version it can show.

Controluce reads HDR PNG and TIFF files and writes HEIC files with an ISO 21496-1 gain map. You decide how the
HDR image is tone-mapped to SDR, and you see the result before exporting. The files keep their gain map when
synced through iCloud Photos.

A typical workflow: shoot RAW, edit in HDR, export an HDR PNG or TIFF, convert it with Controluce, and add
the HEIC to your photo library.

## Features

- **Control over the SDR image**: three ways to set how much of the highlights to keep, and an Auto button
  that finds the brightest result within a clipping limit you choose.
- **Five views**: HDR input, SDR, gain map, final output, and a map of the reconstruction error. Compare
  any two of them with a sliding divider.
- **HDR preview** on HDR displays, with a readout of the headroom the display is giving.
- **Clipping tools**: HDR and SDR histograms, an overlay that shows which channels clip, and pixel counts.
- **RGB or monochrome gain maps**, at full or half resolution.
- **Batch export** of a whole folder or of the images you marked.
- **Automatic saving** of the parameters of each folder, which you can also save to a file and share.
- **Command-line tool** that uses the same conversion engine.

## Install

You need macOS 15 (Sequoia) or later, on Apple Silicon or Intel.

1. Download the zip from the [latest release](https://github.com/vastunghia/controluce/releases/latest),
   open it, and move **Controluce** to your **Applications** folder.
2. Open Controluce. macOS says *"Controluce" Not Opened*: click **Done**, not **Move to Trash**.
3. Open **System Settings > Privacy & Security** and scroll down to *Security*. Next to *"Controluce" was
   blocked to protect your Mac*, click **Open Anyway**.
4. In the window that appears, click **Open Anyway** again, not **Move to Trash**, and confirm with an
   administrator's password or Touch ID.

You do this once for each version you download. If **Open Anyway** is not there, try to open the app again:
the button goes away about an hour after the last attempt.

**If you have HDR2gainmapApp**, Controluce is its new version. Your settings and saved parameters carry over,
but the old app stays in Applications under its own name: delete it yourself.

**Why macOS blocks it.** Controluce is signed, but not notarized: Apple has not scanned it for malware, because
that takes a paid developer membership. macOS therefore asks you whether you trust it. All the code is in this
repository, and if you would rather not trust a downloaded app you can
[build it yourself](docs/TECHNICAL.md#building-from-source).

If you are at home in Terminal, this command replaces steps 2 to 4:

```bash
xattr -dr com.apple.quarantine /Applications/Controluce.app
```

## Quick start

1. Export your photos as 16-bit HDR PNG or TIFF. In Lightroom Classic, choose PNG, turn on **HDR Output**,
   and set the color space to **HDR P3**.
2. In Controluce, click **Open Folder…** or drop the folder on the window.
3. Select an image and click **Auto**, or move the **Tonemap Ratio** slider: left for a brighter SDR image,
   right to keep more of the highlights.
4. Click **Compare** in the toolbar to check the SDR image or the final output against the HDR input.
5. Click **Export** and choose where to save the HEIC.

The [user guide](docs/GUIDE.md) explains every control. It is also in the app, under
**Help > Controluce Help**.

## Where the files work

- **Photos, Preview and Quick Look on macOS, Photos and Files on iOS and iPadOS**: HDR on HDR displays,
  SDR on the others.
- **iCloud Photos**: the gain map survives the sync.
- **Safari**: opens HEIC files. HDR images on web pages need Safari 26 on macOS 26, iOS 26 or later.
- **Chrome and Firefox**: do not open HEIC files. For the web, convert to JPEG or AVIF, and check the result:
  Chrome does not read the gain map of the JPEGs that macOS itself writes.
- **Other software**: HDR needs support for both HEIC and ISO 21496-1 gain maps, as in Adobe's
  [Gain Map Demo App](https://www.adobe.com/go/gainmap_demoapp_mac).

To check an exported file yourself, see *Checking an exported file* in the
[user guide](docs/GUIDE.md#checking-an-exported-file).

## Contributing

Report problems and suggest features in the
[issues](https://github.com/vastunghia/controluce/issues). Pull requests are welcome;
[docs/TECHNICAL.md](docs/TECHNICAL.md) describes how the code works and how to build it.

## Supporting Controluce

If you like Controluce, please give it a star on GitHub: it helps other people find it. And if you'd like to
chip in a few dollars on [Ko-fi](https://ko-fi.com/vastunghia), they will go towards the Apple Developer
Program (€99 a year), so that future releases can be notarized and open without the **Open Anyway** step.

## Acknowledgments

- Inspired by [toGainMapHDR](https://github.com/chemharuka/toGainMapHDR) by chemharuka.
- Built on my experience with [HDR2gainmap](https://github.com/vastunghia/HDR2gainmap), a similar
  command-line tool.
- Most of the code was written with AI coding tools, under my guidance.

## License

[MIT](LICENSE). Controluce is an independent project, not affiliated with, endorsed by, or supported by
Apple Inc. or Adobe Inc.
