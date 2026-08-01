"""Limpeza LOCAL dos índices a partir de `_index_before`.

Remove só o pipzinho sob o número via máscara de tinta + inpaint,
sem retângulos e sem regenerar a carta.
"""
from __future__ import annotations

import hashlib
import shutil
from pathlib import Path

import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(r"D:\CardHub\card-hub")
FINAL = ROOT / "assets/cards/gauderio/final"
BEFORE = FINAL / "_index_before"
SHOT = ROOT / "docs/screenshots/alpha/gauderio/index_cleanup_fix"
REDRAW7 = ROOT / "assets/cards/gauderio/redraw_ai/ouros_7.png"
DBG = FINAL / "espadas" / "source" / "layout_debug"

W, H = 280, 430
SUITS = ("ouros", "copas", "espadas")
RANKS = (1, 2, 3, 4, 5, 6, 7, 10, 11, 12)

## Caixas do pip (dentro da moldura, ABAIXO do número TL / espelho BR)
TL_BOX = (18, 50, 58, 96)  ## x0,y0,x1,y1
BR_BOX = (W - 62, H - 102, W - 18, H - 50)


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


def is_paper(rgb: np.ndarray, loose: bool = False) -> np.ndarray:
	r = rgb[:, :, 0].astype(np.int16)
	g = rgb[:, :, 1].astype(np.int16)
	b = rgb[:, :, 2].astype(np.int16)
	if loose:
		return (r > 228) & (g > 220) & (b > 200) & (np.abs(r - g) < 28) & (np.abs(g - b) < 36)
	return (
		((np.abs(r - 252) < 24) & (np.abs(g - 246) < 24) & (np.abs(b - 232) < 30))
		| ((r > 236) & (g > 230) & (b > 212) & (np.abs(r - g) < 20) & (np.abs(g - b) < 28))
	)


def sample_card_paper(rgb: np.ndarray) -> tuple[int, int, int]:
	## amostra longe dos cantos (fundo limpo real)
	patches = [
		rgb[28:48, 90:140],
		rgb[180:210, 110:160],
		rgb[90:120, 180:230],
	]
	vals = []
	for p in patches:
		pm = is_paper(p)
		if pm.sum() > 10:
			vals.append(p[pm])
	if not vals:
		return (252, 246, 232)
	med = np.median(np.concatenate(vals, axis=0), axis=0)
	return (int(med[0]), int(med[1]), int(med[2]))


