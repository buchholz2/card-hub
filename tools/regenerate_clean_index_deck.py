"""Regenera Ouros/Copas/Espadas com TEMPLATE de índice limpo (só número).

Não edita/remenda cartas antigas. Estratégia:
- numéricas compostas: do zero (master + layout + blank + número)
- 7 de Ouros: remonta composição aprovada no blank (moedas + número)
- figuras/ás: remonta arte no blank descartando zonas do índice antigo
"""
from __future__ import annotations

import hashlib
import importlib.util
import shutil
from pathlib import Path

import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(r"D:\CardHub\card-hub")
FINAL = ROOT / "assets/cards/gauderio/final"
BEFORE = FINAL / "_index_before"
SHOT = ROOT / "docs/screenshots/alpha/gauderio/index_regenerated"
REDRAW7 = ROOT / "assets/cards/gauderio/redraw_ai/ouros_7.png"
HASH7 = FINAL / "ouros/_ouros_7_source_hash.txt"

W, H = 280, 430
PAPER = (252, 246, 232)
FRAME_OUTER = (72, 48, 28)
FRAME_INNER = (196, 152, 58)

INK = {
	"ouros": (168, 120, 42),
	"copas": (178, 42, 50),
	"espadas": (40, 85, 150),
}

## Zonas do índice antigo (número+pip) — tinta/arte do índice não sobe ao template
TL_ZONE = (10, 6, 62, 100)
BR_ZONE = (W - 62, H - 110, W - 10, H - 6)
## Subzona só do pipzinho (abaixo/acima do número) — descarta qualquer arte residual
TL_PIP = (16, 48, 54, 100)
BR_PIP = (W - 54, H - 110, W - 16, H - 48)
EDGE = 16

## Centros das 7 moedas (composição aprovada em `_index_before/ouros_7`)
OUROS7_COINS = [
	(97, 94),
	(182, 94),
	(140, 173),
	(94, 241),
	(184, 244),
	(95, 331),
	(182, 331),
]
OUROS7_COIN_SIZE = 76

SUITS = ("ouros", "copas", "espadas")
RANKS = (1, 2, 3, 4, 5, 6, 7, 10, 11, 12)

REBUILD_COMPOSITE = {
	"ouros": {1, 2, 3, 4, 5, 6},
	"copas": {1, 2, 3, 4, 5, 6, 7},
	"espadas": {2, 3, 4, 5, 6, 7},
}


def sha(path: Path) -> str:
	return hashlib.sha256(path.read_bytes()).hexdigest().upper()


def font(sz: int, bold: bool = True):
	names = ("segoeuib.ttf", "arialbd.ttf") if bold else ("segoeui.ttf", "arial.ttf")
	for n in names:
		try:
			return ImageFont.truetype(n, sz)
		except OSError:
			pass
	return ImageFont.load_default()


def load_mod(name: str, path: Path):
	spec = importlib.util.spec_from_file_location(name, path)
	mod = importlib.util.module_from_spec(spec)
	assert spec.loader is not None
	spec.loader.exec_module(mod)
	return mod


def blank_card() -> Image.Image:
	img = Image.new("RGB", (W, H), PAPER)
	d = ImageDraw.Draw(img)
	m = 8
	d.rounded_rectangle([m, m, W - m, H - m], radius=14, outline=FRAME_OUTER, width=3)
	d.rounded_rectangle([m + 5, m + 5, W - m - 5, H - m - 5], radius=11, outline=FRAME_INNER, width=2)
	return img


def draw_rank_only(img: Image.Image, rank: int, ink: tuple[int, int, int]) -> None:
	d = ImageDraw.Draw(img)
	label = str(rank)
	f = font(42 if rank < 10 else 34)
	d.text((18, 12), label, fill=ink, font=f)
	corner = Image.new("RGBA", (72, 100), (0, 0, 0, 0))
	cd = ImageDraw.Draw(corner)
	cd.text((8, 4), label, fill=ink + (255,), font=f)
	corner = corner.rotate(180, expand=False)
	img.paste(corner, (W - 80, H - 108), corner)


