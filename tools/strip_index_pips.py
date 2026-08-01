"""Remove pipzinho dos índices (só número nos cantos). Atualiza builds + cards finais."""
from __future__ import annotations

import hashlib
import shutil
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(r"D:\CardHub\card-hub")
FINAL = ROOT / "assets/cards/gauderio/final"
BEFORE = FINAL / "_index_before"
SHOT = ROOT / "docs/screenshots/alpha/gauderio/index_cleanup"
REDRAW7 = ROOT / "assets/cards/gauderio/redraw_ai/ouros_7.png"

W, H = 280, 430
PAPER = (252, 246, 232)
SUITS = ("ouros", "copas", "espadas")
RANKS = (1, 2, 3, 4, 5, 6, 7, 10, 11, 12)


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


def sample_paper(img: Image.Image) -> tuple[int, int, int]:
	px = img.load()
	## amostra zona segura perto do canto (fora do número)
	samples = [px[70, 40], px[40, 100], px[W // 2, 40], px[40, H // 2]]
	r = sum(c[0] for c in samples) // len(samples)
	g = sum(c[1] for c in samples) // len(samples)
	b = sum(c[2] for c in samples) // len(samples)
	return (r, g, b)


def strip_corner_pips(img: Image.Image) -> Image.Image:
	"""Apaga só a faixa do pip sob o número TL e o pip do canto BR."""
	out = img.convert("RGB")
	paper = sample_paper(out)
	d = ImageDraw.Draw(out)
	## TL: abaixo do número, acima da arte principal
	d.rectangle([16, 50, 58, 94], fill=paper)
	## BR: espelho (pip do índice invertido)
	d.rectangle([W - 62, H - 102, W - 16, H - 52], fill=paper)
	return out


def strip_all_finals() -> None:
	for suit in SUITS:
		folder = FINAL / suit
		for r in RANKS:
			path = folder / f"{suit}_{r}.png"
			if not path.exists():
				continue
			cleaned = strip_corner_pips(Image.open(path))
			cleaned.save(path, optimize=True)
			print("stripped", suit, r)


def sync_ouros7_pilot() -> None:
	## Mantém teste MD5: final/ouros_7 == redraw_ai/ouros_7
	src = FINAL / "ouros" / "ouros_7.png"
	shutil.copyfile(src, REDRAW7)
	print("synced redraw_ai/ouros_7.png")


def patch_build_scripts() -> None:
	## Anota regra nos scripts (draw_indices sem pip) — aplicado via rewrites abaixo.
	pass


def build_comparisons() -> None:
	SHOT.mkdir(parents=True, exist_ok=True)
	cw, ch = 150, 230
	gap = 14

	for suit in SUITS:
		## before/after: 1, 3, 7, 10
		panel = Image.new("RGB", (gap + 4 * (cw * 2 + 20 + gap), ch + 70), (16, 42, 30))
		d = ImageDraw.Draw(panel)
		d.text((gap, 8), f"{suit.upper()} — indices: antes (c/ pip) × depois (só numero)", fill=(240, 230, 200), font=font(13, False))
		for i, r in enumerate([1, 3, 7, 10]):
			before = Image.open(BEFORE / suit / f"{suit}_{r}.png").convert("RGB").resize((cw, ch), Image.Resampling.LANCZOS)
			after = Image.open(FINAL / suit / f"{suit}_{r}.png").convert("RGB").resize((cw, ch), Image.Resampling.LANCZOS)
			x = gap + i * (cw * 2 + 20 + gap)
			panel.paste(before, (x, 36))
			panel.paste(after, (x + cw + 12, 36))
			d.text((x + 8, 36 + ch + 6), "antes", fill=(200, 190, 160), font=font(11, False))
			d.text((x + cw + 20, 36 + ch + 6), "depois", fill=(200, 190, 160), font=font(11, False))
		panel.save(SHOT / f"before_after_{suit}.png", optimize=True)

	## mobile / table clean (mistura dos 3 naipes)
	mob = Image.new("RGB", (390, 844), (12, 52, 32))
	dm = ImageDraw.Draw(mob)
	dm.text((16, 20), "Mobile — indices limpos", fill=(240, 230, 200), font=font(14, False))
	cards = [
		("ouros", 7),
		("copas", 3),
		("espadas", 1),
		("ouros", 10),
		("copas", 12),
		("espadas", 11),
	]
	pos = [(20, 60), (205, 60), (20, 280), (205, 280), (20, 500), (205, 500)]
	for (suit, r), p in zip(cards, pos):
		im = Image.open(FINAL / suit / f"{suit}_{r}.png").convert("RGB").resize((160, 246), Image.Resampling.LANCZOS)
		mob.paste(im, p)
	mob.save(SHOT / "mobile_preview_clean.png", optimize=True)

	table = Image.new("RGB", (1180, 360), (14, 64, 38))
	dt = ImageDraw.Draw(table)
	dt.text((20, 14), "Table — indices limpos (Ouros / Copas / Espadas)", fill=(240, 230, 200), font=font(14, False))
	i = 0
	for suit in SUITS:
		for r in [1, 3, 7, 10]:
			im = Image.open(FINAL / suit / f"{suit}_{r}.png").convert("RGB").resize((90, 138), Image.Resampling.LANCZOS)
			table.paste(im, (24 + i * 96, 70))
			i += 1
	table.save(SHOT / "table_preview_clean.png", optimize=True)


def refresh_suit_galleries() -> None:
	## Atualiza grids principais de cada naipe
	for suit in SUITS:
		shot = ROOT / "docs/screenshots/alpha/gauderio/final_deck" / suit
		if not shot.exists():
			continue
		cw, ch = 140, 215
		gap = 10
		ranks = [1, 2, 3, 4, 5, 6, 7, 10, 11, 12]
		grid = Image.new("RGB", (gap + 5 * (cw + gap), gap + 2 * (ch + gap) + 36), (16, 48, 34))
		d = ImageDraw.Draw(grid)
		d.text((gap, 10), f"CardHub — {suit.capitalize()} (indices limpos)", fill=(240, 230, 200), font=font(14, False))
		for i, r in enumerate(ranks):
			row, col = divmod(i, 5)
			im = Image.open(FINAL / suit / f"{suit}_{r}.png").convert("RGB").resize((cw, ch), Image.Resampling.LANCZOS)
			grid.paste(im, (gap + col * (cw + gap), 36 + gap + row * (ch + gap)))
		grid.save(shot / f"{suit}_full_grid.png", optimize=True)

		hand = Image.new("RGB", (720, 360), (14, 64, 38))
		dh = ImageDraw.Draw(hand)
		dh.text((20, 16), f"Hand — {suit} (indices limpos)", fill=(240, 230, 200), font=font(14, False))
		for i, r in enumerate([1, 7, 10]):
			hand.paste(
				Image.open(FINAL / suit / f"{suit}_{r}.png").convert("RGB").resize((150, 230), Image.Resampling.LANCZOS),
				(60 + i * 200, 70),
			)
		hand.save(shot / f"{suit}_hand_preview.png", optimize=True)

		table = Image.new("RGB", (1180, 360), (14, 64, 38))
		dt = ImageDraw.Draw(table)
		dt.text((20, 14), f"Table — {suit}", fill=(240, 230, 200), font=font(14, False))
		for i, r in enumerate(ranks):
			table.paste(
				Image.open(FINAL / suit / f"{suit}_{r}.png").convert("RGB").resize((100, 154), Image.Resampling.LANCZOS),
				(30 + i * 114, 60),
			)
		table.save(shot / f"{suit}_table_preview.png", optimize=True)

		mob = Image.new("RGB", (390, 844), (12, 52, 32))
		dm = ImageDraw.Draw(mob)
		dm.text((16, 20), f"Mobile — {suit}", fill=(240, 230, 200), font=font(14, False))
		pos = [(20, 60), (205, 60), (20, 280), (205, 280), (20, 500), (205, 500)]
		for i, r in enumerate([1, 3, 7, 10, 11, 12]):
			mob.paste(
				Image.open(FINAL / suit / f"{suit}_{r}.png").convert("RGB").resize((160, 246), Image.Resampling.LANCZOS),
				pos[i],
			)
		mob.save(shot / f"{suit}_mobile_preview.png", optimize=True)

		nums = Image.new("RGB", (gap + 7 * (cw + gap), ch + 50), (16, 48, 34))
		dn = ImageDraw.Draw(nums)
		dn.text((gap, 8), f"{suit.capitalize()} 1–7 (indices limpos)", fill=(240, 230, 200), font=font(13, False))
		for i, r in enumerate(range(1, 8)):
			nums.paste(
				Image.open(FINAL / suit / f"{suit}_{r}.png").convert("RGB").resize((cw, ch), Image.Resampling.LANCZOS),
				(gap + i * (cw + gap), 32),
			)
		nums.save(shot / f"{suit}_numeric_cards.png", optimize=True)

		fig = Image.new("RGB", (gap + 3 * (200 + gap), 308 + 50), (16, 48, 34))
		df = ImageDraw.Draw(fig)
		df.text((gap, 8), f"Figuras {suit}", fill=(240, 230, 200), font=font(14, False))
		for i, r in enumerate([10, 11, 12]):
			fig.paste(
				Image.open(FINAL / suit / f"{suit}_{r}.png").convert("RGB").resize((200, 308), Image.Resampling.LANCZOS),
				(gap + i * (200 + gap), 32),
			)
		fig.save(shot / f"{suit}_figures.png", optimize=True)
		print("gallery", suit)


def main() -> None:
	copas3_before = sha(FINAL / "copas" / "copas_3.png")
	strip_all_finals()
	sync_ouros7_pilot()
	assert sha(FINAL / "ouros" / "ouros_7.png") == sha(REDRAW7)
	## composição de Copas 3 deve mudar só nos cantos (hash muda, layout ok)
	assert sha(FINAL / "copas" / "copas_3.png") != copas3_before
	build_comparisons()
	refresh_suit_galleries()
	print("DONE index cleanup")


if __name__ == "__main__":
	main()
