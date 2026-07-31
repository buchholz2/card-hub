"""CardHub pilot_v2 — arte original limpa e detalhada (3 direções).

Sem foto/scan. Supersampling 3x. Figuras com rosto, roupa e ornamentos.
"""
from __future__ import annotations

import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont, ImageFilter

ROOT = Path(r"D:\CardHub\card-hub")
OUT = ROOT / "assets/cards/gauderio/pilot_v2"
SHOT = ROOT / "docs/screenshots/alpha/gauderio/art_rework"

W, H = 280, 430
SS = 3
SW, SH = W * SS, H * SS

PILOTS = [("espadas", 1), ("ouros", 7), ("copas", 10), ("paus", 11), ("espadas", 12)]

STYLES = {
	"a": {
		"paper": (253, 249, 242),
		"paper2": (246, 238, 224),
		"ink": (30, 26, 22),
		"gold": (188, 150, 68),
		"frame": (160, 120, 48),
		"accent": (120, 32, 38),
	},
	"b": {
		"paper": (248, 236, 214),
		"paper2": (238, 222, 196),
		"ink": (36, 24, 18),
		"gold": (198, 158, 70),
		"frame": (88, 48, 28),
		"accent": (104, 28, 38),
	},
	"c": {
		"paper": (255, 255, 255),
		"paper2": (248, 248, 250),
		"ink": (22, 22, 26),
		"gold": (170, 130, 45),
		"frame": (36, 36, 42),
		"accent": (168, 36, 44),
	},
}

SUIT_RGB = {
	"ouros": (205, 155, 42),
	"copas": (178, 42, 50),
	"espadas": (36, 44, 58),
	"paus": (34, 118, 64),
}


def F(sz: int):
	for n in ("segoeuib.ttf", "arialbd.ttf", "segoeui.ttf", "arial.ttf"):
		try:
			return ImageFont.truetype(n, sz * SS)
		except OSError:
			pass
	return ImageFont.load_default()


def lerp(a, b, t):
	return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def paper_bg(style: str) -> Image.Image:
	pal = STYLES[style]
	img = Image.new("RGB", (SW, SH), pal["paper"])
	px = img.load()
	for y in range(SH):
		t = y / max(1, SH - 1)
		c = lerp(pal["paper"], pal["paper2"], t * 0.55)
		for x in range(SW):
			# soft vignette (clean, not noise)
			dx = (x - SW / 2) / (SW / 2)
			dy = (y - SH / 2) / (SH / 2)
			v = min(1.0, (dx * dx + dy * dy) * 0.12)
			px[x, y] = lerp(c, (c[0] - 8, c[1] - 8, c[2] - 6), v)
	return img


def rr(draw, box, r, **kw):
	draw.rounded_rectangle(box, radius=r, **kw)


def frame(draw, style: str, pal: dict, suit_col):
	m = 11 * SS
	if style == "a":
		rr(draw, [m, m, SW - m, SH - m], 16 * SS, outline=pal["gold"], width=max(2, 3 * SS))
		rr(draw, [m + 9 * SS, m + 9 * SS, SW - m - 9 * SS, SH - m - 9 * SS], 12 * SS, outline=pal["frame"], width=max(1, 2 * SS))
		# filigree corners
		for cx, cy in [(m + 26 * SS, m + 26 * SS), (SW - m - 26 * SS, m + 26 * SS), (m + 26 * SS, SH - m - 26 * SS), (SW - m - 26 * SS, SH - m - 26 * SS)]:
			draw.arc([cx - 18 * SS, cy - 18 * SS, cx + 18 * SS, cy + 18 * SS], 0, 360, fill=pal["gold"], width=max(1, SS))
			draw.ellipse([cx - 4 * SS, cy - 4 * SS, cx + 4 * SS, cy + 4 * SS], fill=pal["gold"])
	elif style == "b":
		rr(draw, [m, m, SW - m, SH - m], 14 * SS, outline=pal["frame"], width=max(2, 4 * SS))
		rr(draw, [m + 11 * SS, m + 11 * SS, SW - m - 11 * SS, SH - m - 11 * SS], 10 * SS, outline=pal["gold"], width=max(1, 2 * SS))
		# leather stitches
		for i in range(8):
			t = (i + 0.5) / 8
			x = m + 6 * SS + t * (SW - 2 * m - 12 * SS)
			draw.ellipse([x - 2 * SS, m + 5 * SS, x + 2 * SS, m + 9 * SS], fill=pal["gold"])
			draw.ellipse([x - 2 * SS, SH - m - 9 * SS, x + 2 * SS, SH - m - 5 * SS], fill=pal["gold"])
	else:
		rr(draw, [m, m, SW - m, SH - m], 10 * SS, outline=suit_col, width=max(2, 3 * SS))
		rr(draw, [m + 7 * SS, m + 7 * SS, SW - m - 7 * SS, SH - m - 7 * SS], 8 * SS, outline=pal["ink"], width=max(1, SS))


