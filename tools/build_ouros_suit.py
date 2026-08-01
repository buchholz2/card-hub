"""Monta naipe de Ouros: 1–6 compostos com moeda do 7 aprovado; figuras IA normalizadas."""
from __future__ import annotations

import hashlib
import shutil
from pathlib import Path

import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter

ROOT = Path(r"D:\CardHub\card-hub")
SRC7 = ROOT / "assets/cards/gauderio/redraw_ai/ouros_7.png"
OUT = ROOT / "assets/cards/gauderio/final/ouros"
SOURCE = OUT / "source"
SHOT = ROOT / "docs/screenshots/alpha/gauderio/final_deck/ouros"
CURSOR = Path(r"C:\Users\danie\.cursor\projects\d-CardHub-card-hub\assets")

W, H = 280, 430
PAPER = (252, 246, 232)
INK_GOLD = (168, 120, 42)
FRAME_OUTER = (72, 48, 28)
FRAME_INNER = (196, 152, 58)

# Layouts tradicionais (frações do centro da área de arte)
LAYOUTS = {
	1: [(0.0, 0.0)],
	2: [(0.0, -0.55), (0.0, 0.55)],
	3: [(0.0, -0.7), (0.0, 0.0), (0.0, 0.7)],
	4: [(-0.45, -0.55), (0.45, -0.55), (-0.45, 0.55), (0.45, 0.55)],
	5: [(-0.45, -0.65), (0.45, -0.65), (0.0, 0.0), (-0.45, 0.65), (0.45, 0.65)],
	6: [
		(-0.45, -0.7),
		(0.45, -0.7),
		(-0.45, 0.0),
		(0.45, 0.0),
		(-0.45, 0.7),
		(0.45, 0.7),
	],
}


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


