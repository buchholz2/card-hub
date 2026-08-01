"""Monta naipe de Espadas: 1 IA (ás especial); 2–7 layout original + espada master; 10–12 IA."""
from __future__ import annotations

import hashlib
import shutil
from pathlib import Path

import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(r"D:\CardHub\card-hub")
OUT = ROOT / "assets/cards/gauderio/final/espadas"
SOURCE = OUT / "source"
SHOT = ROOT / "docs/screenshots/alpha/gauderio/final_deck/espadas"
CURSOR = Path(r"C:\Users\danie\.cursor\projects\d-CardHub-card-hub\assets")
REF = ROOT / "assets/cards/reference_crops"
OUROS7 = ROOT / "assets/cards/gauderio/final/ouros/ouros_7.png"
COPAS3 = ROOT / "assets/cards/gauderio/final/copas/copas_3.png"

W, H = 280, 430
PAPER = (252, 246, 232)
INK = (40, 85, 150)  ## azul do piloto Espadas aprovado
FRAME_OUTER = (72, 48, 28)
FRAME_INNER = (196, 152, 58)

## (nx, ny, rot_deg) — rot 0 = ponta para CIMA (punho embaixo), baseado nas reference_crops
LAYOUTS: dict[int, list[tuple[float, float, float]]] = {
	2: [
		(0.32, 0.50, 180),  ## esquerda: punho no topo
		(0.68, 0.50, 0),  ## direita: ponta para cima
	],
	3: [
		(0.26, 0.52, 0),
		(0.50, 0.48, 180),
		(0.74, 0.52, 0),
	],
	4: [
		(0.30, 0.28, -135),  ## TL → centro
		(0.70, 0.28, 135),  ## TR → centro
		(0.30, 0.72, -45),  ## BL → centro
		(0.70, 0.72, 45),  ## BR → centro
	],
	5: [
		(0.22, 0.25, 180),
		(0.78, 0.25, 180),
		(0.50, 0.50, -90),  ## horizontal, ponta à direita
		(0.22, 0.75, 0),
		(0.78, 0.75, 0),
	],
	6: [
		(0.22, 0.26, 180),
		(0.50, 0.26, 180),
		(0.78, 0.26, 180),
		(0.22, 0.74, 0),
		(0.50, 0.74, 0),
		(0.78, 0.74, 0),
	],
	7: [
		(0.22, 0.24, 180),
		(0.50, 0.24, 180),
		(0.78, 0.24, 180),
		(0.50, 0.50, 90),  ## horizontal, ponta à esquerda
		(0.22, 0.76, 0),
		(0.50, 0.76, 0),
		(0.78, 0.76, 0),
	],
}

MAX_H = {2: 280, 3: 270, 4: 150, 5: 145, 6: 145, 7: 140}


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


def extract_sword_master(src: Path) -> Image.Image:
	im = cv2.imread(str(src), cv2.IMREAD_UNCHANGED)
	if im is None:
		raise SystemExit(f"missing sword {src}")
	if im.shape[2] == 4:
		rgb = cv2.cvtColor(im, cv2.COLOR_BGRA2RGBA)
		pil = Image.fromarray(rgb)
	else:
		rgb = cv2.cvtColor(im, cv2.COLOR_BGR2RGB)
		## remove fundo branco/creme
		paper = (
			(rgb[:, :, 0] > 245)
			& (rgb[:, :, 1] > 245)
			& (rgb[:, :, 2] > 245)
		) | (
			(np.abs(rgb[:, :, 0].astype(int) - 252) < 18)
			& (np.abs(rgb[:, :, 1].astype(int) - 246) < 18)
			& (np.abs(rgb[:, :, 2].astype(int) - 232) < 18)
		)
		alpha = (~paper).astype(np.uint8) * 255
		## limpa bordas frouxas
		alpha = cv2.morphologyEx(alpha, cv2.MORPH_OPEN, np.ones((3, 3), np.uint8), iterations=1)
		alpha = cv2.GaussianBlur(alpha, (3, 3), 0)
		rgba = np.dstack([rgb, alpha])
		pil = Image.fromarray(rgba)
	## crop bbox
	a = np.array(pil)
	ys, xs = np.where(a[:, :, 3] > 40)
	if len(xs) < 50:
		raise SystemExit("sword mask empty")
	pad = 4
	x0, x1 = max(0, xs.min() - pad), min(a.shape[1], xs.max() + pad + 1)
	y0, y1 = max(0, ys.min() - pad), min(a.shape[0], ys.max() + pad + 1)
	out = pil.crop((x0, y0, x1, y1))
	SOURCE.mkdir(parents=True, exist_ok=True)
	out.save(SOURCE / "sword_master.png")
	pip = out.copy()
	pip.thumbnail((28, 90), Image.Resampling.LANCZOS)
	pip.save(SOURCE / "sword_pip.png")
	print("sword", out.size)
	return out


