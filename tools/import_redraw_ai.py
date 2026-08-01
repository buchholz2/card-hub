"""Normaliza arte IA do piloto redraw_ai + gera screenshots de comparação.

Fonte: imagens geradas (IA) em cursor assets ou --src.
Saída: assets/cards/gauderio/redraw_ai/ + docs/screenshots/.../redraw_ai_pilot/
"""
from __future__ import annotations

import shutil
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(r"D:\CardHub\card-hub")
OUT = ROOT / "assets/cards/gauderio/redraw_ai"
REF = ROOT / "assets/cards/reference_crops"
SHOT = ROOT / "docs/screenshots/alpha/gauderio/redraw_ai_pilot"
CURSOR_ASSETS = Path(r"C:\Users\danie\.cursor\projects\d-CardHub-card-hub\assets")

W, H = 280, 430

PILOTS = [
	("espadas_1", "ai_espadas_1.png"),
	("ouros_7", "ai_ouros_7.png"),
	("copas_1", "ai_copas_1.png"),
	("copas_10", "ai_copas_10.png"),
	("espadas_11", "ai_espadas_11.png"),
	("bastos_12", "ai_bastos_12.png"),
]


def font(sz: int):
	for n in ("segoeui.ttf", "arial.ttf"):
		try:
			return ImageFont.truetype(n, sz)
		except OSError:
			pass
	return ImageFont.load_default()


def normalize_card(src: Path, dst: Path) -> None:
	im = Image.open(src).convert("RGB")
	# cover-fit into card aspect then center-crop
	tw, th = W * 2, H * 2  # intermediate quality
	scale = max(tw / im.width, th / im.height)
	nw, nh = int(im.width * scale), int(im.height * scale)
	im = im.resize((nw, nh), Image.Resampling.LANCZOS)
	left = (nw - tw) // 2
	top = (nh - th) // 2
	im = im.crop((left, top, left + tw, top + th))
	im = im.resize((W, H), Image.Resampling.LANCZOS)
	dst.parent.mkdir(parents=True, exist_ok=True)
	im.save(dst, optimize=True)


def build_outputs() -> None:
	OUT.mkdir(parents=True, exist_ok=True)
	SHOT.mkdir(parents=True, exist_ok=True)

	for stem, src_name in PILOTS:
		src = CURSOR_ASSETS / src_name
		if not src.exists():
			raise SystemExit(f"missing AI source: {src}")
		normalize_card(src, OUT / f"{stem}.png")
		print("face", stem)

	back_src = CURSOR_ASSETS / "ai_back.png"
	normalize_card(back_src, OUT / "back.png")
	# alias jogo
	shutil.copyfile(OUT / "bastos_12.png", OUT / "paus_12.png")
	print("back + paus_12 alias")

	_comparison()
	_pilot_grid()
	_hand_preview()
	_table_preview()
	_mobile_preview()
	_back_preview()
	print("screenshots OK ->", SHOT)