def coin(draw, cx, cy, r, col, ink, ornate=True):
	draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=col, outline=ink, width=max(1, SS))
	draw.ellipse([cx - r * 0.78, cy - r * 0.78, cx + r * 0.78, cy + r * 0.78], outline=ink, width=max(1, SS))
	if ornate:
		for i in range(16):
			a = math.radians(i * 22.5)
			draw.line(
				[(cx + math.cos(a) * r * 0.2, cy + math.sin(a) * r * 0.2), (cx + math.cos(a) * r * 0.62, cy + math.sin(a) * r * 0.62)],
				fill=ink,
				width=max(1, SS),
			)
		draw.ellipse([cx - r * 0.16, cy - r * 0.16, cx + r * 0.16, cy + r * 0.16], fill=ink)
		# cross in center
		draw.line([(cx - r * 0.1, cy), (cx + r * 0.1, cy)], fill=col, width=max(1, SS))
		draw.line([(cx, cy - r * 0.1), (cx, cy + r * 0.1)], fill=col, width=max(1, SS))


def cup(draw, cx, cy, s, col, ink):
	# lid/rim
	draw.ellipse([cx - s * 0.5, cy - s * 0.62, cx + s * 0.5, cy - s * 0.28], fill=col, outline=ink, width=max(1, SS))
	draw.ellipse([cx - s * 0.42, cy - s * 0.58, cx + s * 0.42, cy - s * 0.38], fill=lerp(col, (255, 220, 120), 0.25), outline=ink, width=max(1, SS))
	# bowl
	draw.polygon(
		[(cx - s * 0.42, cy - s * 0.4), (cx + s * 0.42, cy - s * 0.4), (cx + s * 0.28, cy + s * 0.05), (cx - s * 0.28, cy + s * 0.05)],
		fill=col,
		outline=ink,
	)
	# stem
	draw.rectangle([cx - s * 0.09, cy + s * 0.02, cx + s * 0.09, cy + s * 0.32], fill=col, outline=ink, width=max(1, SS))
	draw.ellipse([cx - s * 0.2, cy + s * 0.18, cx + s * 0.2, cy + s * 0.32], fill=lerp(col, (255, 200, 80), 0.2), outline=ink, width=max(1, SS))
	# foot
	draw.ellipse([cx - s * 0.38, cy + s * 0.3, cx + s * 0.38, cy + s * 0.52], fill=col, outline=ink, width=max(1, SS))
	# curls
	draw.arc([cx - s * 0.55, cy + s * 0.32, cx - s * 0.25, cy + s * 0.55], 200, 40, fill=ink, width=max(1, SS))
	draw.arc([cx + s * 0.25, cy + s * 0.32, cx + s * 0.55, cy + s * 0.55], 140, 340, fill=ink, width=max(1, SS))


