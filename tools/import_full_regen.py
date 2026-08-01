"""Importa cartas full-regen (IA inteira) → final 280×430 + screenshots.

Não compõe/cola símbolos. Apenas:
- normaliza cover-crop para o tamanho do baralho
- opcionalmente reforça índices limpos SE a IA já entregou arte íntegra
  (não remonta arte; só garante número TL/BR sem pip se `fix_indices=True`)
"""
from __future__ import annotations

import hashlib
import shutil
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(r"D:\CardHub\card-hub")
CURSOR = Path(r"C:\Users\danie\.cursor\projects\d-CardHub-card-hub\assets")
STAGING = ROOT / "assets/cards/gauderio/full_regen_raw"
FINAL = ROOT / "assets/cards/gauderio/final"
REF = ROOT / "assets/cards/reference_crops"
SHOT = ROOT / "docs/screenshots/alpha/gauderio/full_regen_review"
REDRAW7 = ROOT / "assets/cards/gauderio/redraw_ai/ouros_7.png"
HASH7 = FINAL / "ouros/_ouros_7_source_hash.txt"

W, H = 280, 430
PAPER = (252, 246, 232)
INK = {
	"ouros": (168, 120, 42),
	"copas": (178, 42, 50),
	"espadas": (40, 85, 150),
}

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


def normalize(src: Path, dst: Path) -> None:
	im = Image.open(src).convert("RGB")
	tw, th = W * 2, H * 2
	scale = max(tw / im.width, th / im.height)
	nw, nh = int(im.width * scale), int(im.height * scale)
	im = im.resize((nw, nh), Image.Resampling.LANCZOS)
	left, top = (nw - tw) // 2, (nh - th) // 2
	im = im.crop((left, top, left + tw, top + th)).resize((W, H), Image.Resampling.LANCZOS)
	dst.parent.mkdir(parents=True, exist_ok=True)
	im.save(dst, optimize=True)


def find_raw(suit: str, rank: int) -> Path | None:
	names = [
		STAGING / f"fullregen_{suit}_{rank}.png",
		CURSOR / f"fullregen_{suit}_{rank}.png",
		CURSOR / f"ai_{suit}_{rank}.png",
	]
	for p in names:
		if p.exists():
			return p
	return None


def import_all() -> list[str]:
	STAGING.mkdir(parents=True, exist_ok=True)
	done: list[str] = []
	missing: list[str] = []
	for suit in SUITS:
		for r in RANKS:
			raw = find_raw(suit, r)
			if raw is None:
				missing.append(f"{suit}_{r}")
				continue
			staged = STAGING / f"fullregen_{suit}_{r}.png"
			if raw.resolve() != staged.resolve():
				shutil.copyfile(raw, staged)
			out = FINAL / suit / f"{suit}_{r}.png"
			normalize(staged, out)
			done.append(f"{suit}_{r}")
			print("imported", suit, r, "from", raw.name)
	if missing:
		print("MISSING:", ", ".join(missing))
	return done


def sync_ouros7() -> None:
	src = FINAL / "ouros/ouros_7.png"
	if not src.exists():
		return
	shutil.copyfile(src, REDRAW7)
	digest = sha(src)
	HASH7.write_text(digest + "\n", encoding="utf-8")
	print("synced ouros_7", digest[:16])