def _comparison() -> None:
	cw, ch = 140, 210
	gw, gh = 100, 152
	gap = 14
	header = 40
	rows = len(PILOTS)
	canvas = Image.new("RGB", (gap * 4 + cw * 2 + gw + 40, header + gap + rows * (ch + gap)), (20, 42, 32))
	d = ImageDraw.Draw(canvas)
	f = font(16)
	fs = font(11)
	d.text((gap, 10), "Original (ref)  |  Redesenho IA CardHub  |  Tamanho jogo", fill=(240, 230, 200), font=f)
	for i, (stem, _) in enumerate(PILOTS):
		y = header + gap + i * (ch + gap)
		ref = Image.open(REF / f"{stem}.png").convert("RGB").resize((cw, ch), Image.Resampling.LANCZOS)
		ai = Image.open(OUT / f"{stem}.png").convert("RGB").resize((cw, ch), Image.Resampling.LANCZOS)
		game = Image.open(OUT / f"{stem}.png").convert("RGB").resize((gw, gh), Image.Resampling.LANCZOS)
		canvas.paste(ref, (gap, y))
		canvas.paste(ai, (gap * 2 + cw, y))
		canvas.paste(game, (gap * 3 + cw * 2 + 20, y + (ch - gh) // 2))
		d.text((gap, y + ch - 14), stem, fill=(200, 190, 160), font=fs)
	canvas.save(SHOT / "pilot_comparison.png", optimize=True)


def _pilot_grid() -> None:
	cw, ch = 160, 246
	gap = 12
	cols, rows = 3, 2
	canvas = Image.new("RGB", (gap + cols * (cw + gap), gap + rows * (ch + gap) + 36), (18, 48, 34))
	d = ImageDraw.Draw(canvas)
	d.text((gap, 10), "CardHub redraw_ai — 6 cartas piloto (IA de imagem)", fill=(240, 230, 200), font=font(15))
	for i, (stem, _) in enumerate(PILOTS):
		r, c = divmod(i, cols)
		# fix: 3 cols x 2 rows
		r, c = i // cols, i % cols
		card = Image.open(OUT / f"{stem}.png").convert("RGB").resize((cw, ch), Image.Resampling.LANCZOS)
		canvas.paste(card, (gap + c * (cw + gap), 36 + gap + r * (ch + gap)))
	canvas.save(SHOT / "pilot_grid.png", optimize=True)


def _hand_preview() -> None:
	## 3 cartas = mao real (nao 5/6)
	felt = Image.new("RGB", (720, 360), (16, 70, 40))
	d = ImageDraw.Draw(felt)
	d.text((20, 16), "Preview mao (3 cartas) — mistura piloto + fallback no jogo", fill=(240, 230, 200), font=font(15))
	trio = ["espadas_1", "ouros_7", "copas_10"]
	for i, stem in enumerate(trio):
		card = Image.open(OUT / f"{stem}.png").convert("RGB").resize((150, 230), Image.Resampling.LANCZOS)
		felt.paste(card, (60 + i * 200, 70))
	felt.save(SHOT / "hand_preview.png", optimize=True)


def _table_preview() -> None:
	felt = Image.new("RGB", (1100, 520), (14, 64, 38))
	d = ImageDraw.Draw(felt)
	d.text((24, 16), "Preview mesa — 6 piloto redraw_ai (amostras, nao e mao)", fill=(240, 230, 200), font=font(16))
	for i, (stem, _) in enumerate(PILOTS):
		card = Image.open(OUT / f"{stem}.png").convert("RGB").resize((140, 215), Image.Resampling.LANCZOS)
		felt.paste(card, (40 + i * 175, 70))
	back = Image.open(OUT / "back.png").convert("RGB").resize((140, 215), Image.Resampling.LANCZOS)
	felt.paste(back, (40 + 3 * 175, 300))
	d.text((40, 300 + 220), "verso CH", fill=(210, 200, 170), font=font(12))
	felt.save(SHOT / "table_preview.png", optimize=True)


def _mobile_preview() -> None:
	mob = Image.new("RGB", (390, 844), (12, 52, 32))
	d = ImageDraw.Draw(mob)
	d.text((16, 24), "Mobile preview — redraw_ai", fill=(240, 230, 200), font=font(16))
	d.text((16, 50), "legibilidade das 6 cartas piloto", fill=(200, 190, 160), font=font(12))
	positions = [(28, 90), (210, 90), (28, 340), (210, 340), (28, 590), (210, 590)]
	for i, (stem, _) in enumerate(PILOTS):
		card = Image.open(OUT / f"{stem}.png").convert("RGB").resize((150, 230), Image.Resampling.LANCZOS)
		mob.paste(card, positions[i])
	mob.save(SHOT / "mobile_preview.png", optimize=True)


def _back_preview() -> None:
	canvas = Image.new("RGB", (640, 420), (24, 20, 28))
	d = ImageDraw.Draw(canvas)
	d.text((24, 18), "Verso CardHub (simetrico)", fill=(240, 230, 200), font=font(16))
	back = Image.open(OUT / "back.png").convert("RGB").resize((200, 308), Image.Resampling.LANCZOS)
	canvas.paste(back, (80, 60))
	canvas.paste(back.rotate(180), (360, 60))
	d.text((80, 380), "0 deg", fill=(200, 190, 160), font=font(12))
	d.text((360, 380), "180 deg", fill=(200, 190, 160), font=font(12))
	canvas.save(SHOT / "back_preview.png", optimize=True)


if __name__ == "__main__":
	build_outputs()
