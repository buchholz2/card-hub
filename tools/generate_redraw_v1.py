"""CardHub redraw_v1 — 6 cartas piloto em cartoon ilustrado original.

Referência estrutural: baralho espanhol (composicao/identidade).
NAO copia a arte da folha — redesenho vetorial/flat proprio do CardHub.
"""
from __future__ import annotations

import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont, ImageFilter

ROOT = Path(r"D:\CardHub\card-hub")
OUT = ROOT / "assets/cards/gauderio/redraw_v1"
REF = ROOT / "assets/cards/reference_crops"
SHOT = ROOT / "docs/screenshots/alpha/gauderio/redraw_pilot"

W, H = 280, 430
SS = 3
SW, SH = W * SS, H * SS

PAPER = (252, 246, 232)
PAPER2 = (245, 236, 216)
INK = (42, 32, 24)
GOLD = (196, 152, 58)
FRAME = (56, 40, 28)

SUIT = {
	"ouros": (214, 158, 36),
	"copas": (196, 48, 58),
	"espadas": (48, 72, 120),
	"bastos": (46, 128, 62),
	"paus": (46, 128, 62),
}

PILOTS = [
	("espadas", 1),
	("ouros", 7),
	("copas", 1),
	("copas", 10),
	("espadas", 11),
	("bastos", 12),
]


def font(sz: int, bold: bool = True):
	names = (
		("segoeuib.ttf", "arialbd.ttf") if bold else ("segoeui.ttf", "arial.ttf")
	)
	for n in names:
		try:
			return ImageFont.truetype(n, sz * SS)
		except OSError:
			pass
	return ImageFont.load_default()


def lerp(a, b, t):
	return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(len(a)))


def base_card(suit: str) -> tuple[Image.Image, ImageDraw.ImageDraw]:
	img = Image.new("RGB", (SW, SH), PAPER)
	px = img.load()
	for y in range(SH):
		t = y / max(1, SH - 1)
		c = lerp(PAPER, PAPER2, t * 0.45)
		for x in range(SW):
			px[x, y] = c
	d = ImageDraw.Draw(img)
	m = 10 * SS
	# moldura dupla elegante (unica para todas)
	d.rounded_rectangle([m, m, SW - m, SH - m], radius=14 * SS, outline=FRAME, width=5 * SS)
	d.rounded_rectangle(
		[m + 8 * SS, m + 8 * SS, SW - m - 8 * SS, SH - m - 8 * SS],
		radius=10 * SS,
		outline=GOLD,
		width=3 * SS,
	)
	accent = SUIT[suit]
	d.rounded_rectangle(
		[m + 16 * SS, m + 16 * SS, SW - m - 16 * SS, SH - m - 16 * SS],
		radius=8 * SS,
		outline=lerp(accent, FRAME, 0.35),
		width=2 * SS,
	)
	return img, d


def draw_corners(img: Image.Image, d: ImageDraw.ImageDraw, rank: int, suit: str) -> None:
	col = SUIT[suit]
	label = str(rank)
	f = font(34)
	d.text((28 * SS, 24 * SS), label, fill=col, font=f)
	_mini_suit(d, 34 * SS, 72 * SS, 16 * SS, suit)
	corner = Image.new("RGBA", (90 * SS, 110 * SS), (0, 0, 0, 0))
	cd = ImageDraw.Draw(corner)
	cd.text((10 * SS, 8 * SS), label, fill=col + (255,), font=f)
	_mini_suit(cd, 22 * SS, 58 * SS, 16 * SS, suit)
	corner = corner.rotate(180, expand=False)
	img.paste(corner, (SW - 100 * SS, SH - 120 * SS), corner)


