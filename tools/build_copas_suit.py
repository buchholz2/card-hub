"""Monta naipe de Copas: 1–7 com cálice master; 10–12 IA normalizada."""
from __future__ import annotations

import hashlib
import shutil
from pathlib import Path

import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(r"D:\CardHub\card-hub")
SRC_ACE = ROOT / "assets/cards/gauderio/redraw_ai/copas_1.png"
OUT = ROOT / "assets/cards/gauderio/final/copas"
SOURCE = OUT / "source"
SHOT = ROOT / "docs/screenshots/alpha/gauderio/final_deck/copas"
CURSOR = Path(r"C:\Users\danie\.cursor\projects\d-CardHub-card-hub\assets")
OUROS7 = ROOT / "assets/cards/gauderio/final/ouros/ouros_7.png"

W, H = 280, 430
PAPER = (252, 246, 232)
INK = (178, 42, 50)  ## vermelho do naipe Copas
FRAME_OUTER = (72, 48, 28)
FRAME_INNER = (196, 152, 58)

## Centros normalizados (nx, ny) medidos em reference_crops — NÃO inventar layout.
LAYOUTS = {
	1: [(0.500, 0.520)],
	2: [(0.504, 0.280), (0.498, 0.720)],
	3: [(0.320, 0.250), (0.655, 0.500), (0.309, 0.750)],
	4: [(0.263, 0.250), (0.710, 0.250), (0.275, 0.760), (0.716, 0.760)],
	5: [
		(0.273, 0.230),
		(0.725, 0.230),
		(0.499, 0.500),
		(0.266, 0.770),
		(0.718, 0.770),
	],
	6: [
		(0.275, 0.210),
		(0.723, 0.210),
		(0.271, 0.500),
		(0.720, 0.500),
		(0.265, 0.790),
		(0.716, 0.790),
	],
	7: [
		(0.275, 0.200),
		(0.725, 0.200),
		(0.500, 0.355),
		(0.275, 0.510),
		(0.725, 0.510),
		(0.275, 0.780),
		(0.725, 0.780),
	],
}
MAX_H = {1: 270, 2: 145, 3: 125, 4: 115, 5: 105, 6: 95, 7: 88}


def font(sz: int, bold: bool = True):
	names = ("segoeuib.ttf", "arialbd.ttf") if bold else ("segoeui.ttf", "arial.ttf")
	for n in names:
		try:
			return ImageFont.truetype(n, sz)
		except OSError:
			pass
	return ImageFont.load_default()


def sha(path: Path) -> str:
	return hashlib.sha256(path.read_bytes()).hexdigest().upper()


def extract_cup() -> Image.Image:
	im = cv2.imread(str(SRC_ACE))
	h, w = im.shape[:2]
	rgb = cv2.cvtColor(im, cv2.COLOR_BGR2RGB)
	## área central do cálice (evita índices)
	x0, y0, x1, y1 = 55, 55, 225, 385
	roi = rgb[y0:y1, x0:x1]
	paper = (
		(np.abs(roi[:, :, 0].astype(int) - 252) < 30)
		& (np.abs(roi[:, :, 1].astype(int) - 246) < 30)
		& (np.abs(roi[:, :, 2].astype(int) - 232) < 35)
	)
	obj = (~paper).astype(np.uint8) * 255
	obj = cv2.morphologyEx(obj, cv2.MORPH_CLOSE, np.ones((5, 5), np.uint8), iterations=2)
	obj = cv2.morphologyEx(obj, cv2.MORPH_OPEN, np.ones((3, 3), np.uint8), iterations=1)
	ys, xs = np.where(obj > 0)
	if len(xs) < 100:
		raise SystemExit("cup mask failed")
	bx0, by0 = int(xs.min()), int(ys.min())
	bx1, by1 = int(xs.max()) + 1, int(ys.max()) + 1
	pad = 6
	cx0 = max(0, x0 + bx0 - pad)
	cy0 = max(0, y0 + by0 - pad)
	cx1 = min(w, x0 + bx1 + pad)
	cy1 = min(h, y0 + by1 + pad)
	crop = im[cy0:cy1, cx0:cx1].copy()
	mask_full = np.zeros(im.shape[:2], np.uint8)
	mask_full[y0:y1, x0:x1] = obj
	alpha = mask_full[cy0:cy1, cx0:cx1]
	alpha = cv2.GaussianBlur(alpha, (3, 3), 0)
	rgba = cv2.cvtColor(crop, cv2.COLOR_BGR2BGRA)
	rgba[:, :, 3] = alpha
	out = Image.fromarray(cv2.cvtColor(rgba, cv2.COLOR_BGRA2RGBA))
	SOURCE.mkdir(parents=True, exist_ok=True)
	out.save(SOURCE / "cup_master.png")
	## versão pip (mais compacta, altura limitada)
	pip = out.copy()
	pip.thumbnail((96, 130), Image.Resampling.LANCZOS)
	pip.save(SOURCE / "cup_pip.png")
	print("cup", out.size, "pip", pip.size)
	return out, pip


