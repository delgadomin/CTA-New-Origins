"""Project a tileable texture into an isometric 128x64 diamond.

Usage:
  python project_textures.py --input grass.png --out grass_diamond.png --variants 4

Requires: Pillow, numpy.
"""
import argparse
import os

import numpy as np
from PIL import Image


def project_to_diamond(img: Image.Image) -> Image.Image:
    src = img.convert("RGBA")
    w, h = src.size
    out = Image.new("RGBA", (128, 64), (0, 0, 0, 0))
    src_px = src.load()
    out_px = out.load()
    for y in range(64):
        for x in range(128):
            dx = abs(x - 64) / 64.0
            dy = abs(y - 32) / 32.0
            if dx + dy > 1.0:
                continue
            # Map diamond pixel back to source UV.
            # Simple: scale and rotate.
            u = (x / 128.0) * 2.0 - 1.0
            v = (y / 64.0) * 2.0 - 1.0
            # Rotate 45 deg and scale.
            ru = (u + v) * 0.5
            rv = (v - u) * 0.5
            sx = int((ru * 0.5 + 0.5) * w) % w
            sy = int((rv * 0.5 + 0.5) * h) % h
            out_px[x, y] = src_px[sx, sy]
    return out


def make_variants(img: Image.Image, n: int, out_dir: str, base_name: str):
    os.makedirs(out_dir, exist_ok=True)
    for i in range(n):
        v = img.copy()
        # Simple variation: slight brightness jitter.
        arr = np.array(v, dtype=np.float32)
        arr[:, :, :3] *= (0.9 + 0.2 * (i / max(1, n - 1)))
        arr = np.clip(arr, 0, 255).astype(np.uint8)
        v = Image.fromarray(arr, "RGBA")
        v.save(os.path.join(out_dir, "%s_%d.png" % (base_name, i)))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--input", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--variants", type=int, default=1)
    ap.add_argument("--out-dir", default=".")
    args = ap.parse_args()

    img = Image.open(args.input)
    diamond = project_to_diamond(img)
    os.makedirs(os.path.dirname(args.out) or ".", exist_ok=True)
    diamond.save(args.out)
    if args.variants > 1:
        make_variants(diamond, args.variants, args.out_dir, os.path.splitext(os.path.basename(args.out))[0])
    print("Projected %s -> %s" % (args.input, args.out))


if __name__ == "__main__":
    main()
