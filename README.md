# Logomaker for Cadence Allegro

Logomaker turns an image (PNG, JPG, GIF, BMP or TIF) into filled shapes on any Allegro layer. For example, it can put a company logo on the silkscreen. It is a SKILL program by Dave Elder (v4.0, 2017), updated here as v4.1 so it is easier to install and share.

It uses two free tools:
- [potrace](https://potrace.sourceforge.net) 1.16 for Windows x64. It is included in [`potrace/`](potrace) under the GPL; see `potrace/COPYING`.
- [ImageMagick](https://imagemagick.org). It is not included. The installer opens the download page if ImageMagick is missing.

It has been tested with Allegro / OrCAD PCB Editor 17.2 and 17.4 on Windows 10.

## Install (Windows)

1. Download the latest zip from [Releases](../../releases) and unzip it anywhere.
2. Close Allegro and double-click **`Install-Logomaker.bat`**.
3. Press Enter to accept the suggested `pcbenv` folder (usually `C:\SPB_Data\pcbenv`).
4. If ImageMagick is missing, the installer opens its download page. Install the Windows x64 "dll" version with the default options.
5. Start Allegro. Choose **Tools > Logo Maker...**, or type `logomaker` in the command window.

The installer:
- copies `logoMaker_public.il` into your `pcbenv` folder
- copies potrace and mkbitmap into `pcbenv\potrace`
- adds `load("logoMaker_public.il")` to `allegro.ilinit`. It keeps anything already in that file and saves a backup as `allegro.ilinit.bak`.
- checks for ImageMagick

You don't need to set any environment variables. If `POTRACE_PATH` and `MAGICK_HOME` are already set, Logomaker still uses them.

To install for your whole company, put the ImageMagick installer (`ImageMagick-*.exe`) in the same folder as the `.bat`. The installer will then run it instead of opening the web page.

## Manual install (or Linux)

1. Put `logoMaker_public.il` in your `pcbenv` folder.
2. Add `load("logoMaker_public.il")` to `pcbenv/allegro.ilinit`. Create the file if it doesn't exist, but don't overwrite an existing one.
3. Put `potrace` and `mkbitmap` in `<pcbenv>/potrace`, in `C:\utils\potrace`, or in any folder on `PATH`.
4. Install ImageMagick. Logomaker looks for it in `MAGICK_HOME`, `C:\Program Files\ImageMagick-*` and on `PATH`.

On Linux, install the `potrace` and `imagemagick` packages and do steps 1 and 2.

## Using it

- Open a board, or a symbol in the symbol editor. Then run Logo Maker and pick an image.
- Set the width and height, and the class and subclass. The default is PACKAGE GEOMETRY / SILKSCREEN_TOP.
- Press **Place Logo** and click where the logo should go. Right-click for Rotate, Mirror and Done.
- Solid logos trace best with **Pre-process** on and the high-pass filter off, which is the default. Turn the high-pass filter on for scanned line drawings.
- If an image has a transparent background, Logomaker puts it on white first.

## Troubleshooting

| Symptom | Fix |
|---|---|
| "Missing plugins: ..." | Re-run `Install-Logomaker.bat`, or follow the manual install steps. |
| No menu entry | Type `logomaker`. The menu entry only appears when `allegro.ilinit` loads the file at startup. |
| "File name contains invalid characters" | Rename the image so it uses only letters, digits, spaces, `-` and `_`. |

## What changed in 4.1

- Finds potrace and ImageMagick on its own, so environment variables are optional.
- Adds **Logo Maker...** to the Tools menu.
- Adds a one-click Windows installer that leaves your existing `allegro.ilinit` intact.
- Quotes program paths that contain spaces, such as `C:\Program Files\...`.
- Fixes transparent PNGs, which used to trace as blank. They are now placed on white first.
- No longer overwrites and then deletes a user's own `<name>.bmp` sitting next to the image.
- Fixes the point that closes each outline, which ignored the placement location.
- Accepts PNG and TIF images, and uses the first frame of an animated GIF.
- Turns the high-pass filter off by default, because it hollowed out solid logos.
- Makes the SVG reader handle Windows (CRLF) line endings.

## Credits

The original Logomaker was written by Dave Elder (2008 to 2017), with thanks to Matt Garnett, Charlie Davies, Evan Shultz and Craig Lewis. Its terms allow free redistribution and modification. potrace is © Peter Selinger and licensed under the GPL.