def _mini_suit(d, cx, cy, r, suit):
	col = SUIT[suit]
	if suit == "ouros":
		d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=col, outline=INK, width=max(1, SS))
		d.ellipse([cx - r * 0.35, cy - r * 0.35, cx + r * 0.35, cy + r * 0.35], fill=PAPER)
	elif suit == "copas":
		# calice simples
		d.polygon(
			[
				(cx - r * 0.7, cy - r * 0.2),
				(cx + r * 0.7, cy - r * 0.2),
				(cx + r * 0.35, cy + r * 0.55),
				(cx - r * 0.35, cy + r * 0.55),
			],
			fill=col,
			outline=INK,
		)
		d.rectangle([cx - r * 0.12, cy + r * 0.55, cx + r * 0.12, cy + r * 0.95], fill=col)
		d.rectangle([cx - r * 0.45, cy + r * 0.9, cx + r * 0.45, cy + r * 1.05], fill=col)
	elif suit == "espadas":
		d.polygon(
			[(cx, cy - r), (cx + r * 0.35, cy), (cx, cy + r * 0.35), (cx - r * 0.35, cy)],
			fill=col,
			outline=INK,
		)
		d.rectangle([cx - r * 0.12, cy + r * 0.2, cx + r * 0.12, cy + r], fill=col)
	else:  # bastos/paus
		d.rectangle([cx - r * 0.18, cy - r, cx + r * 0.18, cy + r * 0.7], fill=col, outline=INK)
		d.ellipse([cx - r * 0.45, cy - r * 1.05, cx + r * 0.45, cy - r * 0.55], fill=lerp(col, (180, 120, 40), 0.4))
		d.ellipse([cx - r * 0.45, cy + r * 0.45, cx + r * 0.45, cy + r * 0.95], fill=lerp(col, (180, 120, 40), 0.4))


def draw_coin(d, cx, cy, r):
	gold = SUIT["ouros"]
	d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=gold, outline=INK, width=2 * SS)
	d.ellipse(
		[cx - r * 0.72, cy - r * 0.72, cx + r * 0.72, cy + r * 0.72],
		outline=lerp(gold, (255, 230, 140), 0.5),
		width=2 * SS,
	)
	# perfil estilizado (silhueta simples — nao copia Fournier)
	d.ellipse([cx - r * 0.28, cy - r * 0.35, cx + r * 0.22, cy + r * 0.25], fill=PAPER)
	d.polygon(
		[
			(cx - r * 0.05, cy - r * 0.1),
			(cx + r * 0.45, cy - r * 0.05),
			(cx + r * 0.2, cy + r * 0.15),
		],
		fill=PAPER,
	)


def draw_cup(d, cx, cy, s, big=False):
	col = SUIT["copas"]
	rim = s * (1.15 if big else 1.0)
	d.ellipse([cx - rim, cy - s * 0.55, cx + rim, cy - s * 0.15], fill=lerp(col, GOLD, 0.55), outline=INK, width=2 * SS)
	d.polygon(
		[
			(cx - rim * 0.85, cy - s * 0.25),
			(cx + rim * 0.85, cy - s * 0.25),
			(cx + rim * 0.4, cy + s * 0.45),
			(cx - rim * 0.4, cy + s * 0.45),
		],
		fill=GOLD,
		outline=INK,
	)
	# joia
	d.ellipse([cx - s * 0.18, cy - s * 0.05, cx + s * 0.18, cy + s * 0.25], fill=SUIT["copas"])
	d.rectangle([cx - s * 0.12, cy + s * 0.45, cx + s * 0.12, cy + s * 0.85], fill=lerp(GOLD, INK, 0.15))
	d.rounded_rectangle(
		[cx - s * 0.55, cy + s * 0.82, cx + s * 0.55, cy + s * 1.05],
		radius=4 * SS,
		fill=GOLD,
		outline=INK,
	)
	if big:
		# tampa
		d.ellipse([cx - rim * 0.7, cy - s * 0.95, cx + rim * 0.7, cy - s * 0.55], fill=GOLD, outline=INK, width=2 * SS)
		d.ellipse([cx - s * 0.15, cy - s * 1.15, cx + s * 0.15, cy - s * 0.9], fill=SUIT["copas"], outline=INK)


