"""Compara variações do 7 de Ouros e atualiza previews."""
from __future__ import annotations

import hashlib
import shutil
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(r"D:\CardHub\card-hub")
CURSOR = Path(r"C:\Users\danie\.cursor\projects\d-CardHub-card-hub\assets")
AI = ROOT / "assets/cards/gauderio/redraw_ai"
SHOT = ROOT / "docs/screenshots/alpha/gauderio/redraw_ai_pilot/refine_7oros"
ARCHIVE = AI / "refine_7oros"
W, H = 280, 430

OPTIONS = [
	("a", "7oros_option_a.png"),
	("b", "7oros_option_b.png"),
	("c", "7oros_option_c.png"),
]

OTHERS = [
	"espadas_1.png",
	"copas_1.png",
	"copas_10.png",
	"espadas_11.png",
	"bastos_12.png",
	"back.png",
]


def font(sz: int):
	for n in ("segoeui.ttf", "arial.ttf"):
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
	left = (nw - tw) // 2
	top = (nh - th) // 2
	im = im.crop((left, top, left + tw, top + th)).resize((W, H), Image.Resampling.LANCZOS)
	dst.parent.mkdir(parents=True, exist_ok=True)
	im.save(dst, optimize=True)


def sha(path: Path) -> str:
	return hashlib.sha256(path.read_bytes()).hexdigest().upper()


def main(chosen: str = "b") -> None:
	SHOT.mkdir(parents=True, exist_ok=True)
	ARCHIVE.mkdir(parents=True, exist_ok=True)

	# hashes before (others must stay identical)
	before = {}
	hash_file = SHOT / "_hashes_before.txt"
	if hash_file.exists():
		for line in hash_file.read_text(encoding="utf-8").splitlines():
			parts = line.strip().split()
			if len(parts) == 2:
				before[parts[0]] = parts[1]

	for key, src_name in OPTIONS:
		src = CURSOR / src_name
		if not src.exists():
			raise SystemExit(f"missing {src}")
		# full-res copy to screenshots with required names
		shutil.copyfile(src, SHOT / src_name)
		normalize(src, ARCHIVE / f"ouros_7_option_{key}.png")
		normalize(src, SHOT / f"_norm_{key}.png")
		print("option", key, src.size if hasattr(src, "size") else "ok")

	# comparison: current | A | B | C  (+ game size row for chosen)
	cw, ch = 130, 200
	gap = 12
	labels = ["atual", "A", "B", "C"]
	imgs = [Image.open(AI / "ouros_7.png").convert("RGB").resize((cw, ch), Image.Resampling.LANCZOS)]
	for key, _ in OPTIONS:
		imgs.append(Image.open(SHOT / f"_norm_{key}.png").convert("RGB").resize((cw, ch), Image.Resampling.LANCZOS))
	canvas = Image.new("RGB", (gap + 4 * (cw + gap), ch + 80), (18, 44, 32))
	d = ImageDraw.Draw(canvas)
	d.text((gap, 8), "7 de Ouros — atual vs opcoes A/B/C (refine)", fill=(240, 230, 200), font=font(14))
	for i, im in enumerate(imgs):
		x = gap + i * (cw + gap)
		canvas.paste(im, (x, 36))
		d.text((x + 40, 36 + ch + 8), labels[i], fill=(220, 210, 180), font=font(16))
	canvas.save(SHOT / "7oros_comparison.png", optimize=True)

	# apply chosen to active pack
	chosen_src = ARCHIVE / f"ouros_7_option_{chosen}.png"
	shutil.copyfile(chosen_src, AI / "ouros_7.png")
	print("applied option", chosen, "-> ouros_7.png")

	# hand + mobile updated
	felt = Image.new("RGB", (720, 360), (16, 70, 40))
	df = ImageDraw.Draw(felt)
	df.text((20, 16), f"Hand preview updated — 7 Ouros opcao {chosen.upper()}", fill=(240, 230, 200), font=font(15))
	for i, stem in enumerate(["espadas_1", "ouros_7", "copas_10"]):
		card = Image.open(AI / f"{stem}.png").convert("RGB").resize((150, 230), Image.Resampling.LANCZOS)
		felt.paste(card, (60 + i * 200, 70))
	felt.save(SHOT / "hand_preview_updated.png", optimize=True)

	mob = Image.new("RGB", (390, 844), (12, 52, 32))
	dm = ImageDraw.Draw(mob)
	dm.text((16, 24), f"Mobile — 7 Ouros {chosen.upper()}", fill=(240, 230, 200), font=font(15))
	pilots = ["espadas_1", "ouros_7", "copas_1", "copas_10", "espadas_11", "bastos_12"]
	pos = [(28, 90), (210, 90), (28, 340), (210, 340), (28, 590), (210, 590)]
	for i, stem in enumerate(pilots):
		card = Image.open(AI / f"{stem}.png").convert("RGB").resize((150, 230), Image.Resampling.LANCZOS)
		mob.paste(card, pos[i])
	mob.save(SHOT / "mobile_preview_updated.png", optimize=True)

	# verify others unchanged
	after_ok = True
	lines = []
	for name in OTHERS:
		p = AI / name
		h = sha(p)
		prev = before.get(name, "")
		same = (prev == h) if prev else True
		if prev and not same:
			after_ok = False
		lines.append(f"{name} {'SAME' if same else 'CHANGED'} {h}")
	(SHOT / "_hashes_after.txt").write_text("\n".join(lines) + f"\nothers_unchanged={after_ok}\n", encoding="utf-8")
	print("others_unchanged", after_ok)

	# cleanup temp norms in shot
	for key, _ in OPTIONS:
		tmp = SHOT / f"_norm_{key}.png"
		if tmp.exists():
			tmp.unlink()


if __name__ == "__main__":
	main("c")
