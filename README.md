# Logomaker for Cadence Allegro

Logomaker turns an image (PNG, JPG, GIF, BMP or TIF) into filled shapes on any Allegro layer. For example, it can put a company logo on the silkscreen. It is a SKILL program by Dave Elder (v4.0, 2017), updated here as v4.1 so it is easier to install and share.

It uses two free tools:
- [potrace](https://potrace.sourceforge.net) 1.16 for Windows x64. It is included in [`potrace/`](potrace) under the GPL; see `potrace/COPYING`.
- [ImageMagick](https://imagemagick.org). It is not included. The installer opens the download page if ImageMagick is missing.

Earlier versions were used with Allegro / OrCAD PCB Editor 17.2 and 17.4. Version 4.1 is verified to load in Allegro X 25.1 on Windows 11, with ImageMagick 6.8 and potrace 1.11.

## Install (Windows)

1. Download the latest zip from [Releases](../../releases) and unzip it anywhere.
2. Close Allegro and double-click **`Install-Logomaker.bat`**.
3. Press Enter to accept the suggested `pcbenv` folder (usually `C:\SPB_Data\pcbenv`).
4. If ImageMagick is missing, the installer opens its download page. Install the Windows x64 "dll" version with the default options.
5. Start Allegro. Choose **Tools > Logo Maker...**, or type `logomaker` in the command window.

The installer:
- copies `logoMaker_public.il` into your `pcbenv` folder
- copies potrace and mkbitmap into `pcbenv\potrace`
- adds a `load("<pcbenv>/logoMaker_public.il")` line (full path) to `allegro.ilinit`, unless it already loads it or loads every `.il` file in the folder. It keeps anything already in that file and saves a backup as `allegro.ilinit.bak`.
- checks for ImageMagick
- optionally installs AI line art. Release zips include `tools/lineart.exe` (built automatically by GitHub Actions), so no Python is needed. Without it, the installer falls back to 64-bit Python 3.8+: copies `tools/lineart.py` to `pcbenv\logomaker-tools`, installs `onnxruntime pillow numpy` with pip, and downloads the 17 MB [Informative Drawings](https://github.com/carolineec/informative-drawings) model (MIT licence)

You don't need to set any environment variables. If `POTRACE_PATH` and `MAGICK_HOME` are already set, Logomaker still uses them.

To install for your whole company, put the ImageMagick installer (`ImageMagick-*.exe`) in the same folder as the `.bat`. The installer will then run it instead of opening the web page.

## Manual install (or Linux)

1. Put `logoMaker_public.il` in your `pcbenv` folder.
2. Add `load("logoMaker_public.il")` to `pcbenv/allegro.ilinit`. Create the file if it doesn't exist, but don't overwrite an existing one.
3. Put `potrace` and `mkbitmap` in `<pcbenv>/potrace`, in `C:\utils\potrace`, or in any folder on `PATH`.
4. Install ImageMagick. Logomaker looks for it in `MAGICK_HOME`, `C:\Program Files\ImageMagick-*` and on `PATH`.

On Linux, install the `potrace` and `imagemagick` packages and do steps 1 and 2.

## Using it

1. Open a board, or a symbol in the symbol editor, and run **Tools > Logo Maker...**.
2. Pick an image. You can use any common format: PNG, JPG, GIF, BMP, TIF, WEBP, SVG, HEIC, PSD and more. PDF, EPS and AI files also need Ghostscript.
3. Choose the **Image type**:

| Image type | Use it for | What you get |
|---|---|---|
| Logo or text | Solid logos, lettering | Clean filled shapes. A light logo on a dark background is inverted automatically. |
| Drawing or scan | Line art, sketches, scanned paper | Lines kept, uneven paper shading removed |
| Photo - outline | Faces, objects, scenes | A black-and-white stencil, like a rubber stamp |
| Photo - AI line art | People, pets, objects | Clean line drawing like a colouring book, made by a small free AI model on your PC (optional install, needs Python; nothing is uploaded) |
| Photo - halftone dots | Photos where soft shading matters | A grid of round dots sized by darkness, like a newspaper photo |

4. The preview shows the exact outline that will be placed, and it updates as you change settings.
5. Set the width and height, and the class and subclass. The default is PACKAGE GEOMETRY / SILKSCREEN_TOP.
6. Press **Place Logo** and click where the logo should go. Right-click for Rotate, Mirror and Done. The command window reports how many shapes were made.

Press **Tips** in the form for advice on getting good results. In short:
- Start from the largest, cleanest image you have.
- Silkscreen can't print details much finer than 0.15 mm (6 mil), so make the logo bigger or raise **Speckle Size** to drop specks.
- In **Photo - outline**, keep the threshold between 0.40 and 0.49. At 0.50 and above, plain backgrounds flood solid black.
- Cartoons and clip art with black outlines usually look best as **Logo or text**.
- For halftone dots, keep **Smallest dot** at or above your board house's minimum silkscreen line width.

## Troubleshooting

| Symptom | Fix |
|---|---|
| "Missing plugins: ..." | Re-run `Install-Logomaker.bat`, or follow the manual install steps. |
| No menu entry | Type `logomaker`. The menu entry only appears when `allegro.ilinit` loads the file at startup. |
| "File name contains invalid characters" | Rename the image so it uses only letters, digits, spaces, `-` and `_`. |

## What changed in 4.1

**Results**
- Adds image type presets, including two photo modes: a stencil outline and halftone dots. The old default high-pass filter turned solid logos and photos into faint hollow outlines.
- The preview shows the real traced result, centred at the correct aspect ratio. It never shows a stale picture, and it updates live.
- Curves are split into straight pieces to a set **Curve Accuracy** rather than a fixed 9 pieces per curve. Curves come out smoother, with about 6x fewer points on photos and logos, so Allegro stays fast.
- The first point of every curve is no longer dropped, and near-duplicate points are merged.
- Outlines that Allegro rejects no longer break the next outline. They are counted and reported.
- Transparent PNGs used to trace as blank. They are now placed on white first.
- A light logo on a dark background is detected and inverted automatically.
- The point that closes each outline no longer ignores the placement location.

**Input**
- Reads any format ImageMagick reads, and accepts any file name, including dots and brackets.
- Uses the first frame of an animated GIF.
- No longer overwrites and then deletes a user's own `<name>.bmp` sitting next to the image.

**Install**
- Finds potrace and ImageMagick on its own, so environment variables are optional.
- Adds **Logo Maker...** to the Tools menu.
- Adds a one-click Windows installer that leaves your existing `allegro.ilinit` intact.
- Quotes program paths that contain spaces, such as `C:\Program Files\...`.
- Makes the SVG reader handle Windows (CRLF) line endings.

## Credits

The original Logomaker was written by Dave Elder (2008 to 2017), with thanks to Matt Garnett, Charlie Davies, Evan Shultz and Craig Lewis. Its terms allow free redistribution and modification. potrace is © Peter Selinger and licensed under the GPL.