def draw_sword(d, cx, cy, s, ornate=False):
	blade = SUIT["espadas"]
	# lamina
	d.polygon(
		[
			(cx, cy - s * 1.35),
			(cx + s * 0.22, cy - s * 0.2),
			(cx + s * 0.12, cy + s * 0.55),
			(cx - s * 0.12, cy + s * 0.55),
			(cx - s * 0.22, cy - s * 0.2),
		],
		fill=lerp(blade, (180, 200, 230), 0.35),
		outline=INK,
	)
	# guarda
	d.rectangle([cx - s * 0.55, cy + s * 0.45, cx + s * 0.55, cy + s * 0.62], fill=GOLD, outline=INK)
	# cabo
	d.rectangle([cx - s * 0.12, cy + s * 0.62, cx + s * 0.12, cy + s * 1.05], fill=SUIT["copas"])
	d.ellipse([cx - s * 0.22, cy + s * 1.0, cx + s * 0.22, cy + s * 1.28], fill=GOLD, outline=INK)
	if ornate:
		# fita estilizada (nao copia o lacinho Fournier)
		for i, col in enumerate([(220, 50, 60), (50, 90, 180), (220, 50, 60)]):
			yy = cy - s * 0.35 + i * s * 0.22
			d.arc([cx - s * 0.7, yy - s * 0.25, cx + s * 0.7, yy + s * 0.45], 200, 340, fill=col, width=5 * SS)


def draw_club(d, cx, cy, s):
	wood = SUIT["bastos"]
	knob = (210, 140, 50)
	d.rectangle([cx - s * 0.16, cy - s * 0.9, cx + s * 0.16, cy + s * 0.95], fill=wood, outline=INK, width=2 * SS)
	for yy in (-0.95, -0.25, 0.45, 1.0):
		d.ellipse(
			[cx - s * 0.38, cy + s * yy - s * 0.28, cx + s * 0.38, cy + s * yy + s * 0.28],
			fill=knob,
			outline=INK,
			width=2 * SS,
		)
	# nó
	d.ellipse([cx - s * 0.1, cy - s * 0.05, cx + s * 0.1, cy + s * 0.15], fill=lerp(wood, INK, 0.25))


def figure_body(d, cx, cy, s, tunic, pants, skin=(245, 208, 175), cape=None):
	"""Proporcao unica Sota/Rei — cartoon preenchido, mesmo traco."""
	outline = max(2, 3 * SS)
	# capa opcional atras
	if cape is not None:
		d.polygon(
			[
				(cx - s * 0.55, cy - s * 0.5),
				(cx + s * 0.55, cy - s * 0.5),
				(cx + s * 0.95, cy + s * 0.7),
				(cx - s * 0.95, cy + s * 0.7),
			],
			fill=cape,
			outline=INK,
		)
	# pernas (atras do torso visualmente sob)
	d.rounded_rectangle(
		[cx - s * 0.34, cy + s * 0.25, cx - s * 0.06, cy + s * 0.95],
		radius=6 * SS,
		fill=pants,
		outline=INK,
		width=outline,
	)
	d.rounded_rectangle(
		[cx + s * 0.06, cy + s * 0.25, cx + s * 0.34, cy + s * 0.95],
		radius=6 * SS,
		fill=pants,
		outline=INK,
		width=outline,
	)
	# botas
	d.rounded_rectangle(
		[cx - s * 0.4, cy + s * 0.88, cx - s * 0.02, cy + s * 1.12],
		radius=5 * SS,
		fill=INK,
	)
	d.rounded_rectangle(
		[cx + s * 0.02, cy + s * 0.88, cx + s * 0.4, cy + s * 1.12],
		radius=5 * SS,
		fill=INK,
	)
	# bracos (preenchidos)
	_arm(d, cx - s * 0.38, cy - s * 0.25, cx - s * 0.9, cy + s * 0.2, skin, outline)
	_arm(d, cx + s * 0.38, cy - s * 0.25, cx + s * 0.9, cy + s * 0.05, skin, outline)
	# torso
	d.rounded_rectangle(
		[cx - s * 0.45, cy - s * 0.55, cx + s * 0.45, cy + s * 0.35],
		radius=12 * SS,
		fill=tunic,
		outline=INK,
		width=outline,
	)
	# gola
	d.ellipse([cx - s * 0.2, cy - s * 0.6, cx + s * 0.2, cy - s * 0.35], fill=lerp(tunic, PAPER, 0.25), outline=INK)
	# cabeca
	d.ellipse(
		[cx - s * 0.32, cy - s * 1.2, cx + s * 0.32, cy - s * 0.58],
		fill=skin,
		outline=INK,
		width=outline,
	)
	# cabelo cartoon em bloco
	d.pieslice(
		[cx - s * 0.34, cy - s * 1.28, cx + s * 0.34, cy - s * 0.75],
		200,
		340,
		fill=(48, 36, 28),
		outline=INK,
	)
	# olhos + blush + sorriso (mesmo em todas)
	d.ellipse([cx - s * 0.14, cy - s * 0.95, cx - s * 0.04, cy - s * 0.84], fill=INK)
	d.ellipse([cx + s * 0.04, cy - s * 0.95, cx + s * 0.14, cy - s * 0.84], fill=INK)
	d.ellipse([cx - s * 0.2, cy - s * 0.82, cx - s * 0.1, cy - s * 0.74], fill=(235, 140, 140))
	d.ellipse([cx + s * 0.1, cy - s * 0.82, cx + s * 0.2, cy - s * 0.74], fill=(235, 140, 140))
	d.arc([cx - s * 0.12, cy - s * 0.82, cx + s * 0.12, cy - s * 0.62], 15, 165, fill=INK, width=max(2, 2 * SS))