def build_shots() -> None:
	SHOT.mkdir(parents=True, exist_ok=True)
	cw, ch = 140, 215
	gap = 10

	for suit in SUITS:
		grid = Image.new("RGB", (gap + 5 * (cw + gap), gap + 2 * (ch + gap) + 40), (16, 48, 34))
		d = ImageDraw.Draw(grid)
		d.text((gap, 10), f"{suit.capitalize()} — full regen (IA do zero)", fill=(240, 230, 200), font=font(14, False))
		for i, r in enumerate(RANKS):
			path = FINAL / suit / f"{suit}_{r}.png"
			if not path.exists():
				continue
			row, col = divmod(i, 5)
			im = Image.open(path).convert("RGB").resize((cw, ch), Image.Resampling.LANCZOS)
			grid.paste(im, (gap + col * (cw + gap), 40 + gap + row * (ch + gap)))
		grid.save(SHOT / f"{suit}_regen_grid.png", optimize=True)

		## before (reference crop) × after (regen)
		ba = Image.new("RGB", (gap + 5 * (cw + 8), 2 * (ch + 40) + 24), (16, 42, 30))
		db = ImageDraw.Draw(ba)
		db.text((gap, 6), f"{suit} — REF layout  →  REGEN IA", fill=(240, 230, 200), font=font(13, False))
		sample = [1, 3, 7, 10, 12]
		for i, r in enumerate(sample):
			ref = Image.open(REF / f"{suit}_{r}.png").convert("RGB").resize((cw, ch), Image.Resampling.LANCZOS)
			aft = Image.open(FINAL / suit / f"{suit}_{r}.png").convert("RGB").resize((cw, ch), Image.Resampling.LANCZOS)
			x = gap + i * (cw + 8)
			ba.paste(ref, (x, 32))
			ba.paste(aft, (x, 32 + ch + 28))
			db.text((x + 4, 32 + ch + 4), f"{r}", fill=(200, 190, 160), font=font(11, False))
		ba.save(SHOT / f"{suit}_before_after.png", optimize=True)

	hand = Image.new("RGB", (900, 360), (14, 64, 38))
	dh = ImageDraw.Draw(hand)
	dh.text((20, 16), "Hand — full regen", fill=(240, 230, 200), font=font(14, False))
	for i, (suit, r) in enumerate([("ouros", 7), ("copas", 3), ("espadas", 1), ("ouros", 10), ("espadas", 11)]):
		hand.paste(
			Image.open(FINAL / suit / f"{suit}_{r}.png").convert("RGB").resize((140, 215), Image.Resampling.LANCZOS),
			(30 + i * 170, 70),
		)
	hand.save(SHOT / "hand_preview_regen.png", optimize=True)

	table = Image.new("RGB", (1180, 360), (14, 64, 38))
	dt = ImageDraw.Draw(table)
	dt.text((20, 14), "Table — full regen Ouros/Copas/Espadas", fill=(240, 230, 200), font=font(14, False))
	i = 0
	for suit in SUITS:
		for r in [1, 3, 7, 10]:
			table.paste(
				Image.open(FINAL / suit / f"{suit}_{r}.png").convert("RGB").resize((90, 138), Image.Resampling.LANCZOS),
				(24 + i * 96, 70),
			)
			i += 1
	table.save(SHOT / "table_preview_regen.png", optimize=True)

	mob = Image.new("RGB", (390, 844), (12, 52, 32))
	dm = ImageDraw.Draw(mob)
	dm.text((16, 20), "Mobile — full regen", fill=(240, 230, 200), font=font(14, False))
	cards = [("ouros", 3), ("copas", 7), ("espadas", 2), ("ouros", 12), ("copas", 10), ("espadas", 11)]
	pos = [(20, 60), (205, 60), (20, 280), (205, 280), (20, 500), (205, 500)]
	for (suit, r), p in zip(cards, pos):
		mob.paste(
			Image.open(FINAL / suit / f"{suit}_{r}.png").convert("RGB").resize((160, 246), Image.Resampling.LANCZOS),
			p,
		)
	mob.save(SHOT / "mobile_preview_regen.png", optimize=True)
	print("shots ->", SHOT)


def main() -> None:
	done = import_all()
	if "ouros_7" in done:
		sync_ouros7()
	if len(done) == 30:
		build_shots()
		print("DONE — 30/30 imported")
	else:
		print(f"PARTIAL — {len(done)}/30; shots skipped until complete")


if __name__ == "__main__":
	main()
