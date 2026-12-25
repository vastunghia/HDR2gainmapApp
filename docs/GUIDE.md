# Controluce user guide

Controluce turns HDR photos into HEIC files with a gain map. Each file holds an SDR image and the data to
rebuild the HDR version from it, so every display shows the version it can handle.

## Preparing your files

<!-- help: Which files Controluce opens, and how to export them from Lightroom. -->

Controluce opens HDR PNG and TIFF files (`.png`, `.tif`, `.tiff`) with these characteristics:

- **Transfer function**: PQ or HLG. The app reads it from the embedded color profile, whatever the
  profile is called.
- **Color space**: a wide one such as Display P3 or BT.2020. Others are converted.
- **Bit depth**: 16 bits per channel. 8-bit files open too, but they show banding.
- **Transparency**: not kept. Transparent areas become black, and the app warns you when an image has any.
  Lightroom can leave some along the edges after a rotation or a lens correction, so crop them out first.

In Lightroom Classic, export as PNG with **HDR Output** turned on and **HDR P3** as the color space.

To check the profile of a file, run this in Terminal and look for `PQ`, `HLG` or `ST 2084`:

```bash
sips -g all your_image.png | grep -E "space|profile"
```

Some editors write HDR files with a generic profile name such as `Display P3`. Controluce opens those too.

## Opening a folder

<!-- help: Open your images, move between them, and mark the ones that are ready. -->

Controluce works on one folder at a time. Choose **File > Open Folder…** (⌘O), pick one of the last ten
from **Open Recent**, or drop a folder on the window.

The images appear in the bar at the bottom. Click one to select it, or use the ← and → keys. If a slider has
the keyboard focus, the arrow keys move the slider.

Two symbols can appear on a thumbnail:

- **Circle**: click it, or press M, to mark the image as ready for export.
- **Sliders**: the tone-mapping parameters of the image differ from the defaults.

Control-click a thumbnail to mark, reset or export that image, run Auto on it, or show it in the Finder
while you keep working on another one.

## Adjusting the SDR image

<!-- help: Source Headroom, its three methods, the Auto button and Target Headroom. -->

The panel on the right controls how the HDR image becomes SDR. The main control is **Source Headroom**, the
brightness level that becomes white in the SDR image. Anything brighter clips.

- **Lower values** give a brighter SDR image, but more pixels clip and the highlights lose detail.
- **Higher values** keep the highlights, but the SDR image gets darker.

With a full-resolution gain map, which is the default, clipping costs detail only in the SDR image: the HDR
version stays equally close to the original. With a half-resolution gain map, heavy clipping also makes the
highlights of the HDR version less accurate.

You can set Source Headroom with three methods. They only differ in how you reach the value: the same Source
Headroom always gives the same image. In all three, moving the slider left makes the image brighter and
moving it right keeps more highlights. You can also type a value in the field above the slider.

### Peak Max

<picture><source media="(prefers-color-scheme: dark)" srcset="../screenshots/dark/screenshot_slider_peakmax.png"><img alt="The Peak Max slider" src="../screenshots/light/screenshot_slider_peakmax.png"></picture>

This is the default method and the easiest one to start with. **Tonemap Ratio** goes from 0, where everything
brighter than SDR white clips, to 1, where the whole range of the image is squeezed into SDR. The default
is 0.80.

### Percentile

<picture><source media="(prefers-color-scheme: dark)" srcset="../screenshots/dark/screenshot_slider_percentile.png"><img alt="The Percentile slider" src="../screenshots/light/screenshot_slider_percentile.png"></picture>

You choose how many of the brightest pixels may go above white. At 99.9%, the default, the brightest 0.1% of the
pixels by luminance lie above the Source Headroom. The slider goes from 95% to 99.999%. A few very bright
pixels, such as reflections, have little effect on the result.

The share of clipped pixels is usually higher than the percentile suggests, because a pixel counts as clipped as
soon as one of its color channels reaches white. On one test image, 99.9% left about 0.75% of the pixels
clipped. The figure above the SDR histogram is the one to trust.

### Direct

<picture><source media="(prefers-color-scheme: dark)" srcset="../screenshots/dark/screenshot_slider_direct.png"><img alt="The Direct slider" src="../screenshots/light/screenshot_slider_direct.png"></picture>

You set the Source Headroom value itself, for example to repeat a value you used elsewhere. It starts from the
peak brightness measured in the image.

### Auto

<picture><source media="(prefers-color-scheme: dark)" srcset="../screenshots/dark/screenshot_auto_mode.png"><img alt="The Auto button and its menu" src="../screenshots/light/screenshot_auto_mode.png"></picture>

