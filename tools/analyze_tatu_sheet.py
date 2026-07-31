"""Analyze Cartas Tatú sheet layout."""
from pathlib import Path
from PIL import Image
import numpy as np

ROOT = Path(r"D:\CardHub\card-hub")
SRC = ROOT / "assets/cards/sources/tatu_cc0/Cartas_Tatu.png"
PREV = ROOT / "docs/screenshots/alpha/gauderio/assets/asset_original_sheet.png"

im = Image.open(SRC)
arr = np.asarray(im)
print("shape", arr.shape, "mode", im.mode)
gray = arr.mean(axis=2)
mask = gray > 120
ys, xs = np.where(mask)
x0, y0, x1, y1 = int(xs.min()), int(ys.min()), int(xs.max()), int(ys.max())
print("content bbox", x0, y0, x1, y1)
w, h = x1 - x0 + 1, y1 - y0 + 1
print("content size", w, h)
for cols, rows in [(10, 4), (8, 5), (5, 8)]:
    print(f"grid {cols}x{rows} cell~{w/cols:.1f}x{h/rows:.1f} aspect={(w/cols)/(h/rows):.3f}")

PREV.parent.mkdir(parents=True, exist_ok=True)
im.resize((1217, 762), Image.Resampling.LANCZOS).save(PREV)
print("preview", PREV)