def remount_art_on_clean_template(art_src: Image.Image, rank: int, suit: str) -> Image.Image:
	"""Blank limpo + arte principal + só número.

	O índice antigo (número+pip) não é transferido: só a arte/não-papel
	fora da tinta de índice nos cantos sobe para o template novo.
	"""
	art = art_src.convert("RGB").resize((W, H), Image.Resampling.LANCZOS)
	arr = np.array(art)
	dist = np.abs(arr.astype(np.int16) - np.array(PAPER, dtype=np.int16)).mean(axis=2)
	white = (arr[:, :, 0] > 240) & (arr[:, :, 1] > 235) & (arr[:, :, 2] > 220)
	alpha = ((dist > 14) & (~white)).astype(np.uint8) * 255
	alpha[:EDGE, :] = 0
	alpha[-EDGE:, :] = 0
	alpha[:, :EDGE] = 0
	alpha[:, -EDGE:] = 0
	ink = INK[suit]
	_drop_corner_index_from_alpha(arr, alpha, TL_ZONE, ink)
	_drop_corner_index_from_alpha(arr, alpha, BR_ZONE, ink)
	## Pip pode ter ouro/detalhe fora da tinta do naipe — zera a subzona do pip
	_clear_rect_alpha(alpha, TL_PIP)
	_clear_rect_alpha(alpha, BR_PIP)
	alpha = cv2.GaussianBlur(alpha, (3, 3), 0)
	_drop_corner_index_from_alpha(arr, alpha, TL_ZONE, ink)
	_drop_corner_index_from_alpha(arr, alpha, BR_ZONE, ink)
	_clear_rect_alpha(alpha, TL_PIP)
	_clear_rect_alpha(alpha, BR_PIP)
	layer = Image.fromarray(np.dstack([arr, alpha]), "RGBA")
	out = blank_card().convert("RGBA")
	out.alpha_composite(layer)
	out = out.convert("RGB")
	draw_rank_only(out, rank, ink)
	return out


def _clear_rect_alpha(alpha: np.ndarray, zone: tuple[int, int, int, int]) -> None:
	x0, y0, x1, y1 = zone
	alpha[y0:y1, x0:x1] = 0


def _drop_corner_index_from_alpha(
	arr: np.ndarray,
	alpha: np.ndarray,
	zone: tuple[int, int, int, int],
	ink: tuple[int, int, int],
) -> None:
	"""Não transfere pixels de tinta do índice antigo (número/pip) no canto."""
	x0, y0, x1, y1 = zone
	z = arr[y0:y1, x0:x1]
	d_ink = np.abs(z.astype(np.int16) - np.array(ink, dtype=np.int16)).mean(axis=2)
	d_paper = np.abs(z.astype(np.int16) - np.array(PAPER, dtype=np.int16)).mean(axis=2)
	## Também cobre metal/dourado residual do pip (espadas) e antialias escuro
	gold = np.array([180, 140, 60], dtype=np.int16)
	d_gold = np.abs(z.astype(np.int16) - gold).mean(axis=2)
	mask = ((d_ink < 70) | (d_gold < 55)) & (d_paper > 12)
	mask_u8 = mask.astype(np.uint8) * 255
	mask_u8 = cv2.dilate(mask_u8, np.ones((3, 3), np.uint8), iterations=2)
	alpha[y0:y1, x0:x1][mask_u8 > 0] = 0