def sword(draw, cx, cy, s, col, ink):
	blade = (90, 120, 170) if col[2] > 50 else col
	# blade
	draw.polygon(
		[(cx - s * 0.08, cy + s * 0.35), (cx + s * 0.08, cy + s * 0.35), (cx + s * 0.06, cy - s * 0.55), (cx, cy - s * 0.78), (cx - s * 0.06, cy - s * 0.55)],
		fill=blade,
		outline=ink,
	)
	# fuller line
	draw.line([(cx, cy + s * 0.25), (cx, cy - s * 0.5)], fill=ink, width=max(1, SS))
	# guard
	draw.polygon(
		[(cx - s * 0.32, cy + s * 0.28), (cx + s * 0.32, cy + s * 0.28), (cx + s * 0.28, cy + s * 0.42), (cx - s * 0.28, cy + s * 0.42)],
		fill=(210, 175, 70),
		outline=ink,
	)
	draw.ellipse([cx - s * 0.08, cy + s * 0.32, cx + s * 0.08, cy + s * 0.42], fill=(180, 50, 50), outline=ink, width=max(1, SS))
	# grip
	draw.rectangle([cx - s * 0.07, cy + s * 0.42, cx + s * 0.07, cy + s * 0.62], fill=(160, 50, 50), outline=ink, width=max(1, SS))
	for i in range(3):
		yy = cy + s * (0.46 + i * 0.05)
		draw.line([(cx - s * 0.07, yy), (cx + s * 0.07, yy)], fill=ink, width=max(1, SS))
	# pommel
	draw.ellipse([cx - s * 0.12, cy + s * 0.6, cx + s * 0.12, cy + s * 0.78], fill=(210, 175, 70), outline=ink, width=max(1, SS))


def club(draw, cx, cy, s, col, ink):
	# bulbous top
	draw.ellipse([cx - s * 0.32, cy - s * 0.7, cx + s * 0.32, cy - s * 0.15], fill=col, outline=ink, width=max(1, SS))
	draw.ellipse([cx - s * 0.22, cy - s * 0.55, cx + s * 0.22, cy - s * 0.25], fill=lerp(col, (80, 160, 90), 0.25), outline=ink, width=max(1, SS))
	# knots
	for oy, rr0 in [(-0.35, 0.2), (-0.1, 0.16), (0.15, 0.14)]:
		draw.ellipse([cx - s * rr0, cy + s * oy - s * rr0 * 0.5, cx + s * rr0, cy + s * oy + s * rr0 * 0.5], fill=col, outline=ink, width=max(1, SS))
	# shaft
	draw.rectangle([cx - s * 0.1, cy + s * 0.1, cx + s * 0.1, cy + s * 0.55], fill=col, outline=ink, width=max(1, SS))
	# leaves
	draw.ellipse([cx - s * 0.4, cy - s * 0.45, cx - s * 0.15, cy - s * 0.2], fill=(40, 130, 70), outline=ink, width=max(1, SS))
	draw.ellipse([cx + s * 0.15, cy - s * 0.45, cx + s * 0.4, cy - s * 0.2], fill=(40, 130, 70), outline=ink, width=max(1, SS))
	# base
	draw.ellipse([cx - s * 0.18, cy + s * 0.5, cx + s * 0.18, cy + s * 0.72], fill=(210, 175, 70), outline=ink, width=max(1, SS))


def suit_sym(draw, suit, cx, cy, s, col, ink):
	if suit == "ouros":
		coin(draw, cx, cy, int(s * 0.55), col, ink)
	elif suit == "copas":
		cup(draw, cx, cy, s, col, ink)
	elif suit == "espadas":
		sword(draw, cx, cy, s, col, ink)
	else:
		club(draw, cx, cy, s, col, ink)


def face(draw, cx, cy, r, skin, ink, beard=False):
	draw.ellipse([cx - r, cy - r, cx + r, cy + r], fill=skin, outline=ink, width=max(1, SS))
	# eyes
	ex = r * 0.35
	ey = cy - r * 0.1
	draw.ellipse([cx - ex - r * 0.1, ey - r * 0.08, cx - ex + r * 0.1, ey + r * 0.08], fill=ink)
	draw.ellipse([cx + ex - r * 0.1, ey - r * 0.08, cx + ex + r * 0.1, ey + r * 0.08], fill=ink)
	# nose
	draw.line([(cx, cy - r * 0.05), (cx, cy + r * 0.15)], fill=ink, width=max(1, SS))
	# mouth
	draw.arc([cx - r * 0.25, cy + r * 0.15, cx + r * 0.25, cy + r * 0.4], 20, 160, fill=ink, width=max(1, SS))
	if beard:
		draw.arc([cx - r * 0.55, cy - r * 0.05, cx + r * 0.55, cy + r * 0.85], 10, 170, fill=ink, width=max(2, 2 * SS))