def paste_sword(
	base: Image.Image,
	sword: Image.Image,
	cx: int,
	cy: int,
	max_h: int,
	rot: float,
) -> None:
	s = sword.copy()
	## tip UP — escala pela altura alvo
	s.thumbnail((int(max_h * 0.45), max_h), Image.Resampling.LANCZOS)
	if abs(rot) > 0.01:
		s = s.rotate(rot, expand=True, resample=Image.Resampling.BICUBIC)
	base.paste(s, (cx - s.width // 2, cy - s.height // 2), s)


def draw_indices(img: Image.Image, rank: int, pip: Image.Image) -> None:
	## Só o número nos cantos (sem pipzinho de naipe).
	_ = pip
	d = ImageDraw.Draw(img)
	label = str(rank)
	f = font(42 if rank < 10 else 34)
	d.text((18, 12), label, fill=INK, font=f)
	corner = Image.new("RGBA", (70, 100), (0, 0, 0, 0))
	cd = ImageDraw.Draw(corner)
	cd.text((8, 4), label, fill=INK + (255,), font=f)
	corner = corner.rotate(180, expand=False)
	img.paste(corner, (W - 78, H - 105), corner)


def build_numeric(rank: int, sword: Image.Image, pip: Image.Image) -> Image.Image:
	img = blank_card()
	draw_indices(img, rank, pip)
	mh = MAX_H[rank]
	for nx, ny, rot in LAYOUTS[rank]:
		paste_sword(img, sword, int(nx * W), int(ny * H), mh, rot)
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
		return Image.open(OUT / f"espadas_{r}.png").convert("RGB")

	cw, ch = 140, 215
	gap = 10
	grid = Image.new("RGB", (gap + 5 * (cw + gap), gap + 2 * (ch + gap) + 36), (16, 48, 34))
	d = ImageDraw.Draw(grid)
	d.text((gap, 10), "CardHub — Naipe de Espadas completo (final)", fill=(240, 230, 200), font=font(14, False))
	for i, r in enumerate(ranks):
		row, col = divmod(i, 5)
		grid.paste(
			load(r).resize((cw, ch), Image.Resampling.LANCZOS),
			(gap + col * (cw + gap), 36 + gap + row * (ch + gap)),
		)
	grid.save(SHOT / "espadas_full_grid.png", optimize=True)

	ng = Image.new("RGB", (gap + 7 * (cw + gap), ch + 50), (16, 48, 34))
	dn = ImageDraw.Draw(ng)
	dn.text((gap, 8), "Espadas numericas 1–7 (layout original)", fill=(240, 230, 200), font=font(13, False))
	for i, r in enumerate(range(1, 8)):
		ng.paste(load(r).resize((cw, ch), Image.Resampling.LANCZOS), (gap + i * (cw + gap), 32))
	ng.save(SHOT / "espadas_numeric_cards.png", optimize=True)

	fw, fh = 200, 308
	fig = Image.new("RGB", (gap + 3 * (fw + gap), fh + 50), (16, 48, 34))
	df = ImageDraw.Draw(fig)
	df.text((gap, 8), "Sota / Cavalo / Rei de Espadas", fill=(240, 230, 200), font=font(14, False))
	for i, r in enumerate([10, 11, 12]):
		fig.paste(load(r).resize((fw, fh), Image.Resampling.LANCZOS), (gap + i * (fw + gap), 32))
	fig.save(SHOT / "espadas_figures.png", optimize=True)

	hand = Image.new("RGB", (720, 360), (14, 64, 38))
	dh = ImageDraw.Draw(hand)
	dh.text((20, 16), "Hand preview — Espadas", fill=(240, 230, 200), font=font(14, False))
	for i, r in enumerate([1, 3, 7]):
		hand.paste(load(r).resize((150, 230), Image.Resampling.LANCZOS), (60 + i * 200, 70))
	hand.save(SHOT / "espadas_hand_preview.png", optimize=True)

	table = Image.new("RGB", (1180, 360), (14, 64, 38))
	dt = ImageDraw.Draw(table)
	dt.text((20, 14), "Table preview — 10 Espadas", fill=(240, 230, 200), font=font(14, False))
	for i, r in enumerate(ranks):
		table.paste(load(r).resize((100, 154), Image.Resampling.LANCZOS), (30 + i * 114, 60))
	table.save(SHOT / "espadas_table_preview.png", optimize=True)

	mob = Image.new("RGB", (390, 844), (12, 52, 32))
	dm = ImageDraw.Draw(mob)
	dm.text((16, 20), "Mobile — Espadas", fill=(240, 230, 200), font=font(14, False))
	pos = [(20, 60), (205, 60), (20, 280), (205, 280), (20, 500), (205, 500)]
	for i, r in enumerate([1, 2, 7, 10, 11, 12]):
		mob.paste(load(r).resize((160, 246), Image.Resampling.LANCZOS), pos[i])
	mob.save(SHOT / "espadas_mobile_preview.png", optimize=True)

	## comparação original × final (1–7)
	qc = Image.new("RGB", (gap + 7 * (cw + gap), 2 * (ch + 36) + gap), (20, 40, 30))
	dq = ImageDraw.Draw(qc)
	dq.text((gap, 6), "ORIGINAL", fill=(240, 230, 200), font=font(12, False))
	dq.text((gap, ch + 42), "FINAL (mesmo layout)", fill=(240, 230, 200), font=font(12, False))
	for i, r in enumerate(range(1, 8)):
		qc.paste(
			Image.open(REF / f"espadas_{r}.png").convert("RGB").resize((cw, ch), Image.Resampling.LANCZOS),
			(gap + i * (cw + gap), 28),
		)
		qc.paste(load(r).resize((cw, ch), Image.Resampling.LANCZOS), (gap + i * (cw + gap), ch + 64))
	qc.save(SHOT / "espadas_quality_comparison.png", optimize=True)


def main() -> None:
	OUT.mkdir(parents=True, exist_ok=True)
	SOURCE.mkdir(parents=True, exist_ok=True)
	ouros_h = sha(OUROS7)
	copas_h = sha(COPAS3)

	sword_src = CURSOR / "sword_master_ai.png"
	shutil.copyfile(sword_src, SOURCE / "sword_master_ai.png")
	sword = extract_sword_master(sword_src)
	pip = Image.open(SOURCE / "sword_pip.png").convert("RGBA")

	## Ás: composição especial (IA alinhada ao original)
	ace_src = CURSOR / "ai_espadas_1.png"
	shutil.copyfile(ace_src, SOURCE / "ai_espadas_1.png")
	normalize_ai(ace_src, OUT / "espadas_1.png")
	print("ace 1")

	for rank in range(2, 8):
		card = build_numeric(rank, sword, pip)
		card.save(OUT / f"espadas_{rank}.png", optimize=True)
		print("numeric", rank)

	for rank, name in [(10, "ai_espadas_10.png"), (11, "ai_espadas_11.png"), (12, "ai_espadas_12.png")]:
		src = CURSOR / name
		if not src.exists():
			raise SystemExit(f"missing {src}")
		shutil.copyfile(src, SOURCE / name)
		normalize_ai(src, OUT / f"espadas_{rank}.png")
		print("figure", rank)

	build_gallery()
	assert sha(OUROS7) == ouros_h, "Ouros altered"
	assert sha(COPAS3) == copas_h, "Copas altered"
	print("DONE — Ouros/Copas intact")


if __name__ == "__main__":
	main()