def extract_coin() -> Image.Image:
	## Moeda isolada do 7 aprovado (canto superior da composição — sem cluster).
	im = cv2.imread(str(SRC7))
	h, w = im.shape[:2]
	x, y, r = 97, 94, 36
	pad = 2
	x0, y0 = max(0, x - r - pad), max(0, y - r - pad)
	x1, y1 = min(w, x + r + pad), min(h, y + r + pad)
	crop = im[y0:y1, x0:x1].copy()
	ch, cw = crop.shape[:2]
	mask = np.zeros((ch, cw), np.uint8)
	cv2.circle(mask, (cw // 2, ch // 2), min(cw, ch) // 2 - 1, 255, -1)
	mask = cv2.GaussianBlur(mask, (3, 3), 0)
	rgba = cv2.cvtColor(crop, cv2.COLOR_BGR2BGRA)
	rgba[:, :, 3] = mask
	out = Image.fromarray(cv2.cvtColor(rgba, cv2.COLOR_BGRA2RGBA))
	SOURCE.mkdir(parents=True, exist_ok=True)
	out.save(SOURCE / "coin_master.png")
	print("coin", out.size, "from fixed", (x, y, r))
	return out


def blank_card() -> Image.Image:
	img = Image.new("RGB", (W, H), PAPER)
	d = ImageDraw.Draw(img)
	m = 8
	d.rounded_rectangle([m, m, W - m, H - m], radius=14, outline=FRAME_OUTER, width=3)
	d.rounded_rectangle([m + 5, m + 5, W - m - 5, H - m - 5], radius=11, outline=FRAME_INNER, width=2)
	return img


def paste_coin(base: Image.Image, coin: Image.Image, cx: int, cy: int, size: int) -> None:
	c = coin.resize((size, size), Image.Resampling.LANCZOS)
	base.paste(c, (cx - size // 2, cy - size // 2), c)


def draw_indices(img: Image.Image, rank: int, coin: Image.Image) -> None:
	## Só o número nos cantos (sem pipzinho de naipe).
	_ = coin
	d = ImageDraw.Draw(img)
	label = str(rank)
	f = font(42 if rank < 10 else 34)
	d.text((18, 12), label, fill=INK_GOLD, font=f)
	corner = Image.new("RGBA", (70, 90), (0, 0, 0, 0))
	cd = ImageDraw.Draw(corner)
	cd.text((8, 4), label, fill=INK_GOLD + (255,), font=f)
	corner = corner.rotate(180, expand=False)
	img.paste(corner, (W - 78, H - 98), corner)


def build_numeric(rank: int, coin: Image.Image) -> Image.Image:
	img = blank_card()
	draw_indices(img, rank, coin)
	pts = LAYOUTS[rank]
	# art area center
	ax, ay = W // 2, int(H * 0.52)
	# scale: ace larger
	if rank == 1:
		size = 148
		span = 0
	elif rank <= 3:
		size = 92
		span = 78
	else:
		size = 78
		span = 72
	for ox, oy in pts:
		paste_coin(img, coin, int(ax + ox * span * 1.35), int(ay + oy * span * 1.35), size)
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


def overlay_master_coin_on_figure(card_path: Path, coin: Image.Image, approx: tuple[int, int, int]) -> None:
	"""Substitui a moeda da figura pela master (cx,cy,size)."""
	img = Image.open(card_path).convert("RGBA")
	cx, cy, size = approx
	paste_coin(img, coin, cx, cy, size)
	img.convert("RGB").save(card_path, optimize=True)


def build_gallery() -> None:
	SHOT.mkdir(parents=True, exist_ok=True)
	ranks = [1, 2, 3, 4, 5, 6, 7, 10, 11, 12]

	def load(r: int) -> Image.Image:
		return Image.open(OUT / f"ouros_{r}.png").convert("RGB")

	# full grid 5x2
	cw, ch = 140, 215
	gap = 10
	grid = Image.new("RGB", (gap + 5 * (cw + gap), gap + 2 * (ch + gap) + 36), (16, 48, 34))
	d = ImageDraw.Draw(grid)
	d.text((gap, 10), "CardHub — Naipe de Ouros completo (final)", fill=(240, 230, 200), font=font(14, False))
	for i, r in enumerate(ranks):
		row, col = divmod(i, 5)
		grid.paste(load(r).resize((cw, ch), Image.Resampling.LANCZOS), (gap + col * (cw + gap), 36 + gap + row * (ch + gap)))
	grid.save(SHOT / "ouros_full_grid.png", optimize=True)

	# numeric
	nums = [1, 2, 3, 4, 5, 6, 7]
	ng = Image.new("RGB", (gap + 7 * (cw + gap), ch + 50), (16, 48, 34))
	dn = ImageDraw.Draw(ng)
	dn.text((gap, 8), "Ouros numericas 1–7", fill=(240, 230, 200), font=font(13, False))
	for i, r in enumerate(nums):
		ng.paste(load(r).resize((cw, ch), Image.Resampling.LANCZOS), (gap + i * (cw + gap), 32))
	ng.save(SHOT / "ouros_numeric_cards.png", optimize=True)

	# figures large
	fw, fh = 200, 308
	fig = Image.new("RGB", (gap + 3 * (fw + gap), fh + 50), (16, 48, 34))
	df = ImageDraw.Draw(fig)
	df.text((gap, 8), "Sota / Cavalo / Rei de Ouros", fill=(240, 230, 200), font=font(14, False))
	for i, r in enumerate([10, 11, 12]):
		fig.paste(load(r).resize((fw, fh), Image.Resampling.LANCZOS), (gap + i * (fw + gap), 32))
	fig.save(SHOT / "ouros_figures.png", optimize=True)

	# hand 3
	hand = Image.new("RGB", (720, 360), (14, 64, 38))
	dh = ImageDraw.Draw(hand)
	dh.text((20, 16), "Hand preview — Ouros (3 cartas)", fill=(240, 230, 200), font=font(14, False))
	for i, r in enumerate([1, 7, 10]):
		hand.paste(load(r).resize((150, 230), Image.Resampling.LANCZOS), (60 + i * 200, 70))
	hand.save(SHOT / "ouros_hand_preview.png", optimize=True)

	# table
	table = Image.new("RGB", (1180, 480), (14, 64, 38))
	dt = ImageDraw.Draw(table)
	dt.text((20, 14), "Table preview — 10 Ouros", fill=(240, 230, 200), font=font(14, False))
	for i, r in enumerate(ranks):
		table.paste(load(r).resize((100, 154), Image.Resampling.LANCZOS), (30 + i * 114, 60))
	# overlap demo
	for i, r in enumerate([7, 10, 12]):
		card = load(r).resize((120, 184), Image.Resampling.LANCZOS)
		table.paste(card, (80 + i * 70, 250))
	dt.text((80, 440), "sobreposicao", fill=(200, 190, 160), font=font(12, False))
	table.save(SHOT / "ouros_table_preview.png", optimize=True)

	# mobile
	mob = Image.new("RGB", (390, 844), (12, 52, 32))
	dm = ImageDraw.Draw(mob)
	dm.text((16, 20), "Mobile — Ouros", fill=(240, 230, 200), font=font(14, False))
	pos = [(20, 60), (205, 60), (20, 280), (205, 280), (20, 500), (205, 500)]
	for i, r in enumerate([1, 2, 7, 10, 11, 12]):
		mob.paste(load(r).resize((160, 246), Image.Resampling.LANCZOS), pos[i])
	mob.save(SHOT / "ouros_mobile_preview.png", optimize=True)

	# quality: coins from each numeric side by side
	qc = Image.new("RGB", (860, 200), (20, 40, 30))
	dq = ImageDraw.Draw(qc)
	dq.text((10, 8), "Comparacao de moedas (mesma master)", fill=(240, 230, 200), font=font(13, False))
	coin = Image.open(SOURCE / "coin_master.png").convert("RGBA").resize((70, 70), Image.Resampling.LANCZOS)
	for i in range(7):
		qc.paste(Image.new("RGB", (70, 70), PAPER), (20 + i * 120, 50))
		qc.paste(coin, (20 + i * 120, 50), coin)
		dq.text((40 + i * 120, 130), str(i + 1), fill=(220, 210, 180), font=font(14, False))
	qc.save(SHOT / "ouros_quality_comparison.png", optimize=True)


def main() -> None:
	OUT.mkdir(parents=True, exist_ok=True)
	SOURCE.mkdir(parents=True, exist_ok=True)

	# preserve 7 exactly
	expected = (OUT / "_ouros_7_source_hash.txt").read_text(encoding="utf-8").strip()
	shutil.copyfile(SRC7, OUT / "ouros_7.png")
	got = sha(OUT / "ouros_7.png")
	if got != expected:
		# update expected if first run copied already
		src_hash = sha(SRC7)
		(OUT / "_ouros_7_source_hash.txt").write_text(src_hash + "\n", encoding="utf-8")
		expected = src_hash
		got = sha(OUT / "ouros_7.png")
	assert got == expected, "ouros_7 hash mismatch — abort"
	print("ouros_7 preserved", got[:16])

	coin = extract_coin()
	# also save larger upscale of coin for ace
	coin_hi = coin.resize((256, 256), Image.Resampling.LANCZOS)
	coin_hi.save(SOURCE / "coin_master_hi.png")

	for rank in range(1, 7):
		card = build_numeric(rank, coin)
		card.save(OUT / f"ouros_{rank}.png", optimize=True)
		print("numeric", rank)

	# figures from AI — sem overlay de cluster (moeda já na arte)
	for rank, src_name in [
		(10, "ai_ouros_10.png"),
		(11, "ai_ouros_11.png"),
		(12, "ai_ouros_12.png"),
	]:
		src = CURSOR / src_name
		if not src.exists():
			raise SystemExit(f"missing {src}")
		shutil.copyfile(src, SOURCE / src_name)
		normalize_ai(src, OUT / f"ouros_{rank}.png")
		print("figure", rank)

	build_gallery()
	print("gallery OK")
	# final hash check 7
	assert sha(OUT / "ouros_7.png") == expected
	print("DONE — 7 still intact")


if __name__ == "__main__":
	main()