**Auto** (⌘U) finds the lowest Source Headroom, and so the brightest SDR image, that keeps clipping within the
*Auto clipping limit* chosen in [Settings](#settings) (1% by default). The limit applies to each color channel separately,
because a single clipped channel can tint the highlights.

The result goes into the method you are using, so you can adjust it from there. To run Auto on the whole
folder, open the menu next to the button and choose **Auto for All Images**.

### Target Headroom

<picture><source media="(prefers-color-scheme: dark)" srcset="../screenshots/dark/screenshot_slider_target.png"><img alt="The Target Headroom slider" src="../screenshots/light/screenshot_slider_target.png"></picture>

Leave this at 1.0, the value for a normal SDR image. Other values are for deliberately extreme looks, which is
why the section starts closed.

### Starting over

**Reset to Defaults** (⇧⌘R) returns the image to Peak Max at 0.80 and Target Headroom to 1.0.

> Apple changed its tone mapping in macOS 26: the same parameters give a darker SDR image there than on
> macOS 15. The preview always matches what you export on the Mac you are using. If you chose the parameters
> on another Mac or before a system update, check the preview before exporting.

## Checking the result

<!-- help: The five views, HDR on your display, comparing, zooming, histograms and clipping. -->

### The five views

<picture><source media="(prefers-color-scheme: dark)" srcset="../screenshots/dark/screenshot_preview_modes.png"><img alt="The toolbar with the five views, Compare and Export" src="../screenshots/light/screenshot_preview_modes.png"></picture>

Switch between them in the toolbar or with ⌘1 to ⌘5. They follow the sliders as you move them.

- **HDR Input**: the original image.
- **SDR**: the tone-mapped SDR image, with the clipped pixels highlighted.
- **Gain Map**: the gain map alone, which shows where the HDR version is brighter than the SDR one.
- **Final Output**: the HDR version rebuilt from the SDR image and the gain map, as an HDR display will show
  it. The preview uses the highest quality, so it does not show the effect of a lower Quality setting.
- **Error**: the difference between HDR Input and Final Output.

Final Output and Error encode the whole file in memory, so they can take a few seconds on large images.

### Reading the Error view

The error is drawn in color over a dimmed grayscale image, and reaches full color at half a stop. Choose what
to measure in the row under the image:

- **Worst Channel**: the largest error among red, green and blue, from yellow to red. It shows color shifts
  as well as brightness errors.
- **Luminance**: the brightness error alone. Blue areas are darker than the original, red ones are brighter.

The same row gives the average error and the share of pixels that are off by more than a quarter of a stop.
Errors come mostly from a half-resolution gain map, a monochrome gain map on saturated colors, and fine color
texture.

### HDR on your display

<picture><source media="(prefers-color-scheme: dark)" srcset="../screenshots/dark/screenshot_EDR_readout.png"><img alt="The Display Headroom readout" src="../screenshots/light/screenshot_EDR_readout.png"></picture>

On an HDR display, HDR Input and Final Output appear in HDR. **Display Headroom**, at the end of the row under
the image, tells how much brighter than SDR white the display can go at the moment. A warning symbol
means that it is not giving any HDR range. Hold the pointer on the readout to see the display's maximum.

### Comparing two views

Click **Compare** in the toolbar (⇧⌘C) to see two views at once, then drag the divider. The menus in the top
corners choose the views; the app starts with HDR Input and Final Output. Click Compare again, or one of the
views, to go back to a single view.

### Zooming

Click the image to zoom in on that point and click again to fit it in the window. Drag to move around. From the
keyboard, use **Zoom In** (⌘+) and **Zoom to Fit** (⌘0). You choose the zoom level in [Settings](#settings).

The app remembers the view, zoom and position of each image until you quit or open another folder.

### Histograms and clipping

<picture><source media="(prefers-color-scheme: dark)" srcset="../screenshots/dark/screenshot_histograms.png"><img alt="The HDR and SDR histograms" src="../screenshots/light/screenshot_histograms.png"></picture>

The two histograms show the HDR input and the SDR image. The line in the middle is SDR white; to its right,
each dashed line is one stop brighter. Above them you find the peak of the HDR input, in stops, and the share of
clipped pixels in the SDR image.

<picture><source media="(prefers-color-scheme: dark)" srcset="../screenshots/dark/screenshot_clipping_mask.png"><img alt="The clipping overlay on an image" src="../screenshots/light/screenshot_clipping_mask.png"></picture>

In the SDR view, the overlay colors show which channels clip:

- **Red, green or blue**: that channel alone.
- **Yellow, magenta or cyan**: the two channels that make up that color.
- **Darker shades of these colors**: the luminance has reached white too.
- **Black**: all three channels.

The **Clipping Overlay** slider fades the overlay, down to hidden. The ⓘ button next to it (⌘L) opens the
**Clipping Legend & Statistics** window, with the number and share of clipped pixels for each color. **Color
only** counts the pixels whose luminance is still below white, **Luminance too** those where it is not. The window
stays open and follows your changes.

<picture><source media="(prefers-color-scheme: dark)" srcset="../screenshots/dark/screenshots_stats_panel.png"><img alt="The Clipping Legend and Statistics window" src="../screenshots/light/screenshots_stats_panel.png"></picture>

## Exporting

<!-- help: One image, the marked ones or the whole folder. -->

**Export** in the toolbar (⌘E) exports the current image. The arrow next to it opens a menu with the other
choices:

- **Export Marked Images** exports the images you marked as ready.
- **Export All Images** (⇧⌘E) exports the whole folder.
- **Export Settings** opens the options described in [Settings](#settings).

When you export several images, you choose a folder and, if you like, a suffix for the file names: with `web`,
`photo.png` becomes `photo_web.heic`. For a single image you can edit the name directly. The app remembers the suffix for that folder. If two images would get the same
name, such as `photo.png` and `photo.tif`, their original format is added: `photo-png.heic` and
`photo-tif.heic`.

You can stop an export at any time; the image being processed is then not written. An existing file is replaced only once the new
one has been fully encoded. At the end, a summary lists the images that need attention and takes you to the
files in the Finder.

The date, camera, lens and location data of the original (Exif, TIFF and GPS) are copied to the HEIC.

## Saving your parameters

<!-- help: What the app saves by itself, and how to take your work to another Mac. -->

The app saves every change by itself: the parameters, the marks and the export suffix. When you open the same
folder again, you find everything as you left it. The data stays in the app's own storage, not in your image
folders. Two cases to know about:

- If an image file has changed since you adjusted it, for example because you exported it again from Lightroom,
  it starts from the defaults and the app tells you.
- If you move or rename the folder, the app no longer recognizes it. Save the parameters to a file first.

**File > Save Tone-Mapping Parameters…** (⌘S) writes that file, a small JSON with the images you changed or
marked. Use it to move your work to another Mac or to share it. If you save it in the image folder, in a folder
that contains it, or in one inside it, you can move everything together and the file will still find the images.

**File > Open Tone-Mapping Parameters…**, also on the start screen, opens the file, asks you to confirm the image
folder, and applies the parameters. If some images are missing, the app lists them and applies the rest.

## Settings

<!-- help: What each option in the Settings window does. -->

Open **Controluce > Settings…** (⌘,). Each pane has its own **Restore Defaults** button.

### General

<picture><source media="(prefers-color-scheme: dark)" srcset="../screenshots/dark/screenshot_settings_general.png"><img alt="Settings, General pane" src="../screenshots/light/screenshot_settings_general.png"></picture>

- **Auto clipping limit**: the largest share of pixels that Auto may clip in any color channel. The default is
  1%. Higher limits give brighter SDR images.
- **Zoom when clicking the image**: 100%, 200% (the default) or 400%. At 100%, one image pixel takes one point
  on the screen, which is 2 × 2 display pixels on a Retina display.
- **Check for updates automatically**: asks GitHub for a newer release when the app opens, at most once a day.
  **Check Now** does it right away.

### Export

<picture><source media="(prefers-color-scheme: dark)" srcset="../screenshots/dark/screenshot_settings.png"><img alt="Settings, Export pane" src="../screenshots/light/screenshot_settings.png"></picture>

- **Quality**: the HEIC compression quality, 0.95 by default. Higher values give larger files.
- **Color**: an **RGB** gain map, the default, keeps the colors of the highlights accurate. A **Monochrome** one
  makes smaller files, but bright colors can drift.
- **Resolution**: a **Full** gain map, the default, keeps fine detail in the highlights. **Half** makes smaller
  files with softer highlights.
- **Match iPhone HDR photo format**: gives the file the same structure as an iPhone photo, with an 8-bit SDR
  image and a monochrome gain map at half resolution. Quality is slightly lower, and you do not need it to see HDR on
  Apple devices. While it is on, it replaces your choices for Color and Resolution.

## Checking an exported file

<!-- help: See whether the HDR version is there, on your devices and in Adobe's demo app. -->

- **In Photos**: import the file on a Mac with an HDR display, such as a MacBook Pro with an XDR display. The
  highlights should look brighter than the white of the window.
- **On an iPhone or iPad**: add the file to iCloud Photos and open it there once it has synced.
- **In Adobe's [Gain Map Demo App](https://www.adobe.com/go/gainmap_demoapp_mac)**: the file should be reported
  as an "SDR photo with a Gain Map". Press ⌘I to see "Gain Map Type: ISO 21496-1".

## More information

<!-- help: index -->

The [technical notes](https://github.com/vastunghia/HDR2gainmapApp/blob/main/docs/TECHNICAL.md) describe the
conversion, the output format and the command-line tool. To report a problem or ask a question, open an
[issue on GitHub](https://github.com/vastunghia/HDR2gainmapApp/issues).
