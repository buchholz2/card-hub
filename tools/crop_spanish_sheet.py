"""Recorta automaticamente as 40 cartas da folha-base espanhola.

Usa limiar de luminância + contornos (OpenCV). A folha é só referência
estrutural — os recortes NÃO são arte de jogo.
"""
from __future__ import annotations

from pathlib import Path

import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(r"D:\CardHub\card-hub")
SHEET = ROOT / "references/spanish_deck_sheet/spanish_deck_sheet.png"
OUT = ROOT / "assets/cards/reference_crops"
SHOT = ROOT / "docs/screenshots/alpha/gauderio/redraw_pilot"

# Ordem da folha: linhas = suits; colunas = ranks (sem 8/9)
SUITS = ["ouros", "bastos", "espadas", "copas"]
RANKS = [1, 2, 3, 4, 5, 6, 7, 10, 11, 12]


def detect_rects(rgb: np.ndarray) -> list[tuple[int, int, int, int]]:
	bgr = cv2.cvtColor(rgb, cv2.COLOR_RGB2BGR)
	gray = cv2.cvtColor(bgr, cv2.COLOR_BGR2GRAY)
	_, th = cv2.threshold(gray, 140, 255, cv2.THRESH_BINARY)
	th = cv2.morphologyEx(th, cv2.MORPH_OPEN, np.ones((2, 2), np.uint8))
	cnts, _ = cv2.findContours(th, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
	rects: list[tuple[int, int, int, int]] = []
	for c in cnts:
		x, y, w, h = cv2.boundingRect(c)
		area = w * h
		if area < 500 or area > 15000:
			continue
		ar = h / float(w)
		if ar < 1.1 or ar > 2.5:
			continue
		rects.append((x, y, w, h))
	rects.sort(key=lambda r: (r[1] // 15, r[0]))
	return rects


def crop_all() -> list[str]:
	OUT.mkdir(parents=True, exist_ok=True)
	SHOT.mkdir(parents=True, exist_ok=True)
	im = Image.open(SHEET).convert("RGB")
	rgb = np.array(im)
	rects = detect_rects(rgb)
	if len(rects) != 40:
		raise SystemExit(f"Esperado 40 cartas, detectado {len(rects)}")

	names: list[str] = []
	idx = 0
	for suit in SUITS:
		for rank in RANKS:
			x, y, w, h = rects[idx]
			# margem interna leve para remover residual do feltro
			pad = 1
			box = (x + pad, y + pad, x + w - pad, y + h - pad)
			crop = im.crop(box)
			# upscale para uso de referência / comparação
			crop = crop.resize((140, 210), Image.Resampling.LANCZOS)
			name = f"{suit}_{rank}.png"
			crop.save(OUT / name, optimize=True)
			names.append(name)
			idx += 1

	_write_grid(names)
	print(f"OK: {len(names)} recortes em {OUT}")
	return names


def _write_grid(names: list[str]) -> None:
	cw, ch = 140, 210
	gap = 8
	cols, rows = 10, 4
	grid = Image.new("RGB", (cols * (cw + gap) + gap, rows * (ch + gap) + gap + 28), (18, 48, 28))
	draw = ImageDraw.Draw(grid)
	try:
		font = ImageFont.truetype("segoeui.ttf", 14)
	except OSError:
		font = ImageFont.load_default()
	draw.text((gap, 6), "CardHub — 40 reference crops (estrutura; nao e arte de jogo)", fill=(240, 230, 200), font=font)
	i = 0
	for r in range(rows):
		for c in range(cols):
			im = Image.open(OUT / names[i]).convert("RGB")
			x = gap + c * (cw + gap)
			y = 28 + gap + r * (ch + gap)
			grid.paste(im, (x, y))
			i += 1
	grid.save(SHOT / "crop_grid.png", optimize=True)
	grid.save(OUT / "_crop_grid.png", optimize=True)


if __name__ == "__main__":
	crop_all()