def rebuild_ouros_7() -> None:
	"""Regenera 7 de Ouros: mesma composição de moedas, template/índice novos."""
	ouros = load_mod("build_ouros", ROOT / "tools/build_ouros_suit.py")
	coin = Image.open(FINAL / "ouros/source/coin_master.png").convert("RGBA")
	img = blank_card()
	draw_rank_only(img, 7, INK["ouros"])
	for cx, cy in OUROS7_COINS:
		ouros.paste_coin(img, coin, cx, cy, OUROS7_COIN_SIZE)
	dst = FINAL / "ouros/ouros_7.png"
	img.save(dst, optimize=True)
	print("rebuild ouros 7 (composition)")


def rebuild_composites() -> None:
	ouros = load_mod("build_ouros", ROOT / "tools/build_ouros_suit.py")
	coin = Image.open(FINAL / "ouros/source/coin_master.png").convert("RGBA")
	for r in sorted(REBUILD_COMPOSITE["ouros"]):
		card = ouros.build_numeric(r, coin)
		card.save(FINAL / "ouros" / f"ouros_{r}.png", optimize=True)
		print("rebuild ouros", r)

	copas = load_mod("fix_copas", ROOT / "tools/fix_copas_layout.py")
	cup = Image.open(FINAL / "copas/source/cup_master.png").convert("RGBA")
	pip = cup.copy()
	pip.thumbnail((96, 130), Image.Resampling.LANCZOS)
	for r in sorted(REBUILD_COMPOSITE["copas"]):
		card = copas.build_numeric(r, cup, pip)
		card.save(FINAL / "copas" / f"copas_{r}.png", optimize=True)
		print("rebuild copas", r)

	esp = load_mod("build_espadas", ROOT / "tools/build_espadas_suit.py")
	sword = Image.open(FINAL / "espadas/source/sword_master.png").convert("RGBA")
	spip = Image.open(FINAL / "espadas/source/sword_pip.png").convert("RGBA")
	for r in sorted(REBUILD_COMPOSITE["espadas"]):
		card = esp.build_numeric(r, sword, spip)
		card.save(FINAL / "espadas" / f"espadas_{r}.png", optimize=True)
		print("rebuild espadas", r)


def rebuild_remount_cards() -> None:
	## Figuras + ás de Espadas: arte de `_index_before` remontada no blank
	specials = {
		"ouros": [10, 11, 12],
		"copas": [10, 11, 12],
		"espadas": [1, 10, 11, 12],
	}
	for suit, ranks in specials.items():
		for r in ranks:
			src = BEFORE / suit / f"{suit}_{r}.png"
			if not src.exists():
				raise SystemExit(f"missing source {src}")
			out = remount_art_on_clean_template(Image.open(src), r, suit)
			out.save(FINAL / suit / f"{suit}_{r}.png", optimize=True)
			print("remount", suit, r)


def sync_ouros7() -> None:
	shutil.copyfile(FINAL / "ouros/ouros_7.png", REDRAW7)
	digest = sha(FINAL / "ouros/ouros_7.png")
	assert digest == sha(REDRAW7)
	HASH7.write_text(digest + "\n", encoding="utf-8")
	print("synced redraw_ai/ouros_7", digest[:16])


def qa_corner_clean(suit: str, rank: int) -> None:
	im = np.array(Image.open(FINAL / suit / f"{suit}_{rank}.png").convert("RGB"))
	zone = im[50:88, 18:54]
	d = np.abs(zone.astype(int) - np.array(PAPER)[None, None, :]).mean()
	ink = (np.abs(zone.astype(int) - np.array(PAPER)).mean(axis=2) > 25).mean() * 100
	status = "OK" if d < 8 and ink < 3 else "WARN"
	print(f"{status} {suit}_{rank} under-num delta={d:.1f} ink%={ink:.1f}")


