#!/usr/bin/env python3
"""
Optional helper for Logomaker: turn a photo into clean AI line art before importing it.

Uses the free "Informative Drawings" line-art model (MIT licence,
https://github.com/carolineec/informative-drawings), in the ONNX form published for
https://github.com/josephrocca/image-to-line-art-js. Everything runs on this computer;
pictures are not uploaded anywhere. The model (about 17 MB) is downloaded once and cached.

Usage:
    python lineart.py photo.jpg                  -> writes photo_lineart.png next to it
    python lineart.py photo.jpg -o out.png --size 1024 --strength 1.0

Then open the PNG in Logo Maker with Image type "Logo or text".

Needs: Python 3.8+, and  pip install onnxruntime pillow numpy
"""
import argparse
import os
import sys
import urllib.request

MODEL_URL = "https://huggingface.co/rocca/informative-drawings-line-art-onnx/resolve/main/model.onnx"


def model_path():
    base = os.environ.get("LOCALAPPDATA") or os.path.join(os.path.expanduser("~"), ".cache")
    d = os.path.join(base, "logomaker")
    os.makedirs(d, exist_ok=True)
    return os.path.join(d, "informative-drawings-line-art.onnx")


def get_model():
    path = model_path()
    if not os.path.isfile(path) or os.path.getsize(path) < 1_000_000:
        print("Downloading line-art model (about 17 MB, one time only)...")
        tmp = path + ".part"
        urllib.request.urlretrieve(MODEL_URL, tmp)
        os.replace(tmp, path)
    return path


def main():
    ap = argparse.ArgumentParser(description="Photo to line art for Logomaker")
    ap.add_argument("image", nargs="?")
    ap.add_argument("--download-only", action="store_true", help="just fetch the model (used by the installer)")
    ap.add_argument("-o", "--output")
    ap.add_argument("--size", type=int, default=1024, help="long side in pixels the model works at (default 1024)")
    ap.add_argument("--strength", type=float, default=1.0,
                    help="line darkness: above 1 keeps fainter lines, below 1 drops them (default 1.0)")
    a = ap.parse_args()
    if a.download_only:
        print("Model ready:", get_model())
        return
    if not a.image:
        ap.error("give an image file")

    try:
        import numpy as np
        import onnxruntime as ort
        from PIL import Image, ImageOps
    except ImportError:
        sys.exit("Missing packages. Run:  pip install onnxruntime pillow numpy")

    img = ImageOps.exif_transpose(Image.open(a.image))
    if img.mode in ("RGBA", "LA", "P"):
        img = img.convert("RGBA")
        bg = Image.new("RGBA", img.size, (255, 255, 255, 255))
        img = Image.alpha_composite(bg, img)
    img = img.convert("RGB")
    w, h = img.size
    s = a.size / max(w, h)
    nw, nh = max(8, round(w * s / 8) * 8), max(8, round(h * s / 8) * 8)
    x = np.asarray(img.resize((nw, nh), Image.LANCZOS), dtype=np.float32) / 255.0
    x = x.transpose(2, 0, 1)[None]  # 1x3xHxW, 0..1

    sess = ort.InferenceSession(get_model(), providers=["CPUExecutionProvider"])
    y = sess.run(None, {sess.get_inputs()[0].name: x})[0]
    y = np.clip(np.squeeze(y), 0.0, 1.0)  # HxW, 1 = paper, 0 = line
    if a.strength != 1.0:
        y = 1.0 - np.clip((1.0 - y) * a.strength, 0.0, 1.0)
    # Logomaker works at 2400 px, so never write anything bigger than that (a big camera
    # photo would otherwise give a huge, soft upscale).
    k = min(1.0, 2400 / max(w, h))
    out = Image.fromarray((y * 255).astype(np.uint8), "L").resize((max(1, round(w * k)), max(1, round(h * k))), Image.LANCZOS)

    dst = a.output or os.path.splitext(a.image)[0] + "_lineart.png"
    out.save(dst)
    print("Saved", dst)


if __name__ == "__main__":
    main()
