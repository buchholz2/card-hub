"""Corrige Copas 1–7: layout = composição original (reference_crops)."""
from __future__ import annotations

import hashlib
import shutil
from pathlib import Path

import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(r"D:\CardHub\card-hub")
REF = ROOT / "assets/cards/reference_crops"
OUT = ROOT / "assets/cards/gauderio/final/copas"
SOURCE = OUT / "source"
WRONG = SOURCE / "wrong_layout"
CUP = SOURCE / "cup_master.png"
OUROS7 = ROOT / "assets/cards/gauderio/final/ouros/ouros_7.png"
SHOT = ROOT / "docs/screenshots/alpha/gauderio/final_deck/copas_fix_layout"
SHOT_MAIN = ROOT / "docs/screenshots/alpha/gauderio/final_deck/copas"

W, H = 280, 430
PAPER = (252, 246, 232)
INK = (178, 42, 50)
FRAME_OUTER = (72, 48, 28)
FRAME_INNER = (196, 152, 58)

## Centros normalizados (nx, ny) medidos nas cartas originais.
## Ace: centro real (detecção de pico ficou na base).
## 7: R-topo ajustado (detecção desviou); demais = distância transform.
LAYOUTS: dict[int, list[tuple[float, float]]] = {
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
	## 3+3 laterais + 1 central entre 1ª e 2ª fileira (baraja tradicional)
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

## Altura máx. do cálice (px) por rank — proporcional ao original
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


def blank_card() -> Image.Image:
	img = Image.new("RGB", (W, H), PAPER)
	d = ImageDraw.Draw(img)
	m = 8
	d.rounded_rectangle([m, m, W - m, H - m], radius=14, outline=FRAME_OUTER, width=3)
	d.rounded_rectangle([m + 5, m + 5, W - m - 5, H - m - 5], radius=11, outline=FRAME_INNER, width=2)
	return img


def paste_cup(base: Image.Image, cup: Image.Image, cx: int, cy: int, max_h: int) -> None:
	c = cup.copy()
	c.thumbnail((int(max_h * 0.72), max_h), Image.Resampling.LANCZOS)
	base.paste(c, (cx - c.width // 2, cy - c.height // 2), c)


def draw_indices(img: Image.Image, rank: int, pip: Image.Image) -> None:
	## Só o número nos cantos (sem pipzinho de naipe).
	_ = pip
	d = ImageDraw.Draw(img)
	label = str(rank)
	f = font(42)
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


def backup_wrong() -> None:
	WRONG.mkdir(parents=True, exist_ok=True)
	for r in range(1, 8):
		src = OUT / f"copas_{r}.png"
		dst = WRONG / f"copas_{r}.png"
		if src.exists() and not dst.exists():
			shutil.copyfile(src, dst)
			print("backed", r)
		elif src.exists():
			## sobrescreve só se ainda não houver backup desta rodada? keep first wrong
			print("backup exists", r)


def build_comparisons() -> None:
	SHOT.mkdir(parents=True, exist_ok=True)
	cw, ch = 140, 215
	gap = 12
	label_h = 28

	for r in range(1, 8):
		orig = Image.open(REF / f"copas_{r}.png").convert("RGB").resize((cw, ch), Image.Resampling.LANCZOS)
		wrong = Image.open(WRONG / f"copas_{r}.png").convert("RGB").resize((cw, ch), Image.Resampling.LANCZOS)
		fixed = Image.open(OUT / f"copas_{r}.png").convert("RGB").resize((cw, ch), Image.Resampling.LANCZOS)
		panel = Image.new("RGB", (gap + 3 * (cw + gap), ch + label_h + gap + 24), (18, 42, 30))
		d = ImageDraw.Draw(panel)
		d.text((gap, 6), f"Copas {r} — original / errada / corrigida", fill=(240, 230, 200), font=font(13, False))
		for i, (im, lab) in enumerate([(orig, "original"), (wrong, "errada"), (fixed, "corrigida")]):
			x = gap + i * (cw + gap)
			panel.paste(im, (x, label_h))
			d.text((x + 8, label_h + ch + 4), lab, fill=(210, 200, 170), font=font(12, False))
		panel.save(SHOT / f"copas_{r}_compare.png", optimize=True)

	## grid completa corrigida
	ranks = [1, 2, 3, 4, 5, 6, 7, 10, 11, 12]
	grid = Image.new("RGB", (gap + 5 * (cw + gap), gap + 2 * (ch + gap) + 36), (16, 48, 34))
	dg = ImageDraw.Draw(grid)
	dg.text((gap, 10), "Copas — layout corrigido (composicao original)", fill=(240, 230, 200), font=font(14, False))
	for i, r in enumerate(ranks):
		row, col = divmod(i, 5)
		im = Image.open(OUT / f"copas_{r}.png").convert("RGB").resize((cw, ch), Image.Resampling.LANCZOS)
		grid.paste(im, (gap + col * (cw + gap), 36 + gap + row * (ch + gap)))
	grid.save(SHOT / "copas_full_grid.png", optimize=True)
	grid.save(SHOT_MAIN / "copas_full_grid.png", optimize=True)

	## strip comparação 1–7
	strip_w = gap + 7 * (cw + gap)
	strip = Image.new("RGB", (strip_w, 3 * (ch + 36) + gap), (16, 48, 34))
	ds = ImageDraw.Draw(strip)
	for row, (folder, title) in enumerate(
		[
			(REF, "ORIGINAL"),
			(WRONG, "ERRADA (composicao inventada)"),
			(OUT, "CORRIGIDA (layout original)"),
		]
	):
		y0 = row * (ch + 36)
		ds.text((gap, y0 + 6), title, fill=(240, 230, 200), font=font(12, False))
		for i, r in enumerate(range(1, 8)):
			im = Image.open(folder / f"copas_{r}.png").convert("RGB").resize((cw, ch), Image.Resampling.LANCZOS)
			strip.paste(im, (gap + i * (cw + gap), y0 + 28))
	strip.save(SHOT / "copas_numeric_triptych.png", optimize=True)

	## hand / table / mobile
	hand = Image.new("RGB", (720, 360), (14, 64, 38))
	dh = ImageDraw.Draw(hand)
	dh.text((20, 16), "Hand — Copas layout corrigido", fill=(240, 230, 200), font=font(14, False))
	for i, r in enumerate([1, 3, 7]):
		hand.paste(
			Image.open(OUT / f"copas_{r}.png").convert("RGB").resize((150, 230), Image.Resampling.LANCZOS),
			(60 + i * 200, 70),
		)
	hand.save(SHOT / "copas_hand_preview.png", optimize=True)
	hand.save(SHOT_MAIN / "copas_hand_preview.png", optimize=True)

	table = Image.new("RGB", (1180, 360), (14, 64, 38))
	dt = ImageDraw.Draw(table)
	dt.text((20, 14), "Table — Copas 1–7 + figuras", fill=(240, 230, 200), font=font(14, False))
	for i, r in enumerate(ranks):
		table.paste(
			Image.open(OUT / f"copas_{r}.png").convert("RGB").resize((100, 154), Image.Resampling.LANCZOS),
			(30 + i * 114, 60),
		)
	table.save(SHOT / "copas_table_preview.png", optimize=True)
	table.save(SHOT_MAIN / "copas_table_preview.png", optimize=True)

	mob = Image.new("RGB", (390, 844), (12, 52, 32))
	dm = ImageDraw.Draw(mob)
	dm.text((16, 20), "Mobile — Copas corrigido", fill=(240, 230, 200), font=font(14, False))
	pos = [(20, 60), (205, 60), (20, 280), (205, 280), (20, 500), (205, 500)]
	for i, r in enumerate([1, 3, 7, 4, 5, 6]):
		mob.paste(
			Image.open(OUT / f"copas_{r}.png").convert("RGB").resize((160, 246), Image.Resampling.LANCZOS),
			pos[i],
		)
	mob.save(SHOT / "copas_mobile_preview.png", optimize=True)
	mob.save(SHOT_MAIN / "copas_mobile_preview.png", optimize=True)

	## atualiza numeric gallery principal
	ng = Image.new("RGB", (gap + 7 * (cw + gap), ch + 50), (16, 48, 34))
	dn = ImageDraw.Draw(ng)
	dn.text((gap, 8), "Copas numericas 1–7 (layout original)", fill=(240, 230, 200), font=font(13, False))
	for i, r in enumerate(range(1, 8)):
		ng.paste(
			Image.open(OUT / f"copas_{r}.png").convert("RGB").resize((cw, ch), Image.Resampling.LANCZOS),
			(gap + i * (cw + gap), 32),
		)
	ng.save(SHOT_MAIN / "copas_numeric_cards.png", optimize=True)
	ng.save(SHOT / "copas_numeric_cards.png", optimize=True)


def main() -> None:
	ouros_before = sha(OUROS7)
	backup_wrong()
	cup = Image.open(CUP).convert("RGBA")
	pip = cup.copy()
	pip.thumbnail((96, 130), Image.Resampling.LANCZOS)

	for rank in range(1, 8):
		card = build_numeric(rank, cup, pip)
		card.save(OUT / f"copas_{rank}.png", optimize=True)
		print("fixed", rank, "pts", len(LAYOUTS[rank]))

	build_comparisons()
	assert sha(OUROS7) == ouros_before, "Ouros 7 altered"
	print("DONE — Ouros intact", ouros_before[:16])


if __name__ == "__main__":
	main()