def _arm(d, x0, y0, x1, y1, skin, outline):
	# braco grosso como elipse alongada aproximada por linha larga + mao
	d.line([(x0, y0), (x1, y1)], fill=skin, width=11 * SS)
	d.line([(x0, y0), (x1, y1)], fill=INK, width=outline)  # leve contorno (fica por baixo se redraw)
	d.line([(x0, y0), (x1, y1)], fill=skin, width=9 * SS)
	d.ellipse([x1 - 7 * SS, y1 - 7 * SS, x1 + 7 * SS, y1 + 7 * SS], fill=skin, outline=INK, width=outline)


def draw_sota(d, cx, cy, s, prop_suit: str):
	figure_body(d, cx, cy, s, tunic=(42, 150, 96), pants=(214, 122, 48))
	if prop_suit == "copas":
		draw_cup(d, cx + s * 1.05, cy - s * 0.05, s * 0.38)
	elif prop_suit == "espadas":
		draw_sword(d, cx + s * 1.05, cy - s * 0.1, s * 0.42)
	else:
		draw_club(d, cx + s * 1.05, cy, s * 0.38)


def draw_cavalo(d, cx, cy, s, prop_suit: str):
	outline = max(2, 3 * SS)
	horse = (236, 228, 214)
	mane = (120, 90, 60)
	# corpo
	d.ellipse([cx - s * 1.0, cy + s * 0.05, cx + s * 0.7, cy + s * 0.9], fill=horse, outline=INK, width=outline)
	# pescoco + cabeca
	d.ellipse([cx + s * 0.35, cy - s * 0.25, cx + s * 1.05, cy + s * 0.5], fill=horse, outline=INK, width=outline)
	d.ellipse([cx + s * 0.75, cy - s * 0.2, cx + s * 1.2, cy + s * 0.25], fill=horse, outline=INK, width=outline)
	d.polygon(
		[(cx + s * 1.05, cy - s * 0.05), (cx + s * 1.4, cy - s * 0.2), (cx + s * 1.25, cy + s * 0.15)],
		fill=horse,
		outline=INK,
	)
	# crina
	d.polygon(
		[
			(cx + s * 0.55, cy - s * 0.15),
			(cx + s * 0.85, cy - s * 0.45),
			(cx + s * 0.95, cy - s * 0.1),
		],
		fill=mane,
		outline=INK,
	)
	# pernas
	for ox in (-0.75, -0.4, 0.1, 0.4):
		d.rounded_rectangle(
			[cx + s * ox, cy + s * 0.75, cx + s * ox + s * 0.16, cy + s * 1.28],
			radius=4 * SS,
			fill=lerp(horse, INK, 0.12),
			outline=INK,
			width=outline,
		)
	# sela
	d.ellipse([cx - s * 0.45, cy + s * 0.15, cx + s * 0.35, cy + s * 0.55], fill=(140, 50, 50), outline=INK)
	# cavaleiro
	figure_body(d, cx - s * 0.1, cy - s * 0.2, s * 0.7, tunic=(52, 96, 168), pants=(36, 44, 64))
	if prop_suit == "espadas":
		draw_sword(d, cx + s * 0.65, cy - s * 0.6, s * 0.4)
	elif prop_suit == "copas":
		draw_cup(d, cx + s * 0.65, cy - s * 0.45, s * 0.32)
	else:
		draw_club(d, cx + s * 0.65, cy - s * 0.4, s * 0.32)