def sota(draw, cx, cy, s, col, ink, style: str):
	skin = (240, 210, 175)
	# cloak back
	draw.polygon([(cx - s * 0.28, cy - s * 0.15), (cx + s * 0.28, cy - s * 0.15), (cx + s * 0.4, cy + s * 0.35), (cx - s * 0.4, cy + s * 0.35)], fill=lerp(col, (20, 20, 20), 0.15), outline=ink)
	# torso
	draw.polygon([(cx - s * 0.2, cy - s * 0.2), (cx + s * 0.2, cy - s * 0.2), (cx + s * 0.26, cy + s * 0.22), (cx - s * 0.26, cy + s * 0.22)], fill=col, outline=ink)
	# collar / gold trim
	draw.polygon([(cx - s * 0.22, cy - s * 0.2), (cx + s * 0.22, cy - s * 0.2), (cx + s * 0.18, cy - s * 0.05), (cx - s * 0.18, cy - s * 0.05)], fill=(210, 175, 70), outline=ink)
	# folds
	draw.line([(cx - s * 0.08, cy - s * 0.05), (cx - s * 0.12, cy + s * 0.2)], fill=ink, width=max(1, SS))
	draw.line([(cx + s * 0.08, cy - s * 0.05), (cx + s * 0.12, cy + s * 0.2)], fill=ink, width=max(1, SS))
	# belt
	draw.rectangle([cx - s * 0.26, cy + s * 0.05, cx + s * 0.26, cy + s * 0.12], fill=(210, 175, 70), outline=ink, width=max(1, SS))
	# legs / hose with hatching
	for sx in (-0.12, 0.04):
		draw.rectangle([cx + s * sx, cy + s * 0.22, cx + s * (sx + 0.1), cy + s * 0.55], fill=(50, 70, 120), outline=ink, width=max(1, SS))
		for i in range(4):
			yy = cy + s * (0.28 + i * 0.06)
			draw.line([(cx + s * sx, yy), (cx + s * (sx + 0.1), yy)], fill=ink, width=max(1, SS))
	# shoes
	draw.ellipse([cx - s * 0.16, cy + s * 0.52, cx - s * 0.02, cy + s * 0.62], fill=ink)
	draw.ellipse([cx + s * 0.02, cy + s * 0.52, cx + s * 0.16, cy + s * 0.62], fill=ink)
	# head
	face(draw, cx, cy - s * 0.38, s * 0.15, skin, ink)
	# hair
	draw.arc([cx - s * 0.18, cy - s * 0.55, cx + s * 0.18, cy - s * 0.28], 200, 340, fill=(60, 90, 150), width=max(2, 3 * SS))
	# hat
	if style == "b":
		draw.ellipse([cx - s * 0.28, cy - s * 0.48, cx + s * 0.28, cy - s * 0.38], fill=col, outline=ink, width=max(1, SS))
		draw.ellipse([cx - s * 0.14, cy - s * 0.58, cx + s * 0.14, cy - s * 0.4], fill=col, outline=ink, width=max(1, SS))
	elif style == "a":
		draw.polygon([(cx - s * 0.2, cy - s * 0.42), (cx + s * 0.2, cy - s * 0.42), (cx + s * 0.14, cy - s * 0.62), (cx - s * 0.14, cy - s * 0.62)], fill=(40, 120, 70), outline=ink)
	else:
		draw.ellipse([cx - s * 0.16, cy - s * 0.55, cx + s * 0.16, cy - s * 0.4], fill=col, outline=ink, width=max(1, SS))
	# arm + suit
	draw.line([(cx + s * 0.18, cy - s * 0.05), (cx + s * 0.42, cy + s * 0.08)], fill=skin, width=max(3, 5 * SS))
	draw.ellipse([cx + s * 0.38, cy + s * 0.02, cx + s * 0.5, cy + s * 0.14], fill=skin, outline=ink, width=max(1, SS))


