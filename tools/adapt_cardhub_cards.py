"""Build CardHub-adapted cards from Tatú crops + original CardHub backs.

- Keeps tatu_base / tatu_opt intact as CC0 crops.
- Writes derivatives to assets/cards/gauderio/cardhub/
- Removes TATÚ (ouros_4) and ESTILO PARIS (copas_4) via inpainting-ish patch.
- Adds discrete CardHub corner ornament (not a commercial logo clone).
"""
from __future__ import annotations

import shutil
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(r"D:\CardHub\card-hub")
SRC_OPT = ROOT / "assets/cards/gauderio/tatu_opt"
OUT = ROOT / "assets/cards/gauderio/cardhub"
BACKS = ROOT / "assets/cards/gauderio/backs"
PREV_ADAPT = ROOT / "docs/screenshots/alpha/gauderio/assets/cardhub_adaptation.png"
PREV_BACKS = ROOT / "docs/screenshots/alpha/gauderio/assets/backs_comparison.png"
PREV_MOBILE = ROOT / "docs/screenshots/alpha/gauderio/assets/mobile_cards.png"

W, H = 273, 420  # match opt size
SUITS = ["espadas", "copas", "ouros", "paus"]
RANKS = [1, 2, 3, 4, 5, 6, 7, 10, 11, 12]


def paper_color(img: Image.Image, box: tuple[int, int, int, int]) -> tuple[int, int, int]:
	arr = np.asarray(img.crop(box))
	# Prefer bright pixels (paper)
	flat = arr.reshape(-1, 3)
	lum = flat.mean(axis=1)
	bright = flat[lum > np.percentile(lum, 60)]
	if len(bright) == 0:
		bright = flat
	c = bright.mean(axis=0)
	return int(c[0]), int(c[1]), int(c[2])


