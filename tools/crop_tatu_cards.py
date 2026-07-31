"""Crop 40 Spanish cards from Cartas Tatú CC0 sheet (uniform 10×4).

Layout of this specific sheet (verified visually):
  rows top→bottom: espadas, copas, ouros, paus
  cols left→right: 1,2,3,4,5,6,7,10,11,12
"""
from __future__ import annotations

import json
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

ROOT = Path(r"D:\CardHub\card-hub")
SRC = ROOT / "assets/cards/sources/tatu_cc0/Cartas_Tatu.png"
OUT_BASE = ROOT / "assets/cards/gauderio/tatu_base"
OUT_OPT = ROOT / "assets/cards/gauderio/tatu_opt"
GRID_PREV = ROOT / "docs/screenshots/alpha/gauderio/assets/cropped_cards_grid.png"
META = ROOT / "assets/cards/gauderio/tatu_base/crop_meta.json"

SUITS = ["espadas", "copas", "ouros", "paus"]
RANKS = [1, 2, 3, 4, 5, 6, 7, 10, 11, 12]
COLS = 10
ROWS = 4
# Stronger trim to avoid neighbor card bleed from photo perspective
TRIM_X_RATIO = 0.035
TRIM_Y_RATIO = 0.028
OPT_H = 420
OPT_W = int(round(OPT_H * 0.65))


def content_bbox(gray: np.ndarray) -> tuple[int, int, int, int]:
	# Cards are bright paper on darker wood
	mask = gray > 125
	ys, xs = np.where(mask)
	if len(xs) < 1000:
		return 0, 0, gray.shape[1] - 1, gray.shape[0] - 1
	# Percentile to ignore specular highlights / noise
	x0 = int(np.percentile(xs, 0.2))
	x1 = int(np.percentile(xs, 99.8))
	y0 = int(np.percentile(ys, 0.2))
	y1 = int(np.percentile(ys, 99.8))
	return x0, y0, x1, y1


def refine_edges(crop: Image.Image) -> Image.Image:
	arr = np.asarray(crop.convert("RGB"))
	gray = arr.mean(axis=2)
	h, w = gray.shape
	mask = gray > 100
	ys, xs = np.where(mask)
	if len(xs) < 200:
		return crop
	x0 = int(np.percentile(xs, 0.5))
	x1 = int(np.percentile(xs, 99.5))
	y0 = int(np.percentile(ys, 0.5))
	y1 = int(np.percentile(ys, 99.5))
	pad = 3
	x0 = max(0, x0 - pad)
	y0 = max(0, y0 - pad)
	x1 = min(w - 1, x1 + pad)
	y1 = min(h - 1, y1 + pad)
	out = crop.crop((x0, y0, x1 + 1, y1 + 1))
	if out.size[0] < 100 or out.size[1] < 150:
		return crop
	# Normalize to consistent aspect ~0.65 without destructive source rewrite:
	# only used for opt; base keeps refined crop as-is
	return out


def main() -> None:
	im = Image.open(SRC).convert("RGB")
	arr = np.asarray(im)
	gray = arr.mean(axis=2)
	x0, y0, x1, y1 = content_bbox(gray)
	# Small outer inset
	inset = 4
	x0 += inset
	y0 += inset
	x1 -= inset
	y1 -= inset
	sheet = im.crop((x0, y0, x1 + 1, y1 + 1))
	sw, sh = sheet.size
	cw = sw / COLS
	ch = sh / ROWS
	print("bbox", x0, y0, x1, y1, "sheet", sw, sh, "cell", round(cw, 1), round(ch, 1))

	OUT_BASE.mkdir(parents=True, exist_ok=True)
	OUT_OPT.mkdir(parents=True, exist_ok=True)

	meta = {
		"source": "assets/cards/sources/tatu_cc0/Cartas_Tatu.png",
		"sheet_bbox": [x0, y0, x1, y1],
		"suit_rows": SUITS,
		"rank_cols": RANKS,
		"method": "uniform_10x4_v2",
		"cards": {},
	}

	thumbs: list[Image.Image] = []
	tx = int(round(cw * TRIM_X_RATIO))
	ty = int(round(ch * TRIM_Y_RATIO))
	for r, suit in enumerate(SUITS):
		for c, rank in enumerate(RANKS):
			left = int(round(c * cw)) + tx
			top = int(round(r * ch)) + ty
			right = int(round((c + 1) * cw)) - tx
			bottom = int(round((r + 1) * ch)) - ty
			raw = sheet.crop((left, top, right, bottom))
			card = refine_edges(raw)
			# Mild unsharp for opt readability
			name = f"{suit}_{rank}.png"
			card.save(OUT_BASE / name, optimize=True)
			opt = card.resize((OPT_W, OPT_H), Image.Resampling.LANCZOS)
			opt = opt.filter(ImageFilter.UnsharpMask(radius=1.2, percent=80, threshold=2))
			opt.save(OUT_OPT / name, optimize=True)
			meta["cards"][name] = {
				"suit": suit,
				"rank": rank,
				"size": list(card.size),
				"cell": [left, top, right, bottom],
			}
			thumbs.append(opt)
			print(name, card.size)

	canvas = Image.new("RGB", (OPT_W * 10 + 44, OPT_H * 4 + 20), (18, 55, 36))
	i = 0
	for r in range(4):
		for c in range(10):
			canvas.paste(thumbs[i], (4 + c * (OPT_W + 4), 4 + r * (OPT_H + 4)))
			i += 1
	GRID_PREV.parent.mkdir(parents=True, exist_ok=True)
	canvas.save(GRID_PREV)
	META.write_text(json.dumps(meta, indent=2), encoding="utf-8")
	print("OK", len(meta["cards"]))


if __name__ == "__main__":
	main()