def build_shots() -> None:
	SHOT.mkdir(parents=True, exist_ok=True)
	cw, ch = 140, 215
	gap = 10

	for suit in SUITS:
		grid = Image.new("RGB", (gap + 5 * (cw + gap), gap + 2 * (ch + gap) + 40), (16, 48, 34))
		d = ImageDraw.Draw(grid)
		d.text((gap, 10), f"{suit.capitalize()} — indices regenerados (so numero)", fill=(240, 230, 200), font=font(14, False))
		for i, r in enumerate(RANKS):
			row, col = divmod(i, 5)
			im = Image.open(FINAL / suit / f"{suit}_{r}.png").convert("RGB").resize((cw, ch), Image.Resampling.LANCZOS)
			grid.paste(im, (gap + col * (cw + gap), 40 + gap + row * (ch + gap)))
		grid.save(SHOT / f"{suit}_full_grid_clean.png", optimize=True)
		deck = ROOT / "docs/screenshots/alpha/gauderio/final_deck" / suit
		if deck.exists():
			grid.save(deck / f"{suit}_full_grid.png", optimize=True)

	hand = Image.new("RGB", (900, 360), (14, 64, 38))
	dh = ImageDraw.Draw(hand)
	dh.text((20, 16), "Hand — indices regenerados", fill=(240, 230, 200), font=font(14, False))
	for i, (suit, r) in enumerate([("ouros", 7), ("copas", 3), ("espadas", 1), ("ouros", 10), ("espadas", 11)]):
		hand.paste(
			Image.open(FINAL / suit / f"{suit}_{r}.png").convert("RGB").resize((140, 215), Image.Resampling.LANCZOS),
			(30 + i * 170, 70),
		)
	hand.save(SHOT / "hand_preview_clean.png", optimize=True)

	table = Image.new("RGB", (1180, 360), (14, 64, 38))
	dt = ImageDraw.Draw(table)
	dt.text((20, 14), "Table — Ouros / Copas / Espadas (indices limpos)", fill=(240, 230, 200), font=font(14, False))
	i = 0
	for suit in SUITS:
		for r in [1, 3, 7, 10]:
			table.paste(
				Image.open(FINAL / suit / f"{suit}_{r}.png").convert("RGB").resize((90, 138), Image.Resampling.LANCZOS),
				(24 + i * 96, 70),
			)
			i += 1
	table.save(SHOT / "table_preview_clean.png", optimize=True)

	mob = Image.new("RGB", (390, 844), (12, 52, 32))
	dm = ImageDraw.Draw(mob)
	dm.text((16, 20), "Mobile — indices regenerados", fill=(240, 230, 200), font=font(14, False))
	cards = [("ouros", 3), ("copas", 7), ("espadas", 2), ("ouros", 12), ("copas", 10), ("espadas", 11)]
	pos = [(20, 60), (205, 60), (20, 280), (205, 280), (20, 500), (205, 500)]
	for (suit, r), p in zip(cards, pos):
		mob.paste(
			Image.open(FINAL / suit / f"{suit}_{r}.png").convert("RGB").resize((160, 246), Image.Resampling.LANCZOS),
			p,
		)
	mob.save(SHOT / "mobile_preview_clean.png", optimize=True)

	ba = Image.new("RGB", (gap + 6 * (cw + 8), 2 * (ch + 40) + 20), (16, 42, 30))
	db = ImageDraw.Draw(ba)
	db.text((gap, 8), "ANTES (indice c/ pip)  →  DEPOIS (template so numero)", fill=(240, 230, 200), font=font(13, False))
	samples = [("ouros", 3), ("ouros", 7), ("copas", 3), ("copas", 10), ("espadas", 2), ("espadas", 10)]
	for i, (suit, r) in enumerate(samples):
		before = Image.open(BEFORE / suit / f"{suit}_{r}.png").convert("RGB").resize((cw, ch), Image.Resampling.LANCZOS)
		after = Image.open(FINAL / suit / f"{suit}_{r}.png").convert("RGB").resize((cw, ch), Image.Resampling.LANCZOS)
		x = gap + i * (cw + 8)
		ba.paste(before, (x, 36))
		ba.paste(after, (x, 36 + ch + 36))
		db.text((x + 4, 36 + ch + 4), f"{suit[0]}{r}", fill=(200, 190, 160), font=font(11, False))
	ba.save(SHOT / "before_after_indices.png", optimize=True)


