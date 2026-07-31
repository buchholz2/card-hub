"""Normalize generated pilot images into assets/cards/gauderio/pilot_v2 and screenshots."""
from __future__ import annotations

from pathlib import Path
from PIL import Image

ROOT = Path(r"D:\CardHub\card-hub")
SRC = Path(r"C:\Users\danie\.cursor\projects\d-CardHub-card-hub\assets")
OUT = ROOT / "assets/cards/gauderio/pilot_v2"
SHOT = ROOT / "docs/screenshots/alpha/gauderio/art_rework"
W, H = 280, 430

MAP = {
	"a": {
		"espadas_1": "pilot_a_espadas_1.png",
		"ouros_7": "pilot_a_ouros_7.png",
		"copas_10": "pilot_a_copas_10.png",
		"paus_11": "pilot_a_paus_11.png",
		"espadas_12": "pilot_a_espadas_12.png",
		"back": "pilot_a_back.png",
	},
	"b": {
		"espadas_1": "pilot_b_espadas_1.png",
		"ouros_7": "pilot_b_ouros_7.png",
		"copas_10": "pilot_b_copas_10.png",
		"paus_11": "pilot_b_paus_11.png",
		"espadas_12": "pilot_b_espadas_12.png",
		"back": "pilot_b_back.png",
	},
	"c": {
		"espadas_1": "pilot_c_espadas_1.png",
		"ouros_7": "pilot_c_ouros_7.png",
		"copas_10": "pilot_c_copas_10.png",
		"paus_11": "pilot_c_paus_11.png",
		"espadas_12": "pilot_c_espadas_12.png",
		"back": "pilot_c_back.png",
	},
}


def fit(im: Image.Image) -> Image.Image:
	im = im.convert("RGB")
	# center-crop to card aspect then resize
	tw, th = W, H
	aspect = tw / th
	w, h = im.size
	if w / h > aspect:
		nw = int(h * aspect)
		x0 = (w - nw) // 2
		im = im.crop((x0, 0, x0 + nw, h))
	else:
		nh = int(w / aspect)
		y0 = (h - nh) // 2
		im = im.crop((0, y0, w, y0 + nh))
	return im.resize((tw, th), Image.Resampling.LANCZOS)


def main():
	SHOT.mkdir(parents=True, exist_ok=True)
	strips = []
	for style, files in MAP.items():
		d = OUT / style
		d.mkdir(parents=True, exist_ok=True)
		row = []
		order = ["espadas_1", "ouros_7", "copas_10", "paus_11", "espadas_12", "back"]
		for key in order:
			src = SRC / files[key]
			if not src.exists():
				raise FileNotFoundError(src)
			im = fit(Image.open(src))
			name = f"{key}.png" if key != "back" else "back.png"
			# key is already suit_rank except back
			out_name = "back.png" if key == "back" else f"{key}.png"
			im.save(d / out_name, optimize=True)
			row.append(im)
			print("saved", style, out_name, src.name)
		gap = 10
		strip = Image.new("RGB", (W * len(row) + gap * (len(row) + 1), H + 24), (14, 48, 34))
		for i, im in enumerate(row):
			strip.paste(im, (gap + i * (W + gap), 12))
		strips.append(strip)
		strip.save(SHOT / f"option_{style}.png")

	gw = max(s.size[0] for s in strips)
	gh = sum(s.size[1] for s in strips) + 24
	grid = Image.new("RGB", (gw, gh), (14, 48, 34))
	y = 10
	for s in strips:
		grid.paste(s, (8, y))
		y += s.size[1] + 8
	grid.save(SHOT / "comparison_grid.png")
	backs = Image.new("RGB", (W * 3 + 40, H + 20), (14, 48, 34))
	for i, st in enumerate("abc"):
		backs.paste(Image.open(OUT / st / "back.png"), (10 + i * (W + 10), 10))
	backs.save(SHOT / "backs.png")
	# mobile strip of style B
	mw, mh = 96, 148
	mobile = Image.new("RGB", (mw * 5 + 48, mh + 20), (14, 48, 34))
	for i, key in enumerate(["espadas_1", "ouros_7", "copas_10", "paus_11", "espadas_12"]):
		im = Image.open(OUT / "b" / f"{key}.png").resize((mw, mh), Image.Resampling.LANCZOS)
		mobile.paste(im, (8 + i * (mw + 8), 10))
	mobile.save(SHOT / "mobile_view.png")
	print("ok")


if __name__ == "__main__":
	main()
