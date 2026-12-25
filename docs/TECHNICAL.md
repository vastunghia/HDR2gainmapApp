# Technical notes

How Controluce converts an image, what it writes, and how to build and script it. For the app itself, see the
[user guide](GUIDE.md).

## Conversion

### 1. Reading and measuring

The input must have an ITU-R BT.2100 transfer function (PQ or HLG). The app checks the transfer function of the
embedded color space, not the profile name, and accepts any primaries. The image is decoded to linear Display P3.
Pixels with transparency are blended with black in linear light.

One GPU pass over the decoded image gives three measurements: the HDR histogram, the peak luminance (the
*measured headroom*, where 1.0 is reference white at 203 nits) and the cumulative distribution of the luminance used
by the Percentile method. The pass reads the same pixels that the tone mapper uses, so PQ, HLG and any
primaries are measured correctly.

### 2. Tone mapping to SDR

The SDR image comes from Apple's Core Image filter `CIToneMapHeadroom`, which takes two parameters:

- **Source headroom**: the headroom of the input, relative to reference white.
- **Target headroom**: the headroom of the output, 1.0 for standard SDR.

The three methods in the app all compute the source headroom:

| Method | Source headroom |
|---|---|
| Peak Max | `1 + H − H^(1 − r)`, where `H` is the measured headroom and `r` the slider value (0 gives 1, 1 gives `H`) |
| Percentile | Luminance at the chosen percentile of the distribution (95% to 99.999%, on a non-linear slider) |
| Direct | The value itself, `H` by default |

`CIToneMapHeadroom` renders the same parameters darker on macOS 26 and later than on macOS 15.

**Auto** is a binary search for the lowest source headroom that keeps clipping within a tolerance. It measures the
share of clipped pixels in each of the R, G and B channels and uses the worst one, so that one clipped channel
cannot hide behind the others. On a whole folder, several images are searched in parallel, depending on the CPU cores
and the memory of the Mac.

### 3. Gain map

For each pixel, the app takes the ratio between the HDR and SDR values in linear Display P3, stores it as a
logarithm, and normalizes it to the peak of the image. The maximum is 3 stops (8 times SDR white): Apple's
decoder limits the headroom to that value, and files that declared more came out darker than intended.

An RGB gain map does this for each channel. A monochrome one uses the luminance and scales the three channels
equally. The app computes both kinds itself, because Core Image on macOS 15 can only write a luminance gain map.

Clipping in the SDR image has little effect on the rebuilt HDR image when the gain map has full resolution. We
measured it on four photos with an RGB gain map, on macOS 15, as the mean error of the worst channel over the
pixels between 1 and 8 times SDR white:

| Gain map resolution | Heaviest clipping (source headroom 1) | Almost no clipping |
|---|---|---|
| Full | 0.020 to 0.029 stops | 0.021 to 0.030 stops |
| Half | 0.041 to 0.129 stops | 0.034 to 0.086 stops |

### 4. HEIC file

ImageIO encodes the SDR image, the gain map and the metadata, and the app writes the result to disk once.

| Part | Default | With *Match iPhone HDR photo format* |
|---|---|---|
| SDR image | 10-bit | 8-bit |
| Gain map | RGB, full resolution | Monochrome, half resolution |
| Gain map format | ISO 21496-1 | ISO 21496-1 and Apple's `HDRGainMap` |
| Apple MakerNote headroom tags (33 and 48) | Removed | Written |
| Color profile | Standard | Profile with an HDR tone curve, when it renders like the SDR image |
| Thumbnail | Up to 416 px, about 35 KB | Same |

Exif, TIFF and GPS metadata are copied from the source, and the app adds its name and version to the `Software`
tag.

## Reconstruction error

The Error view decodes the exported data and compares it with the input, pixel by pixel, in stops. Values below
about 2 nits are ignored. *Worst Channel* is the largest absolute error among R, G and B; *Luminance* is the signed
error of the luminance.

## Histograms and clipping

The horizontal axis has two parts. Up to reference white it follows an sRGB curve; above it, it is logarithmic, in
stops. The bins next to the boundary have about the same width on both sides, so the curve has no visible step there. The
vertical scale ignores isolated spikes, and the curves are smoothed only when drawn.

A channel counts as clipped when it reaches the SDR ceiling (0.9999 or more), because the tone mapper does not
output values above 1.

## Performance

- Histograms and measurements run in Metal compute shaders, with a CPU fallback.
- Decoded files, linear images, previews and measurements are kept in memory caches. Their size depends on the memory
  of the Mac, and the system can empty them.
- When you select an image, the next and previous ones are loaded in the background at low priority.
- Loading, tone mapping, measuring and encoding run off the main thread.

## Command-line tool

`controluce` runs the same conversion without the app. Build the `HDR2gainmapCLI` scheme in Release, and keep the
`default.metallib` file next to the executable: without it, the tool falls back to the CPU.

```bash
controluce [OPTIONS] <input.png|tif> <output.heic>
```

| Option | Effect |
|---|---|
| `--auto` | Find the source headroom automatically |
| `--auto-tolerance=PCT` | Clipping limit for `--auto`, in percent of the pixels (default 1.0) |
| `--source-headroom=N` | Use this source headroom (1 or more); not with `--auto` |
| `--rgb` | Write an RGB gain map; the default here is monochrome, unlike in the app |
| `--gainmap-subsample=N` | Gain map resolution: 1 is full (default), 2 is half |
| `--apple-match` | Use the structure of an iPhone HDR photo; not with `--rgb` |
| `--verify` | Check the file after writing it |
| `-v`, `--verbose` | Print details |

Without `--auto` or `--source-headroom`, the tool uses Peak Max at its default. Run it with no arguments to see the
full list.

## Building from source

You need:

- Xcode 26 or later. The code uses Swift 6.2 features and the macOS 26 SDK; the app still runs on macOS 15.
- The Metal toolchain, which Xcode 26 installs separately. If the build stops with *missing Metal Toolchain*, run
  `xcodebuild -downloadComponent MetalToolchain`.

```bash
git clone https://github.com/vastunghia/HDR2gainmapApp.git
cd HDR2gainmapApp
open HDR2gainmapApp.xcodeproj
```

Then build and run with ⌘R. The build also turns the [user guide](GUIDE.md) into the app's Help, with
`Scripts/build_help_book.py`. The project, targets and folders keep the app's old name, HDR2gainmapApp.

A manual GitHub Actions workflow builds the command-line tool, exports test images and validates their gain maps on
macOS 15 (Apple Silicon and Intel), macOS 26 and macOS 27.
