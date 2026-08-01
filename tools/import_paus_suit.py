"""Importa fullregen Paus → final/paus/ + galerias QA."""
from __future__ import annotations

import hashlib
import shutil
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(r"D:\CardHub\card-hub")
CURSOR = Path(r"C:\Users\danie\.cursor\projects\d-CardHub-card-hub\assets")
STAGING = ROOT / "assets/cards/gauderio/full_regen_raw/paus"
FINAL = ROOT / "assets/cards/gauderio/final/paus"
REF = ROOT / "assets/cards/reference_crops"
SHOT = ROOT / "docs/screenshots/alpha/gauderio/final_deck/paus"

W, H = 280, 430
RANKS = (1, 2, 3, 4, 5, 6, 7, 10, 11, 12)
# prefer v2 when present
PREFERRED = {7: "fullregen_paus_7_v4.png"}


def sha(path: Path) -> str:
	return hashlib.sha256(path.read_bytes()).hexdigest().upper()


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


def find_raw(rank: int) -> Path | None:
	names = []
	if rank in PREFERRED:
		names.append(CURSOR / PREFERRED[rank])
		names.append(STAGING / PREFERRED[rank])
	names += [
		CURSOR / f"fullregen_paus_{rank}.png",
		STAGING / f"fullregen_paus_{rank}.png",
		CURSOR / f"fullregen_paus_{rank}_v2.png",
	]
	for p in names:
		if p.exists():
			return p
	return None


def grid(paths: list[Path], cols: int, cell: tuple[int, int], pad: int = 12, labels: list[str] | None = None) -> Image.Image:
	cw, ch = cell
	rows = (len(paths) + cols - 1) // cols
	canvas = Image.new("RGB", (cols * (cw + pad) + pad, rows * (ch + pad + 18) + pad), (34, 48, 36))
	draw = ImageDraw.Draw(canvas)
	try:
		fnt = ImageFont.truetype("segoeui.ttf", 14)
	except OSError:
		fnt = ImageFont.load_default()
	for i, p in enumerate(paths):
		r, c = divmod(i, cols)
		x = pad + c * (cw + pad)
		y = pad + r * (ch + pad + 18)
		im = Image.open(p).convert("RGB").resize((cw, ch), Image.Resampling.LANCZOS)
		canvas.paste(im, (x, y))
		lab = labels[i] if labels else p.stem
		draw.text((x, y + ch + 2), lab, fill=(230, 220, 200), font=fnt)
	return canvas


def build_galleries() -> None:
	SHOT.mkdir(parents=True, exist_ok=True)
	finals = [FINAL / f"paus_{r}.png" for r in RANKS]
	refs = [REF / f"bastos_{r}.png" for r in RANKS]

	grid(finals, 5, (140, 215)).save(SHOT / "paus_full_grid.png")
	grid([FINAL / f"paus_{r}.png" for r in (1, 2, 3, 4, 5, 6, 7)], 4, (140, 215)).save(SHOT / "paus_numeric_cards.png")
	grid([FINAL / f"paus_{r}.png" for r in (10, 11, 12)], 3, (180, 276)).save(SHOT / "paus_figures.png")

	# original vs final pairs
	pairs: list[Path] = []
	labels: list[str] = []
	tmp = SHOT / "_pairs"
	tmp.mkdir(exist_ok=True)
	pair_imgs = []
	for r in RANKS:
		a = Image.open(REF / f"bastos_{r}.png").convert("RGB").resize((140, 215), Image.Resampling.LANCZOS)
		b = Image.open(FINAL / f"paus_{r}.png").convert("RGB").resize((140, 215), Image.Resampling.LANCZOS)
		row = Image.new("RGB", (140 * 2 + 8, 215), (40, 40, 40))
		row.paste(a, (0, 0))
		row.paste(b, (148, 0))
		pp = tmp / f"pair_{r}.png"
		row.save(pp)
		pair_imgs.append(pp)
		labels.append(f"{r} ref|final")
	grid(pair_imgs, 5, (288, 215), labels=labels).save(SHOT / "paus_original_vs_final.png")

	# hand / table / mobile previews
	hand_ranks = [1, 7, 12]
	hand = Image.new("RGB", (520, 320), (18, 72, 42))
	for i, r in enumerate(hand_ranks):
		im = Image.open(FINAL / f"paus_{r}.png").convert("RGB").resize((150, 230), Image.Resampling.LANCZOS)
		hand.paste(im, (30 + i * 160, 40))
	hand.save(SHOT / "paus_hand_preview.png")

	table = Image.new("RGB", (720, 420), (14, 58, 34))
	d = ImageDraw.Draw(table)
	d.ellipse([80, 40, 640, 380], fill=(16, 90, 48))
	for i, r in enumerate([10, 11, 7]):
		im = Image.open(FINAL / f"paus_{r}.png").convert("RGB").resize((120, 184), Image.Resampling.LANCZOS)
		table.paste(im, (200 + i * 130, 110))
	table.save(SHOT / "paus_table_preview.png")

	mobile = Image.new("RGB", (780, 360), (10, 40, 28))
	for i, r in enumerate(RANKS):
		im = Image.open(FINAL / f"paus_{r}.png").convert("RGB").resize((68, 104), Image.Resampling.LANCZOS)
		mobile.paste(im, (18 + i * 76, 120))
	mobile.save(SHOT / "paus_mobile_preview.png")


def main() -> None:
	STAGING.mkdir(parents=True, exist_ok=True)
	FINAL.mkdir(parents=True, exist_ok=True)
	hashes = {}
	missing = []
	for r in RANKS:
		src = find_raw(r)
		if src is None:
			missing.append(r)
			continue
		staged = STAGING / f"fullregen_paus_{r}.png"
		shutil.copy2(src, staged)
		dst = FINAL / f"paus_{r}.png"
		normalize(staged, dst)
		hashes[f"paus_{r}"] = sha(dst)
		print("OK", r, src.name, hashes[f"paus_{r}"][:12])
	if missing:
		raise SystemExit(f"missing ranks: {missing}")
	# forbid 8/9
	for bad in (8, 9):
		p = FINAL / f"paus_{bad}.png"
		if p.exists():
			p.unlink()
	build_galleries()
	meta = ROOT / "docs/overnight/paus_import_hashes.json"
	meta.write_text(__import__("json").dumps({"count": len(hashes), "hashes": hashes}, indent=2), encoding="utf-8")
	print("DONE", len(hashes), "galleries ->", SHOT)


if __name__ == "__main__":
	main()