def draw_rei(d, cx, cy, s, prop_suit: str):
	figure_body(
		d,
		cx,
		cy,
		s,
		tunic=(188, 52, 62),
		pants=(42, 52, 96),
		cape=(110, 28, 40),
	)
	# coroa
	crown = [
		(cx - s * 0.34, cy - s * 1.05),
		(cx - s * 0.22, cy - s * 1.38),
		(cx - s * 0.08, cy - s * 1.12),
		(cx, cy - s * 1.42),
		(cx + s * 0.08, cy - s * 1.12),
		(cx + s * 0.22, cy - s * 1.38),
		(cx + s * 0.34, cy - s * 1.05),
	]
	d.polygon(crown, fill=GOLD, outline=INK, width=max(2, 3 * SS))
	d.ellipse([cx - s * 0.06, cy - s * 1.22, cx + s * 0.06, cy - s * 1.1], fill=SUIT["copas"])
	if prop_suit in ("bastos", "paus"):
		draw_club(d, cx + s * 1.05, cy - s * 0.1, s * 0.45)
	elif prop_suit == "espadas":
		draw_sword(d, cx + s * 1.05, cy - s * 0.1, s * 0.45)
	elif prop_suit == "copas":
		draw_cup(d, cx + s * 1.05, cy - s * 0.05, s * 0.38)
	else:
		draw_coin(d, cx + s * 1.05, cy, s * 0.34)


def caption(d, text: str):
	f = font(13, bold=False)
	tw = d.textlength(text, font=f)
	d.text(((SW - tw) / 2, SH - 36 * SS), text, fill=lerp(INK, PAPER, 0.25), font=f)


def render_face(suit: str, rank: int) -> Image.Image:
	img, d = base_card(suit)
	draw_corners(img, d, rank, suit)
	cx, cy = SW // 2, int(SH * 0.52)
	art_top = 95 * SS
	art_bot = SH - 70 * SS
	# area de arte (reserva visual limpa)
	if rank == 1 and suit == "espadas":
		draw_sword(d, cx, cy, 78 * SS, ornate=True)
		caption(d, "AS")
	elif rank == 7 and suit == "ouros":
		# 3-1-3
		r = 28 * SS
		pts = [
			(-1.1, -1.35),
			(0.0, -1.35),
			(1.1, -1.35),
			(0.0, 0.0),
			(-1.1, 1.35),
			(0.0, 1.35),
			(1.1, 1.35),
		]
		for ox, oy in pts:
			draw_coin(d, cx + ox * r * 1.55, cy + oy * r * 1.15, r)
		caption(d, "SETE")
	elif rank == 1 and suit == "copas":
		draw_cup(d, cx, cy - 8 * SS, 78 * SS, big=True)
		caption(d, "AS")
	elif rank == 10 and suit == "copas":
		draw_sota(d, cx, cy, 72 * SS, "copas")
		caption(d, "SOTA")
	elif rank == 11 and suit == "espadas":
		draw_cavalo(d, cx, cy + 10 * SS, 70 * SS, "espadas")
		caption(d, "CAVALO")
	elif rank == 12 and suit in ("bastos", "paus"):
		draw_rei(d, cx, cy, 72 * SS, "bastos")
		caption(d, "REI")
	else:
		_mini_suit(d, cx, cy, 40 * SS, suit)
		caption(d, suit.upper())

	# downscale com leve sharpen
	out = img.resize((W, H), Image.Resampling.LANCZOS)
	return out.filter(ImageFilter.UnsharpMask(radius=1.2, percent=120, threshold=2))