def refresh_suit_previews() -> None:
	for suit in SUITS:
		deck = ROOT / "docs/screenshots/alpha/gauderio/final_deck" / suit
		if not deck.exists():
			continue
		cw, ch = 140, 215
		gap = 10
		hand = Image.new("RGB", (720, 360), (14, 64, 38))
		dh = ImageDraw.Draw(hand)
		dh.text((20, 16), f"Hand — {suit}", fill=(240, 230, 200), font=font(14, False))
		for i, r in enumerate([1, 7, 10]):
			hand.paste(
				Image.open(FINAL / suit / f"{suit}_{r}.png").convert("RGB").resize((150, 230), Image.Resampling.LANCZOS),
				(60 + i * 200, 70),
			)
		hand.save(deck / f"{suit}_hand_preview.png", optimize=True)

		table = Image.new("RGB", (1180, 360), (14, 64, 38))
		dt = ImageDraw.Draw(table)
		dt.text((20, 14), f"Table — {suit}", fill=(240, 230, 200), font=font(14, False))
		for i, r in enumerate(RANKS):
			table.paste(
				Image.open(FINAL / suit / f"{suit}_{r}.png").convert("RGB").resize((100, 154), Image.Resampling.LANCZOS),
				(30 + i * 114, 60),
			)
		table.save(deck / f"{suit}_table_preview.png", optimize=True)

		mob = Image.new("RGB", (390, 844), (12, 52, 32))
		dm = ImageDraw.Draw(mob)
		dm.text((16, 20), f"Mobile — {suit}", fill=(240, 230, 200), font=font(14, False))
		pos = [(20, 60), (205, 60), (20, 280), (205, 280), (20, 500), (205, 500)]
		for i, r in enumerate([1, 3, 7, 10, 11, 12]):
			mob.paste(
				Image.open(FINAL / suit / f"{suit}_{r}.png").convert("RGB").resize((160, 246), Image.Resampling.LANCZOS),
				pos[i],
			)
		mob.save(deck / f"{suit}_mobile_preview.png", optimize=True)

		nums = Image.new("RGB", (gap + 7 * (cw + gap), ch + 50), (16, 48, 34))
		dn = ImageDraw.Draw(nums)
		dn.text((gap, 8), f"{suit} 1–7", fill=(240, 230, 200), font=font(13, False))
		for i, r in enumerate(range(1, 8)):
			nums.paste(
				Image.open(FINAL / suit / f"{suit}_{r}.png").convert("RGB").resize((cw, ch), Image.Resampling.LANCZOS),
				(gap + i * (cw + gap), 32),
			)
		nums.save(deck / f"{suit}_numeric_cards.png", optimize=True)

		fig = Image.new("RGB", (gap + 3 * (200 + gap), 358), (16, 48, 34))
		df = ImageDraw.Draw(fig)
		df.text((gap, 8), f"Figuras {suit}", fill=(240, 230, 200), font=font(14, False))
		for i, r in enumerate([10, 11, 12]):
			fig.paste(
				Image.open(FINAL / suit / f"{suit}_{r}.png").convert("RGB").resize((200, 308), Image.Resampling.LANCZOS),
				(gap + i * (200 + gap), 32),
			)
		fig.save(deck / f"{suit}_figures.png", optimize=True)


def main() -> None:
	assert (BEFORE / "ouros/ouros_3.png").exists(), "precisa de _index_before"
	rebuild_composites()
	rebuild_ouros_7()
	rebuild_remount_cards()
	sync_ouros7()
	for suit in SUITS:
		for r in (1, 3, 7, 10, 12):
			qa_corner_clean(suit, r)
	build_shots()
	refresh_suit_previews()
	print("DONE — regenerado com template de indice limpo")


if __name__ == "__main__":
	main()