def cavalo(draw, cx, cy, s, col, ink, style: str):
	skin = (240, 210, 175)
	horse = (70, 95, 140)
	# body
	draw.ellipse([cx - s * 0.42, cy - s * 0.02, cx + s * 0.22, cy + s * 0.38], fill=horse, outline=ink, width=max(1, SS))
	# neck
	draw.polygon([(cx + s * 0.05, cy + s * 0.05), (cx + s * 0.32, cy - s * 0.32), (cx + s * 0.45, cy - s * 0.18), (cx + s * 0.18, cy + s * 0.12)], fill=horse, outline=ink)
	# head
	draw.ellipse([cx + s * 0.35, cy - s * 0.35, cx + s * 0.52, cy - s * 0.15], fill=horse, outline=ink, width=max(1, SS))
	draw.ellipse([cx + s * 0.42, cy - s * 0.28, cx + s * 0.48, cy - s * 0.22], fill=ink)  # eye
	# mane
	for i in range(5):
		a = -0.3 + i * 0.08
		draw.line([(cx + s * 0.12, cy - s * 0.02), (cx + s * (0.25 + a * 0.3), cy - s * (0.35 + i * 0.02))], fill=ink, width=max(1, SS))
	# legs
	for xo, bend in [(-0.3, -0.02), (-0.12, 0.01), (0.02, -0.01), (0.15, 0.02)]:
		draw.line([(cx + s * xo, cy + s * 0.32), (cx + s * (xo + bend), cy + s * 0.58)], fill=ink, width=max(2, 3 * SS))
		draw.ellipse([cx + s * (xo + bend) - 3 * SS, cy + s * 0.55, cx + s * (xo + bend) + 3 * SS, cy + s * 0.62], fill=ink)
	# rider torso
	draw.polygon([(cx - s * 0.2, cy - s * 0.12), (cx + s * 0.1, cy - s * 0.12), (cx + s * 0.08, cy + s * 0.18), (cx - s * 0.22, cy + s * 0.18)], fill=col, outline=ink)
	face(draw, cx - s * 0.05, cy - s * 0.28, s * 0.12, skin, ink)
	if style == "b":
		draw.ellipse([cx - s * 0.22, cy - s * 0.35, cx + s * 0.1, cy - s * 0.28], fill=col, outline=ink, width=max(1, SS))
	elif style == "a":
		draw.polygon([(cx - s * 0.18, cy - s * 0.3), (cx + s * 0.08, cy - s * 0.3), (cx + s * 0.04, cy - s * 0.45), (cx - s * 0.14, cy - s * 0.45)], fill=col, outline=ink)
	# club raised
	draw.line([(cx - s * 0.18, cy - s * 0.05), (cx - s * 0.42, cy - s * 0.4)], fill=col, width=max(3, 4 * SS))
	draw.ellipse([cx - s * 0.5, cy - s * 0.52, cx - s * 0.34, cy - s * 0.36], fill=col, outline=ink, width=max(1, SS))


def rei(draw, cx, cy, s, col, ink, style: str):
	skin = (240, 210, 175)
	# robe
	draw.polygon([(cx - s * 0.28, cy - s * 0.08), (cx + s * 0.28, cy - s * 0.08), (cx + s * 0.4, cy + s * 0.58), (cx - s * 0.4, cy + s * 0.58)], fill=col, outline=ink)
	# inner lining
	draw.polygon([(cx - s * 0.12, cy), (cx + s * 0.12, cy), (cx + s * 0.18, cy + s * 0.55), (cx - s * 0.18, cy + s * 0.55)], fill=lerp(col, (255, 220, 160), 0.35), outline=ink)
	# folds
	draw.line([(cx - s * 0.15, cy + s * 0.05), (cx - s * 0.22, cy + s * 0.5)], fill=ink, width=max(1, SS))
	draw.line([(cx + s * 0.15, cy + s * 0.05), (cx + s * 0.22, cy + s * 0.5)], fill=ink, width=max(1, SS))
	# sash
	draw.rectangle([cx - s * 0.3, cy + s * 0.12, cx + s * 0.3, cy + s * 0.2], fill=(210, 175, 70), outline=ink, width=max(1, SS))
	# head + beard
	face(draw, cx, cy - s * 0.28, s * 0.16, skin, ink, beard=(style != "c"))
	# hair
	draw.arc([cx - s * 0.2, cy - s * 0.45, cx + s * 0.2, cy - s * 0.15], 200, 340, fill=(55, 85, 140), width=max(2, 3 * SS))
	# crown
	pts = [(cx - s * 0.22, cy - s * 0.38), (cx - s * 0.22, cy - s * 0.55), (cx - s * 0.1, cy - s * 0.45), (cx, cy - s * 0.62), (cx + s * 0.1, cy - s * 0.45), (cx + s * 0.22, cy - s * 0.55), (cx + s * 0.22, cy - s * 0.38)]
	draw.polygon(pts, fill=(220, 180, 60), outline=ink)
	draw.ellipse([cx - 4 * SS, cy - s * 0.62, cx + 4 * SS, cy - s * 0.55], fill=(200, 50, 50), outline=ink, width=max(1, SS))
	# scepter
	draw.line([(cx + s * 0.25, cy), (cx + s * 0.4, cy - s * 0.45)], fill=ink, width=max(2, 3 * SS))
	draw.ellipse([cx + s * 0.34, cy - s * 0.55, cx + s * 0.48, cy - s * 0.4], fill=(220, 180, 60), outline=ink, width=max(1, SS))