def render_back() -> Image.Image:
	img = Image.new("RGB", (SW, SH), (92, 28, 36))
	d = ImageDraw.Draw(img)
	m = 14 * SS
	d.rounded_rectangle([m, m, SW - m, SH - m], radius=16 * SS, outline=GOLD, width=6 * SS)
	d.rounded_rectangle(
		[m + 12 * SS, m + 12 * SS, SW - m - 12 * SS, SH - m - 12 * SS],
		radius=12 * SS,
		outline=lerp(GOLD, (255, 220, 140), 0.4),
		width=3 * SS,
	)
	# diamante CH
	c = (SW // 2, SH // 2)
	diamond = [
		(c[0], c[1] - 55 * SS),
		(c[0] + 42 * SS, c[1]),
		(c[0], c[1] + 55 * SS),
		(c[0] - 42 * SS, c[1]),
	]
	d.polygon(diamond, fill=(48, 24, 28), outline=GOLD)
	f = font(28)
	tw = d.textlength("CH", font=f)
	d.text((c[0] - tw / 2, c[1] - 18 * SS), "CH", fill=PAPER, font=f)
	return img.resize((W, H), Image.Resampling.LANCZOS)


def build_comparisons() -> None:
	SHOT.mkdir(parents=True, exist_ok=True)
	# pilot_comparison: original crop | redraw | game size
	cw, ch = 140, 210
	gw, gh = 100, 150
	gap = 16
	rows = len(PILOTS)
	cols = 3
	header = 36
	canvas = Image.new(
		"RGB",
		(gap + cols * (cw + gap), header + gap + rows * (ch + gap)),
		(22, 40, 30),
	)
	d = ImageDraw.Draw(canvas)
	try:
		f = ImageFont.truetype("segoeui.ttf", 16)
		fs = ImageFont.truetype("segoeui.ttf", 12)
	except OSError:
		f = ImageFont.load_default()
		fs = f
	d.text((gap, 8), "Original (ref)  |  Redesenho CardHub  |  Tamanho jogo", fill=(240, 230, 200), font=f)
	for i, (suit, rank) in enumerate(PILOTS):
		name = f"{suit}_{rank}.png"
		y = header + gap + i * (ch + gap)
		ref = Image.open(REF / name).convert("RGB").resize((cw, ch), Image.Resampling.LANCZOS)
		red = Image.open(OUT / name).convert("RGB").resize((cw, ch), Image.Resampling.LANCZOS)
		game = Image.open(OUT / name).convert("RGB").resize((gw, gh), Image.Resampling.LANCZOS)
		canvas.paste(ref, (gap, y))
		canvas.paste(red, (gap + cw + gap, y))
		canvas.paste(game, (gap + 2 * (cw + gap) + (cw - gw) // 2, y + (ch - gh) // 2))
		d.text((gap, y + ch - 14), name, fill=(200, 190, 160), font=fs)
	canvas.save(SHOT / "pilot_comparison.png", optimize=True)

	# table preview — 6 pilots as if on felt
	felt = Image.new("RGB", (960, 540), (18, 72, 42))
	df = ImageDraw.Draw(felt)
	df.text((24, 18), "CardHub redraw_v1 — preview mesa (6 piloto)", fill=(240, 230, 200), font=f)
	xs = [40, 190, 340, 490, 640, 790]
	for i, (suit, rank) in enumerate(PILOTS):
		card = Image.open(OUT / f"{suit}_{rank}.png").convert("RGB").resize((130, 200), Image.Resampling.LANCZOS)
		felt.paste(card, (xs[i], 160))
	# note: not a match hand
	df.text((24, 400), "Amostras piloto (nao e mao de partida — partida = 3 cartas)", fill=(210, 200, 170), font=fs)
	felt.save(SHOT / "pilot_table_preview.png", optimize=True)

	# mobile preview 390x844
	mob = Image.new("RGB", (390, 844), (14, 56, 34))
	dm = ImageDraw.Draw(mob)
	dm.text((16, 24), "Mobile preview", fill=(240, 230, 200), font=f)
	dm.text((16, 48), "leitura das 6 cartas piloto", fill=(200, 190, 160), font=fs)
	positions = [(30, 90), (210, 90), (30, 320), (210, 320), (30, 550), (210, 550)]
	for i, (suit, rank) in enumerate(PILOTS):
		card = Image.open(OUT / f"{suit}_{rank}.png").convert("RGB").resize((150, 230), Image.Resampling.LANCZOS)
		mob.paste(card, positions[i])
	mob.save(SHOT / "mobile_preview.png", optimize=True)


def main() -> None:
	OUT.mkdir(parents=True, exist_ok=True)
	for suit, rank in PILOTS:
		img = render_face(suit, rank)
		img.save(OUT / f"{suit}_{rank}.png", optimize=True)
		print("wrote", suit, rank)
	render_back().save(OUT / "back.png", optimize=True)
	# alias paus_12 -> same as bastos for game suit token
	(OUT / "paus_12.png").write_bytes((OUT / "bastos_12.png").read_bytes())
	build_comparisons()
	print("OK redraw_v1 + screenshots")


if __name__ == "__main__":
	main()