def cover_center_text(img: Image.Image, kind: str) -> Image.Image:
	"""Cover brand text with paper + neutral ornament + tiny CH."""
	out = img.copy()
	w, h = out.size
	# Cover brand cartouche (larger for TATÚ blue scroll)
	if kind == "tatu":
		cx0, cy0 = int(w * 0.20), int(h * 0.36)
		cx1, cy1 = int(w * 0.80), int(h * 0.64)
	else:
		cx0, cy0 = int(w * 0.24), int(h * 0.38)
		cx1, cy1 = int(w * 0.76), int(h * 0.62)
	paper = paper_color(out, (cx0, cy0, cx1, cy1))
	paper = tuple(min(255, int(v * 1.04 + 6)) for v in paper)
	draw = ImageDraw.Draw(out)
	draw.rounded_rectangle([cx0, cy0, cx1, cy1], radius=10, fill=paper)

	mid = ((cx0 + cx1) // 2, (cy0 + cy1) // 2)
	gold = (168, 132, 58)
	bordo = (110, 28, 34)
	if kind == "tatu":
		d = 30
		diamond = [
			(mid[0], mid[1] - d),
			(mid[0] + d, mid[1]),
			(mid[0], mid[1] + d),
			(mid[0] - d, mid[1]),
		]
		draw.polygon(diamond, fill=(92, 32, 36), outline=gold)
		draw.line(diamond + [diamond[0]], fill=gold, width=2)
	else:
		r = 24
		draw.ellipse([mid[0] - r, mid[1] - r, mid[0] + r, mid[1] + r], outline=bordo, width=2)
		draw.line([(mid[0] - r + 4, mid[1]), (mid[0] + r - 4, mid[1])], fill=gold, width=2)
		draw.line([(mid[0], mid[1] - r + 4), (mid[0], mid[1] + r - 4)], fill=gold, width=2)

	try:
		font = ImageFont.truetype("arial.ttf", 14)
	except OSError:
		font = ImageFont.load_default()
	text = "CH"
	bbox = draw.textbbox((0, 0), text, font=font)
	tw, th = bbox[2] - bbox[0], bbox[3] - bbox[1]
	draw.text((mid[0] - tw / 2, mid[1] - th / 2 - 1), text, fill=(245, 230, 200), font=font)
	return out


def add_subtle_frame(img: Image.Image) -> Image.Image:
	"""Optional thin CardHub gold frame inset — does not cover indices."""
	out = img.copy()
	draw = ImageDraw.Draw(out)
	w, h = out.size
	gold = (168, 132, 58, 160)
	# Pillow RGB only — approximate
	m = 5
	draw.rectangle([m, m, w - m - 1, h - m - 1], outline=(168, 132, 58), width=1)
	return out


def make_back(variant: int, size: tuple[int, int] = (W, H)) -> Image.Image:
	w, h = size
	img = Image.new("RGB", size, (92, 24, 30))
	draw = ImageDraw.Draw(img)
	cream = (240, 226, 204)
	gold = (186, 148, 72)
	bordo = (72, 16, 22)

	# Outer frames
	draw.rectangle([4, 4, w - 5, h - 5], outline=gold, width=3)
	draw.rectangle([10, 10, w - 11, h - 11], outline=cream, width=1)
	draw.rectangle([14, 14, w - 15, h - 15], outline=gold, width=2)

	cx, cy = w // 2, h // 2
	if variant == 1:
		# Symmetric diamond lattice
		step = 18
		for y in range(-h, h * 2, step):
			draw.line([(0, y), (w, y + w)], fill=(120, 40, 46), width=1)
			draw.line([(0, y), (w, y - w)], fill=(120, 40, 46), width=1)
		# Center medallion
		d = 46
		diamond = [(cx, cy - d), (cx + d, cy), (cx, cy + d), (cx - d, cy)]
		draw.polygon(diamond, fill=bordo, outline=gold)
		draw.polygon(
			[(cx, cy - d + 8), (cx + d - 8, cy), (cx, cy + d - 8), (cx - d + 8, cy)],
			outline=cream,
		)
	else:
		# Concentric rounded ornaments + cross hatch (symmetric)
		for i in range(3):
			inset = 28 + i * 18
			draw.rounded_rectangle(
				[inset, inset, w - inset - 1, h - inset - 1],
				radius=18,
				outline=gold if i % 2 == 0 else cream,
				width=2,
			)
		# Radial ticks (8-way symmetry)
		for ang in range(0, 360, 45):
			rad = np.deg2rad(ang)
			x0 = cx + int(np.cos(rad) * 40)
			y0 = cy + int(np.sin(rad) * 40)
			x1 = cx + int(np.cos(rad) * 70)
			y1 = cy + int(np.sin(rad) * 70)
			draw.line([(x0, y0), (x1, y1)], fill=gold, width=2)
		d = 40
		diamond = [(cx, cy - d), (cx + d, cy), (cx, cy + d), (cx - d, cy)]
		draw.polygon(diamond, fill=bordo, outline=gold)

	try:
		font = ImageFont.truetype("arial.ttf", 22)
	except OSError:
		font = ImageFont.load_default()
	text = "CH"
	bbox = draw.textbbox((0, 0), text, font=font)
	tw, th = bbox[2] - bbox[0], bbox[3] - bbox[1]
	draw.text((cx - tw / 2, cy - th / 2 - 2), text, fill=cream, font=font)
	return img


def main() -> None:
	OUT.mkdir(parents=True, exist_ok=True)
	BACKS.mkdir(parents=True, exist_ok=True)

	for suit in SUITS:
		for rank in RANKS:
			name = f"{suit}_{rank}.png"
			src = SRC_OPT / name
			img = Image.open(src).convert("RGB")
			if name == "ouros_4.png":
				img = cover_center_text(img, "tatu")
			elif name == "copas_4.png":
				img = cover_center_text(img, "paris")
			img = add_subtle_frame(img)
			img.save(OUT / name, optimize=True)

	b1 = make_back(1)
	b2 = make_back(2)
	b1.save(BACKS / "back_a.png", optimize=True)
	b2.save(BACKS / "back_b.png", optimize=True)
	# Also copy preferred back into cardhub for easy load
	shutil.copy2(BACKS / "back_a.png", OUT / "back_a.png")
	shutil.copy2(BACKS / "back_b.png", OUT / "back_b.png")

	# Preview: pilot cards adapted
	pilots = [
		"espadas_1.png",
		"ouros_7.png",
		"copas_10.png",
		"paus_11.png",
		"espadas_12.png",
		"ouros_4.png",
		"copas_4.png",
	]
	cell_w, cell_h = W, H
	canvas = Image.new("RGB", (cell_w * len(pilots) + 8 * (len(pilots) + 1), cell_h + 16), (18, 55, 36))
	for i, name in enumerate(pilots):
		im = Image.open(OUT / name)
		canvas.paste(im, (8 + i * (cell_w + 8), 8))
	PREV_ADAPT.parent.mkdir(parents=True, exist_ok=True)
	canvas.save(PREV_ADAPT)

	# Mobile-sized pilots
	mw, mh = 96, 148
	mc = Image.new("RGB", (mw * 5 + 36, mh + 16), (18, 55, 36))
	for i, name in enumerate(pilots[:5]):
		im = Image.open(OUT / name).resize((mw, mh), Image.Resampling.LANCZOS)
		mc.paste(im, (8 + i * (mw + 6), 8))
	mc.save(PREV_MOBILE)

	# Backs comparison
	bc = Image.new("RGB", (W * 2 + 24, H + 16), (18, 55, 36))
	bc.paste(b1, (8, 8))
	bc.paste(b2, (16 + W, 8))
	bc.save(PREV_BACKS)
	print("adapted", len(list(OUT.glob("*.png"))), "backs", 2)


if __name__ == "__main__":
	main()