def pips(n):
	return {
		1: [(0, 0)],
		7: [(-0.38, -0.58), (0.38, -0.58), (-0.38, -0.08), (0.38, -0.08), (0, 0.22), (-0.38, 0.58), (0.38, 0.58)],
	}.get(n, [(0, 0)])


def put_br(base: Image.Image, rank: int, suit: str, col, ink):
	layer = Image.new("RGBA", (80 * SS, 100 * SS), (0, 0, 0, 0))
	d = ImageDraw.Draw(layer)
	d.text((6 * SS, 2 * SS), str(rank), font=F(32), fill=col)
	suit_sym(d, suit, 30 * SS, 58 * SS, 22 * SS, col, ink)
	base.alpha_composite(layer.rotate(180), dest=(SW - 88 * SS, SH - 108 * SS))


def render_face(style: str, suit: str, rank: int) -> Image.Image:
	pal = STYLES[style]
	img = paper_bg(style).convert("RGBA")
	draw = ImageDraw.Draw(img)
	col = SUIT_RGB[suit]
	ink = pal["ink"]
	frame(draw, style, pal, col)

	draw.text((16 * SS, 10 * SS), str(rank), font=F(34), fill=col)
	suit_sym(draw, suit, 34 * SS, 68 * SS, 20 * SS, col, ink)

	cx, cy = SW // 2, int(SH * 0.52)
	if rank == 1:
		draw.ellipse([cx - 105 * SS, cy - 105 * SS, cx + 105 * SS, cy + 105 * SS], outline=pal["gold"], width=max(2, 2 * SS))
		draw.ellipse([cx - 95 * SS, cy - 95 * SS, cx + 95 * SS, cy + 95 * SS], outline=lerp(pal["gold"], ink, 0.3), width=max(1, SS))
		suit_sym(draw, suit, cx, cy, 130 * SS, col, ink)
	elif rank == 7:
		for nx, ny in pips(7):
			suit_sym(draw, suit, cx + nx * 100 * SS, cy + ny * 115 * SS, 40 * SS, col, ink)
	elif rank == 10:
		sota(draw, cx - 8 * SS, cy, 155 * SS, col, ink, style)
		suit_sym(draw, suit, cx + 78 * SS, cy + 25 * SS, 32 * SS, col, ink)
		if style != "c":
			tb = draw.textbbox((0, 0), "SOTA", font=F(15))
			draw.text(((SW - (tb[2] - tb[0])) / 2, SH - 52 * SS), "SOTA", font=F(15), fill=col)
	elif rank == 11:
		cavalo(draw, cx, cy, 155 * SS, col, ink, style)
		suit_sym(draw, suit, cx - 78 * SS, cy - 78 * SS, 28 * SS, col, ink)
		if style != "c":
			tb = draw.textbbox((0, 0), "CAVALO", font=F(15))
			draw.text(((SW - (tb[2] - tb[0])) / 2, SH - 52 * SS), "CAVALO", font=F(15), fill=col)
	else:
		rei(draw, cx, cy, 155 * SS, col, ink, style)
		suit_sym(draw, suit, cx + 82 * SS, cy - 85 * SS, 28 * SS, col, ink)
		if style != "c":
			tb = draw.textbbox((0, 0), "REI", font=F(15))
			draw.text(((SW - (tb[2] - tb[0])) / 2, SH - 52 * SS), "REI", font=F(15), fill=col)

	put_br(img, rank, suit, col, ink)
	out = img.convert("RGB").resize((W, H), Image.Resampling.LANCZOS)
	return out.filter(ImageFilter.UnsharpMask(radius=1.0, percent=60, threshold=2))