def pip_mask_box(
	rgb: np.ndarray,
	box: tuple[int, int, int, int],
	number_box: tuple[int, int, int, int] | None = None,
	paper_rgb: tuple[int, int, int] | None = None,
) -> np.ndarray:
	x0, y0, x1, y1 = box
	h, w = rgb.shape[:2]
	mask = np.zeros((h, w), np.uint8)
	roi = rgb[y0:y1, x0:x1]
	## tinta do pip (não-papel)
	ink = (~is_paper(roi, loose=True)).astype(np.uint8) * 255
	if ink.max() == 0:
		return mask
	ink = cv2.morphologyEx(ink, cv2.MORPH_CLOSE, np.ones((5, 5), np.uint8), iterations=2)
	ink = cv2.morphologyEx(ink, cv2.MORPH_OPEN, np.ones((2, 2), np.uint8), iterations=1)
	## halo amplo para antialias/ghost — só ao redor do pip, não a caixa toda
	core = cv2.dilate(ink, np.ones((7, 7), np.uint8), iterations=2)
	if paper_rgb is not None:
		pr, pg, pb = paper_rgb
		d = (
			np.abs(roi[:, :, 0].astype(np.int16) - pr)
			+ np.abs(roi[:, :, 1].astype(np.int16) - pg)
			+ np.abs(roi[:, :, 2].astype(np.int16) - pb)
		)
		ghost = ((d > 5) & (core > 0)).astype(np.uint8) * 255
		ink = cv2.bitwise_or(ink, ghost)
	ink = cv2.dilate(ink, np.ones((3, 3), np.uint8), iterations=1)
	if int(ink.sum() // 255) < 8:
		return mask
	mask[y0:y1, x0:x1] = ink
	if number_box is not None:
		nx0, ny0, nx1, ny1 = number_box
		num = (~is_paper(rgb[ny0:ny1, nx0:nx1], loose=True)).astype(np.uint8) * 255
		num = cv2.dilate(num, np.ones((3, 3), np.uint8), iterations=2)
		num_full = np.zeros((h, w), np.uint8)
		num_full[ny0:ny1, nx0:nx1] = num
		mask[num_full > 0] = 0
	return mask


def fill_pip_with_paper(rgb: np.ndarray, mask: np.ndarray, paper: tuple[int, int, int]) -> np.ndarray:
	"""Preenchimento sólido do pip (sem feather longo — evita mancha)."""
	out = rgb.copy()
	if mask.max() == 0:
		return out
	pr, pg, pb = paper
	out[mask > 0] = (pr, pg, pb)
	## 1px de suavização só na borda da máscara
	edge = cv2.dilate(mask, np.ones((3, 3), np.uint8), iterations=1)
	edge = cv2.subtract(edge, mask)
	if edge.max():
		blurred = cv2.GaussianBlur(out, (3, 3), 0)
		out[edge > 0] = blurred[edge > 0]
	return out


def clean_indices(bgr: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
	"""bgr = carta ORIGINAL com pip (_index_before)."""
	rgb = cv2.cvtColor(bgr, cv2.COLOR_BGR2RGB)
	h, w = rgb.shape[:2]
	paper = sample_card_paper(rgb)
	num_tl = (16, 8, 62, 49)
	num_br = (w - 66, h - 49, w - 14, h - 8)

	## Máscara = tinta na caixa do pip na carta ORIGINAL, exceto o número
	m_tl = pip_mask_box(rgb, TL_BOX, number_box=num_tl, paper_rgb=paper)
	m_br = pip_mask_box(rgb, BR_BOX, number_box=num_br, paper_rgb=paper)

	## Extra: qualquer componente de tinta na caixa cujo centro NÃO é o número
	for box, num_box, from_top in ((TL_BOX, num_tl, True), (BR_BOX, num_br, False)):
		x0, y0, x1, y1 = box
		nx0, ny0, nx1, ny1 = num_box
		ink = (~is_paper(rgb[y0:y1, x0:x1], loose=True)).astype(np.uint8) * 255
		if ink.max() == 0:
			continue
		n, labels, stats, cents = cv2.connectedComponentsWithStats(ink, 8)
		extra = np.zeros_like(ink)
		for i in range(1, n):
			cy = float(cents[i][1]) + y0
			bx = stats[i, cv2.CC_STAT_LEFT] + x0
			by = stats[i, cv2.CC_STAT_TOP] + y0
			bw = stats[i, cv2.CC_STAT_WIDTH]
			bh = stats[i, cv2.CC_STAT_HEIGHT]
			overlap = not (bx + bw < nx0 or bx > nx1 or by + bh < ny0 or by > ny1)
			is_number = overlap and ((cy <= ny1 + 1) if from_top else (cy >= ny0 - 1))
			if not is_number:
				extra[labels == i] = 255
		if extra.max():
			full = np.zeros((h, w), np.uint8)
			full[y0:y1, x0:x1] = cv2.dilate(extra, np.ones((5, 5), np.uint8), iterations=2)
			## protege número
			num = (~is_paper(rgb[ny0:ny1, nx0:nx1], loose=True)).astype(np.uint8) * 255
			num = cv2.dilate(num, np.ones((3, 3), np.uint8), iterations=2)
			full[ny0:ny1, nx0:nx1][num > 0] = 0
			if from_top:
				m_tl = cv2.bitwise_or(m_tl, full)
			else:
				m_br = cv2.bitwise_or(m_br, full)

	mask = cv2.bitwise_or(m_tl, m_br)
	out = fill_pip_with_paper(rgb, mask, paper) if mask.max() else rgb.copy()

	## Varredura final na bolsa do pip (número termina ~y49 / espelho BR)
	pr, pg, pb = paper
	for x0, y0, x1, y1, protect_top in (
		(*TL_BOX, True),
		(*BR_BOX, False),
	):
		roi = out[y0:y1, x0:x1].copy()
		bad = ~is_paper(roi, loose=True)
		if protect_top:
			## se a caixa invadiu o número, preserve as primeiras linhas
			keep = max(0, 50 - y0)
			if keep:
				bad[:keep, :] = False
		else:
			keep = max(0, y1 - (h - 50))
			if keep:
				bad[-keep:, :] = False
		if not bad.any():
			continue
		roi[bad] = (pr, pg, pb)
		out[y0:y1, x0:x1] = roi
		mm = np.zeros((h, w), np.uint8)
		mm[y0:y1, x0:x1][bad] = 255
		mask = cv2.bitwise_or(mask, mm)

	return cv2.cvtColor(out, cv2.COLOR_RGB2BGR), mask


def body_unchanged(before: np.ndarray, after: np.ndarray) -> bool:
	## fora das caixas de índice, diferença média deve ser ~0
	diff = np.abs(before.astype(np.int16) - after.astype(np.int16)).mean(axis=2)
	protect = np.ones(diff.shape, bool)
	x0, y0, x1, y1 = TL_BOX
	protect[y0 - 2 : y1 + 2, x0 - 2 : x1 + 2] = False
	x0, y0, x1, y1 = BR_BOX
	protect[y0 - 2 : y1 + 2, x0 - 2 : x1 + 2] = False
	return float(diff[protect].mean()) < 0.15


def process_all() -> None:
	DBG.mkdir(parents=True, exist_ok=True)
	bad = []
	for suit in SUITS:
		for r in RANKS:
			src = BEFORE / suit / f"{suit}_{r}.png"
			dst = FINAL / suit / f"{suit}_{r}.png"
			bgr = cv2.imread(str(src))
			out, mask = clean_indices(bgr)
			if not body_unchanged(bgr, out):
				bad.append(f"{suit}_{r}")
			cv2.imwrite(str(dst), out, [cv2.IMWRITE_PNG_COMPRESSION, 3])
			rgb = cv2.cvtColor(out, cv2.COLOR_BGR2RGB)
			x0, y0, x1, y1 = TL_BOX
			zone = rgb[y0:y1, x0:x1]
			std = float(zone.std())
			ink_left = int((~is_paper(zone)).sum())
			print(f"{suit}_{r} mask={(mask>0).sum()} zone_std={std:.2f} ink_left={ink_left} body_ok={suit+'_'+str(r) not in bad}")
			if suit == "ouros" and r == 3:
				dbg = bgr.copy()
				dbg[mask > 0] = (0, 0, 255)
				cv2.imwrite(str(DBG / "index_mask_ouros3.png"), dbg)
	if bad:
		print("WARN body changed:", bad)


def sync_ouros7() -> None:
	shutil.copyfile(FINAL / "ouros" / "ouros_7.png", REDRAW7)
	assert sha(FINAL / "ouros" / "ouros_7.png") == sha(REDRAW7)
	print("synced ouros_7")


def build_shots() -> None:
	SHOT.mkdir(parents=True, exist_ok=True)
	cw, ch = 150, 230
	gap = 14
	for suit in SUITS:
		panel = Image.new("RGB", (gap + 4 * (cw * 2 + 18 + gap), ch + 72), (16, 42, 30))
		d = ImageDraw.Draw(panel)
		d.text((gap, 8), f"{suit.upper()} — limpeza local do pip (antes × depois)", fill=(240, 230, 200), font=font(13, False))
		for i, r in enumerate([1, 3, 7, 10]):
			before = Image.open(BEFORE / suit / f"{suit}_{r}.png").convert("RGB").resize((cw, ch), Image.Resampling.LANCZOS)
			after = Image.open(FINAL / suit / f"{suit}_{r}.png").convert("RGB").resize((cw, ch), Image.Resampling.LANCZOS)
			x = gap + i * (cw * 2 + 18 + gap)
			panel.paste(before, (x, 36))
			panel.paste(after, (x + cw + 10, 36))
			d.text((x + 6, 36 + ch + 6), "antes", fill=(200, 190, 160), font=font(11, False))
			d.text((x + cw + 16, 36 + ch + 6), "depois", fill=(200, 190, 160), font=font(11, False))
		panel.save(SHOT / f"{suit}_before_after.png", optimize=True)

	cw2, ch2 = 110, 169
	grid = Image.new("RGB", (gap + 10 * (cw2 + 6), gap + 3 * (ch2 + 8) + 40), (16, 48, 34))
	dg = ImageDraw.Draw(grid)
	dg.text((gap, 10), "Indices limpos — Ouros / Copas / Espadas", fill=(240, 230, 200), font=font(14, False))
	for row, suit in enumerate(SUITS):
		for i, r in enumerate(RANKS):
			im = Image.open(FINAL / suit / f"{suit}_{r}.png").convert("RGB").resize((cw2, ch2), Image.Resampling.LANCZOS)
			grid.paste(im, (gap + i * (cw2 + 6), 40 + row * (ch2 + 8)))
	grid.save(SHOT / "full_grid_clean_indices.png", optimize=True)

	hand = Image.new("RGB", (900, 360), (14, 64, 38))
	dh = ImageDraw.Draw(hand)
	dh.text((20, 16), "Hand — indices limpos (local)", fill=(240, 230, 200), font=font(14, False))
	for i, (suit, r) in enumerate([("ouros", 7), ("copas", 3), ("espadas", 10), ("ouros", 1), ("espadas", 7)]):
		hand.paste(
			Image.open(FINAL / suit / f"{suit}_{r}.png").convert("RGB").resize((140, 215), Image.Resampling.LANCZOS),
			(30 + i * 170, 70),
		)
	hand.save(SHOT / "hand_preview_clean_indices.png", optimize=True)

	mob = Image.new("RGB", (390, 844), (12, 52, 32))
	dm = ImageDraw.Draw(mob)
	dm.text((16, 20), "Mobile — indices limpos", fill=(240, 230, 200), font=font(14, False))
	cards = [("ouros", 3), ("copas", 7), ("espadas", 1), ("ouros", 10), ("copas", 12), ("espadas", 11)]
	pos = [(20, 60), (205, 60), (20, 280), (205, 280), (20, 500), (205, 500)]
	for (suit, r), p in zip(cards, pos):
		mob.paste(
			Image.open(FINAL / suit / f"{suit}_{r}.png").convert("RGB").resize((160, 246), Image.Resampling.LANCZOS),
			p,
		)
	mob.save(SHOT / "mobile_preview_clean_indices.png", optimize=True)


def refresh_suit_previews() -> None:
	for suit in SUITS:
		shot = ROOT / "docs/screenshots/alpha/gauderio/final_deck" / suit
		if not shot.exists():
			continue
		cw, ch = 140, 215
		gap = 10
		grid = Image.new("RGB", (gap + 5 * (cw + gap), gap + 2 * (ch + gap) + 36), (16, 48, 34))
		d = ImageDraw.Draw(grid)
		d.text((gap, 10), f"{suit.capitalize()} — indices limpos", fill=(240, 230, 200), font=font(14, False))
		for i, r in enumerate(RANKS):
			row, col = divmod(i, 5)
			im = Image.open(FINAL / suit / f"{suit}_{r}.png").convert("RGB").resize((cw, ch), Image.Resampling.LANCZOS)
			grid.paste(im, (gap + col * (cw + gap), 36 + gap + row * (ch + gap)))
		grid.save(shot / f"{suit}_full_grid.png", optimize=True)
		hand = Image.new("RGB", (720, 360), (14, 64, 38))
		dh = ImageDraw.Draw(hand)
		dh.text((20, 16), f"Hand — {suit}", fill=(240, 230, 200), font=font(14, False))
		for i, r in enumerate([1, 7, 10]):
			hand.paste(
				Image.open(FINAL / suit / f"{suit}_{r}.png").convert("RGB").resize((150, 230), Image.Resampling.LANCZOS),
				(60 + i * 200, 70),
			)
		hand.save(shot / f"{suit}_hand_preview.png", optimize=True)
		table = Image.new("RGB", (1180, 360), (14, 64, 38))
		dt = ImageDraw.Draw(table)
		dt.text((20, 14), f"Table — {suit}", fill=(240, 230, 200), font=font(14, False))
		for i, r in enumerate(RANKS):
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


def main() -> None:
	assert (BEFORE / "ouros" / "ouros_3.png").exists()
	process_all()
	sync_ouros7()
	build_shots()
	refresh_suit_previews()
	print("DONE")


if __name__ == "__main__":
	main()