def blank_card() -> Image.Image:
	img = Image.new("RGB", (W, H), PAPER)
	d = ImageDraw.Draw(img)
	m = 8
	d.rounded_rectangle([m, m, W - m, H - m], radius=14, outline=FRAME_OUTER, width=3)
	d.rounded_rectangle([m + 5, m + 5, W - m - 5, H - m - 5], radius=11, outline=FRAME_INNER, width=2)
	return img


def paste_cup(base: Image.Image, cup: Image.Image, cx: int, cy: int, max_h: int) -> None:
	c = cup.copy()
	c.thumbnail((int(max_h * 0.75), max_h), Image.Resampling.LANCZOS)
	base.paste(c, (cx - c.width // 2, cy - c.height // 2), c)


def draw_indices(img: Image.Image, rank: int, pip: Image.Image) -> None:
	## Só o número nos cantos (sem pipzinho de naipe).
	_ = pip
	d = ImageDraw.Draw(img)
	label = str(rank)
	f = font(42 if rank < 10 else 34)
	d.text((18, 12), label, fill=INK, font=f)
	corner = Image.new("RGBA", (70, 95), (0, 0, 0, 0))
	cd = ImageDraw.Draw(corner)
	cd.text((8, 4), label, fill=INK + (255,), font=f)
	corner = corner.rotate(180, expand=False)
	img.paste(corner, (W - 78, H - 100), corner)


def build_numeric(rank: int, cup: Image.Image, pip: Image.Image) -> Image.Image:
	img = blank_card()
	draw_indices(img, rank, pip)
	mh = MAX_H[rank]
	for nx, ny in LAYOUTS[rank]:
		paste_cup(img, cup, int(nx * W), int(ny * H), mh)
	return img


def normalize_ai(src: Path, dst: Path) -> None:
	im = Image.open(src).convert("RGB")
	tw, th = W * 2, H * 2
	scale = max(tw / im.width, th / im.height)
	nw, nh = int(im.width * scale), int(im.height * scale)
	im = im.resize((nw, nh), Image.Resampling.LANCZOS)
	left, top = (nw - tw) // 2, (nh - th) // 2
	im = im.crop((left, top, left + tw, top + th)).resize((W, H), Image.Resampling.LANCZOS)
	im.save(dst, optimize=True)


def build_gallery() -> None:
	SHOT.mkdir(parents=True, exist_ok=True)
	ranks = [1, 2, 3, 4, 5, 6, 7, 10, 11, 12]

	def load(r: int) -> Image.Image:
		return Image.open(OUT / f"copas_{r}.png").convert("RGB")

	cw, ch = 140, 215
	gap = 10
	grid = Image.new("RGB", (gap + 5 * (cw + gap), gap + 2 * (ch + gap) + 36), (16, 48, 34))
	d = ImageDraw.Draw(grid)
	d.text((gap, 10), "CardHub — Naipe de Copas completo (final)", fill=(240, 230, 200), font=font(14, False))
	for i, r in enumerate(ranks):
		row, col = divmod(i, 5)
		grid.paste(
			load(r).resize((cw, ch), Image.Resampling.LANCZOS),
			(gap + col * (cw + gap), 36 + gap + row * (ch + gap)),
		)
	grid.save(SHOT / "copas_full_grid.png", optimize=True)

	nums = [1, 2, 3, 4, 5, 6, 7]
	ng = Image.new("RGB", (gap + 7 * (cw + gap), ch + 50), (16, 48, 34))
	dn = ImageDraw.Draw(ng)
	dn.text((gap, 8), "Copas numericas 1–7", fill=(240, 230, 200), font=font(13, False))
	for i, r in enumerate(nums):
		ng.paste(load(r).resize((cw, ch), Image.Resampling.LANCZOS), (gap + i * (cw + gap), 32))
	ng.save(SHOT / "copas_numeric_cards.png", optimize=True)

	fw, fh = 200, 308
	fig = Image.new("RGB", (gap + 3 * (fw + gap), fh + 50), (16, 48, 34))
	df = ImageDraw.Draw(fig)
	df.text((gap, 8), "Sota / Cavalo / Rei de Copas", fill=(240, 230, 200), font=font(14, False))
	for i, r in enumerate([10, 11, 12]):
		fig.paste(load(r).resize((fw, fh), Image.Resampling.LANCZOS), (gap + i * (fw + gap), 32))
	fig.save(SHOT / "copas_figures.png", optimize=True)

	hand = Image.new("RGB", (720, 360), (14, 64, 38))
	dh = ImageDraw.Draw(hand)
	dh.text((20, 16), "Hand preview — Copas (3 cartas)", fill=(240, 230, 200), font=font(14, False))
	for i, r in enumerate([1, 7, 10]):
		hand.paste(load(r).resize((150, 230), Image.Resampling.LANCZOS), (60 + i * 200, 70))
	hand.save(SHOT / "copas_hand_preview.png", optimize=True)

	table = Image.new("RGB", (1180, 480), (14, 64, 38))
	dt = ImageDraw.Draw(table)
	dt.text((20, 14), "Table preview — 10 Copas", fill=(240, 230, 200), font=font(14, False))
	for i, r in enumerate(ranks):
		table.paste(load(r).resize((100, 154), Image.Resampling.LANCZOS), (30 + i * 114, 60))
	for i, r in enumerate([7, 10, 12]):
		table.paste(load(r).resize((120, 184), Image.Resampling.LANCZOS), (80 + i * 70, 250))
	dt.text((80, 440), "sobreposicao", fill=(200, 190, 160), font=font(12, False))
	table.save(SHOT / "copas_table_preview.png", optimize=True)

	mob = Image.new("RGB", (390, 844), (12, 52, 32))
	dm = ImageDraw.Draw(mob)
	dm.text((16, 20), "Mobile — Copas", fill=(240, 230, 200), font=font(14, False))
	pos = [(20, 60), (205, 60), (20, 280), (205, 280), (20, 500), (205, 500)]
	for i, r in enumerate([1, 2, 7, 10, 11, 12]):
		mob.paste(load(r).resize((160, 246), Image.Resampling.LANCZOS), pos[i])
	mob.save(SHOT / "copas_mobile_preview.png", optimize=True)

	qc = Image.new("RGB", (900, 220), (20, 40, 30))
	dq = ImageDraw.Draw(qc)
	dq.text((10, 8), "Comparacao de calices (mesmo master)", fill=(240, 230, 200), font=font(13, False))
	pip = Image.open(SOURCE / "cup_pip.png").convert("RGBA")
	for i in range(7):
		qc.paste(Image.new("RGB", (70, 95), PAPER), (20 + i * 120, 40))
		p = pip.copy()
		p.thumbnail((60, 85), Image.Resampling.LANCZOS)
		qc.paste(p, (25 + i * 120, 45), p)
		dq.text((40 + i * 120, 145), str(i + 1), fill=(220, 210, 180), font=font(14, False))
	qc.save(SHOT / "copas_quality_comparison.png", optimize=True)


def main() -> None:
	OUT.mkdir(parents=True, exist_ok=True)
	SOURCE.mkdir(parents=True, exist_ok=True)

	## Ouros 7 deve permanecer intacto
	ouros_hash_before = sha(OUROS7)

	cup, pip = extract_cup()
	for rank in range(1, 8):
		card = build_numeric(rank, cup, pip)
		card.save(OUT / f"copas_{rank}.png", optimize=True)
		print("numeric", rank)

	for rank, src_name in [
		(10, "ai_copas_10.png"),
		(11, "ai_copas_11.png"),
		(12, "ai_copas_12.png"),
	]:
		src = CURSOR / src_name
		if not src.exists():
			raise SystemExit(f"missing {src}")
		shutil.copyfile(src, SOURCE / src_name)
		normalize_ai(src, OUT / f"copas_{rank}.png")
		print("figure", rank)

	build_gallery()
	assert sha(OUROS7) == ouros_hash_before, "Ouros 7 was altered — abort"
	print("DONE — Ouros 7 intact", ouros_hash_before[:16])


if __name__ == "__main__":
	main()