def render_back(style: str) -> Image.Image:
	pal = STYLES[style]
	base = pal["accent"]
	img = Image.new("RGB", (SW, SH), base)
	draw = ImageDraw.Draw(img)
	gold, cream = pal["gold"], (245, 232, 210)
	m = 14 * SS
	rr(draw, [m, m, SW - m, SH - m], 14 * SS, outline=gold, width=max(2, 4 * SS))
	rr(draw, [m + 12 * SS, m + 12 * SS, SW - m - 12 * SS, SH - m - 12 * SS], 10 * SS, outline=cream, width=max(1, 2 * SS))
	cx, cy = SW // 2, SH // 2
	if style == "a":
		step = 18 * SS
		for y in range(-SH, SH * 2, step):
			draw.line([(0, y), (SW, y + SW)], fill=lerp(base, (140, 50, 58), 0.35), width=SS)
			draw.line([(0, y), (SW, y - SW)], fill=lerp(base, (140, 50, 58), 0.35), width=SS)
	elif style == "b":
		for i in range(5):
			ins = 36 * SS + i * 16 * SS
			rr(draw, [ins, ins, SW - ins, SH - ins], 12 * SS, outline=gold if i % 2 == 0 else cream, width=max(1, 2 * SS))
	else:
		for ang in range(0, 360, 12):
			rad = math.radians(ang)
			draw.line([(cx, cy), (cx + math.cos(rad) * 130 * SS, cy + math.sin(rad) * 130 * SS)], fill=lerp(base, (150, 55, 60), 0.4), width=SS)
	d = 52 * SS
	draw.polygon([(cx, cy - d), (cx + d, cy), (cx, cy + d), (cx - d, cy)], fill=(55, 14, 20), outline=gold)
	draw.polygon([(cx, cy - d + 10 * SS), (cx + d - 10 * SS, cy), (cx, cy + d - 10 * SS), (cx - d + 10 * SS, cy)], outline=cream)
	tb = draw.textbbox((0, 0), "CH", font=F(26))
	tw, th = tb[2] - tb[0], tb[3] - tb[1]
	draw.text((cx - tw / 2, cy - th / 2 - 2 * SS), "CH", font=F(26), fill=cream)
	return img.resize((W, H), Image.Resampling.LANCZOS)


def main():
	SHOT.mkdir(parents=True, exist_ok=True)
	strips = []
	for style in "abc":
		d = OUT / style
		d.mkdir(parents=True, exist_ok=True)
		row = []
		for suit, rank in PILOTS:
			im = render_face(style, suit, rank)
			im.save(d / f"{suit}_{rank}.png", optimize=True)
			row.append(im)
			print(style, suit, rank)
		bk = render_back(style)
		bk.save(d / "back.png", optimize=True)
		row.append(bk)
		gap = 10
		strip = Image.new("RGB", (W * len(row) + gap * (len(row) + 1), H + 24), (14, 48, 34))
		for i, im in enumerate(row):
			strip.paste(im, (gap + i * (W + gap), 12))
		strips.append(strip)
		strip.save(SHOT / f"option_{style}.png")

	gw = max(s.size[0] for s in strips)
	gh = sum(s.size[1] for s in strips) + 20
	grid = Image.new("RGB", (gw, gh), (14, 48, 34))
	y = 8
	for s in strips:
		grid.paste(s, (8, y))
		y += s.size[1] + 6
	grid.save(SHOT / "comparison_grid.png")
	backs = Image.new("RGB", (W * 3 + 40, H + 20), (14, 48, 34))
	for i, st in enumerate("abc"):
		backs.paste(Image.open(OUT / st / "back.png"), (10 + i * (W + 10), 10))
	backs.save(SHOT / "backs.png")
	print("done")


if __name__ == "__main__":
	main()
