"""Extrai coordenadas relativas do upstream spanish-playing-cards-svg.

Classificação: referência técnica de composição; nenhum asset no produto final.
Método: ler cada SVG → amostrar paths coloridos → nuvem de pontos → picos (centros).
Ranks 8 e 9 são ignorados (Truco Gaudério).
"""
from __future__ import annotations

import json
import math
import re
import subprocess
from pathlib import Path

import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFont
import xml.etree.ElementTree as ET

ROOT = Path(r"D:\CardHub\card-hub")
RESEARCH = ROOT / "references" / "spanish_svg_layout"
REPO = RESEARCH / "upstream_spanish-playing-cards-svg"
OUT_JSON = RESEARCH / "layout_manifest.json"
OUT_GUIDES = RESEARCH / "guides"
OUT_RASTERS = RESEARCH / "point_clouds"  ## debug técnico, não arte de jogo
README = RESEARCH / "README.md"

SUIT_FILES = {"coins": "ouros", "cups": "copas", "swords": "espadas", "clubs": "bastos"}
GAUDERIO_RANKS = {1, 2, 3, 4, 5, 6, 7, 10, 11, 12}
NUM_RE = re.compile(r"[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?")


def local_name(tag: str) -> str:
	return tag.rsplit("}", 1)[-1] if "}" in tag else tag


def parse_viewbox(root: ET.Element) -> tuple[float, float, float, float]:
	vb = root.get("viewBox")
	if vb:
		parts = [float(x) for x in re.split(r"[\s,]+", vb.strip()) if x]
		if len(parts) == 4:
			return parts[0], parts[1], parts[2], parts[3]
	return 0.0, 0.0, 66.56, 102.08


def parse_fill(style: str | None, fill_attr: str | None) -> tuple[int, int, int] | None:
	raw = fill_attr
	if style:
		m = re.search(r"fill:\s*([^;]+)", style)
		if m:
			raw = m.group(1).strip()
	if not raw or raw in ("none", "transparent"):
		return None
	raw = raw.strip()
	if raw.startswith("#") and len(raw) >= 7:
		h = raw[1:7]
		return int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16)
	return None


def is_paper(rgb: tuple[int, int, int] | None) -> bool:
	if rgb is None:
		return True
	r, g, b = rgb
	return r > 230 and g > 230 and b > 230


def path_points(d: str, step: int = 10) -> list[tuple[float, float]]:
	tokens = re.findall(r"[MmLlHhVvCcSsQqTtAaZz]|[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?", d)
	pts: list[tuple[float, float]] = []
	i = 0
	cx = cy = sx = sy = 0.0
	cmd = "M"

	def take(n: int) -> list[float]:
		nonlocal i
		vals = []
		for _ in range(n):
			if i >= len(tokens) or re.match(r"[A-Za-z]", tokens[i]):
				break
			vals.append(float(tokens[i]))
			i += 1
		return vals

	while i < len(tokens):
		t = tokens[i]
		if re.match(r"[A-Za-z]", t):
			cmd = t
			i += 1
			if cmd in "Zz":
				cx, cy = sx, sy
				continue
		if cmd in "Mm":
			while True:
				vals = take(2)
				if len(vals) < 2:
					break
				x, y = vals
				if cmd == "m":
					x += cx
					y += cy
				cx, cy = x, y
				sx, sy = x, y
				pts.append((cx, cy))
				cmd = "l" if cmd == "m" else "L"
		elif cmd in "Ll":
			while True:
				vals = take(2)
				if len(vals) < 2:
					break
				x, y = vals
				if cmd == "l":
					x += cx
					y += cy
				cx, cy = x, y
				pts.append((cx, cy))
		elif cmd in "Hh":
			while True:
				vals = take(1)
				if not vals:
					break
				cx = vals[0] + (cx if cmd == "h" else 0) if cmd == "h" else vals[0]
				pts.append((cx, cy))
		elif cmd in "Vv":
			while True:
				vals = take(1)
				if not vals:
					break
				cy = vals[0] + (cy if cmd == "v" else 0) if cmd == "v" else vals[0]
				pts.append((cx, cy))
		elif cmd in "Cc":
			while True:
				vals = take(6)
				if len(vals) < 6:
					break
				if cmd == "c":
					x1, y1 = vals[0] + cx, vals[1] + cy
					x2, y2 = vals[2] + cx, vals[3] + cy
					x, y = vals[4] + cx, vals[5] + cy
				else:
					x1, y1, x2, y2, x, y = vals
				for k in (0.35, 0.7, 1.0):
					ox = (1 - k) ** 3 * cx + 3 * (1 - k) ** 2 * k * x1 + 3 * (1 - k) * k**2 * x2 + k**3 * x
					oy = (1 - k) ** 3 * cy + 3 * (1 - k) ** 2 * k * y1 + 3 * (1 - k) * k**2 * y2 + k**3 * y
					pts.append((ox, oy))
				cx, cy = x, y
		elif cmd in "Ss":
			while True:
				vals = take(4)
				if len(vals) < 4:
					break
				if cmd == "s":
					x2, y2, x, y = vals[0] + cx, vals[1] + cy, vals[2] + cx, vals[3] + cy
				else:
					x2, y2, x, y = vals
				pts.append((x, y))
				cx, cy = x, y
		elif cmd in "QqTt":
			n = 4 if cmd in "Qq" else 2
			while True:
				vals = take(n)
				if len(vals) < n:
					break
				x, y = vals[-2], vals[-1]
				if cmd.islower():
					x += cx
					y += cy
				pts.append((x, y))
				cx, cy = x, y
		elif cmd in "Aa":
			while True:
				vals = take(7)
				if len(vals) < 7:
					break
				x, y = vals[5], vals[6]
				if cmd == "a":
					x += cx
					y += cy
				pts.append((x, y))
				cx, cy = x, y
		else:
			i += 1
	if step > 1 and len(pts) > step:
		pts = pts[::step]
	return pts


def collect_points(root: ET.Element) -> np.ndarray:
	pts: list[tuple[float, float]] = []
	for el in root.iter():
		if local_name(el.tag) != "path":
			continue
		if is_paper(parse_fill(el.get("style"), el.get("fill"))):
			continue
		d = el.get("d")
		if not d:
			continue
		pts.extend(path_points(d, step=10))
	return np.array(pts, dtype=float) if pts else np.zeros((0, 2), dtype=float)


def detect_symbols(points: np.ndarray, vb: tuple[float, float, float, float], expect: int | None) -> list[dict]:
	if points.shape[0] < 30:
		return []
	vx, vy, vw, vh = vb
	nx = (points[:, 0] - vx) / vw
	ny = (points[:, 1] - vy) / vh
	inside = (nx >= 0) & (nx <= 1) & (ny >= 0) & (ny <= 1)
	## remove índices TL/BR
	inside &= ~(((nx < 0.20) & (ny < 0.14)) | ((nx > 0.80) & (ny > 0.86)))
	nx, ny = nx[inside], ny[inside]
	if len(nx) < 30:
		return []

	W, H = 160, 246
	cloud = np.zeros((H, W), dtype=np.uint8)
	xs = np.clip((nx * (W - 1)).astype(int), 0, W - 1)
	ys = np.clip((ny * (H - 1)).astype(int), 0, H - 1)
	cloud[ys, xs] = 255
	cloud = cv2.dilate(cloud, np.ones((3, 3), np.uint8), iterations=2)
	dt = cv2.distanceTransform(cloud, cv2.DIST_L2, 5)
	thr = max(dt.max() * 0.32, 2.0)
	_, binm = cv2.threshold(dt, thr, 255, cv2.THRESH_BINARY)
	n, _lab, stats, cents = cv2.connectedComponentsWithStats(binm.astype(np.uint8), 8)

	cands = []
	for i in range(1, n):
		area = int(stats[i, cv2.CC_STAT_AREA])
		if area < 40:
			continue
		cx, cy = float(cents[i][0]), float(cents[i][1])
		## local peak refine
		x0, y0 = max(0, int(cx) - 12), max(0, int(cy) - 12)
		x1, y1 = min(W, int(cx) + 12), min(H, int(cy) + 12)
		patch = dt[y0:y1, x0:x1]
		if patch.size:
			py, px = np.unravel_index(patch.argmax(), patch.shape)
			cx, cy = x0 + px, y0 + py
		cands.append((float(dt[int(cy), int(cx)]), cx / W, cy / H, area))
	cands.sort(reverse=True)

	## NMS
	min_d = 0.12 if (expect or 0) >= 6 else 0.16
	kept = []
	for strength, x, y, area in cands:
		if all((x - kx) ** 2 + (y - ky) ** 2 >= min_d**2 for _, kx, ky, _ in kept):
			kept.append((strength, x, y, area))
		if expect and len(kept) >= expect:
			break

	symbols = []
	for strength, x, y, area in kept:
		## tamanho relativo aproximado a partir da área do blob no DT
		rad = math.sqrt(max(area, 1) / math.pi) / max(W, H)
		## orientação (só se alongado) via pontos locais
		rot = 0.0
		local = (np.abs(nx - x) < 0.10) & (np.abs(ny - y) < 0.10)
		lp = np.column_stack([nx[local], ny[local]])
		if len(lp) >= 40:
			c = lp - lp.mean(axis=0)
			cov = np.cov(c.T)
			eigvals, eigvecs = np.linalg.eigh(cov)
			ratio = float(eigvals.max() / max(eigvals.min(), 1e-12))
			if ratio > 2.2:
				vec = eigvecs[:, int(np.argmax(eigvals))]
				rot = float(math.degrees(math.atan2(vec[1], vec[0])))
		symbols.append(
			{
				"nx": round(float(x), 4),
				"ny": round(float(y), 4),
				"nw": round(min(rad * 2.4, 0.42), 4),
				"nh": round(min(rad * 2.8, 0.42), 4),
				"rot_deg": round(rot, 2),
				"strength": round(strength, 2),
			}
		)
	symbols.sort(key=lambda s: (s["ny"], s["nx"]))
	return symbols


def expected_count(rank: int) -> int:
	return rank if rank <= 7 else 1


def analyze(path: Path) -> dict:
	root = ET.parse(path).getroot()
	vb = parse_viewbox(root)
	m = re.match(r"card_(\w+)_(\d+)\.svg", path.name)
	suit = SUIT_FILES[m.group(1)] if m else None
	rank = int(m.group(2)) if m else None
	pts = collect_points(root)
	expect = expected_count(rank) if rank else None
	symbols = detect_symbols(pts, vb, expect)
	## save point cloud (technical only)
	if pts.shape[0]:
		vx, vy, vw, vh = vb
		nx = (pts[:, 0] - vx) / vw
		ny = (pts[:, 1] - vy) / vh
		m = (nx >= 0) & (nx <= 1) & (ny >= 0) & (ny <= 1)
		W, H = 140, 215
		cloud = np.zeros((H, W), dtype=np.uint8)
		xs = np.clip((nx[m] * (W - 1)).astype(int), 0, W - 1)
		ys = np.clip((ny[m] * (H - 1)).astype(int), 0, H - 1)
		cloud[ys, xs] = 255
		OUT_RASTERS.mkdir(parents=True, exist_ok=True)
		Image.fromarray(cloud).save(OUT_RASTERS / f"{suit}_{rank}_cloud.png")
	return {
		"source_svg": path.name,
		"suit": suit,
		"rank": rank,
		"viewBox": {"x": vb[0], "y": vb[1], "w": vb[2], "h": vb[3]},
		"ink_point_samples": int(pts.shape[0]),
		"symbol_count": len(symbols),
		"expected_count": expect,
		"symbols": symbols,
		"count_match": len(symbols) == expect if expect else None,
	}


def write_guide(card: dict, out: Path) -> None:
	W, H = 280, 430
	img = Image.new("RGB", (W, H), (252, 246, 232))
	d = ImageDraw.Draw(img)
	d.rounded_rectangle([8, 8, W - 8, H - 8], radius=14, outline=(72, 48, 28), width=3)
	try:
		f = ImageFont.truetype("segoeui.ttf", 12)
	except OSError:
		f = ImageFont.load_default()
	for i, s in enumerate(card.get("symbols", [])):
		cx, cy = int(s["nx"] * W), int(s["ny"] * H)
		rw = max(12, int(s["nw"] * W / 2))
		rh = max(12, int(s["nh"] * H / 2))
		d.ellipse([cx - rw, cy - rh, cx + rw, cy + rh], outline=(30, 140, 80), width=2)
		if abs(s.get("rot_deg", 0)) > 8:
			rad = math.radians(s["rot_deg"])
			dx, dy = int(20 * math.cos(rad)), int(20 * math.sin(rad))
			d.line([cx - dx, cy - dy, cx + dx, cy + dy], fill=(20, 100, 40), width=2)
		d.text((cx + 4, cy - 8), str(i + 1), fill=(20, 100, 40), font=f)
	ok = "OK" if card.get("count_match") else "CHK"
	d.text((14, H - 26), f"{card.get('suit')}_{card.get('rank')}  n={card.get('symbol_count')}/{card.get('expected_count')} {ok}", fill=(80, 60, 40), font=f)
	out.parent.mkdir(parents=True, exist_ok=True)
	img.save(out)


def clone_if_needed() -> None:
	RESEARCH.mkdir(parents=True, exist_ok=True)
	if REPO.exists():
		return
	subprocess.check_call(
		["git", "clone", "--depth", "1", "https://github.com/gjenkins20/spanish-playing-cards-svg.git", str(REPO)]
	)


def main() -> None:
	clone_if_needed()
	by_key: dict[str, dict] = {}
	mismatches = []
	for path in sorted(REPO.glob("card_*.svg")):
		if path.name == "card_back.svg":
			continue
		card = analyze(path)
		suit, rank = card.get("suit"), card.get("rank")
		if suit is None or rank is None:
			continue
		if rank in (8, 9) or rank not in GAUDERIO_RANKS:
			continue
		key = f"{suit}_{rank}"
		by_key[key] = card
		flag = "OK" if card["count_match"] else "MISMATCH"
		print(key, card["symbol_count"], "/", card["expected_count"], flag)
		if not card["count_match"]:
			mismatches.append(key)

	OUT_GUIDES.mkdir(parents=True, exist_ok=True)
	for key, card in sorted(by_key.items()):
		write_guide(card, OUT_GUIDES / f"{key}_layout_guide.png")

	manifest = {
		"source": {
			"repo": "https://github.com/gjenkins20/spanish-playing-cards-svg",
			"original_art": "Basquetteur (Wikimedia Commons) — Spanish playing cards",
			"license": "CC BY-SA 3.0",
			"license_url": "https://creativecommons.org/licenses/by-sa/3.0/",
			"classification": "Referência técnica de composição; nenhum asset incorporado ao produto final.",
			"notes": "SVGs = traçados Inkscape de PNG. Clone em upstream_* é só pesquisa (gitignored). Coordenadas derivadas; formas/texturas NÃO entram no build.",
		},
		"policy": {
			"ignore_ranks": [8, 9],
			"truco_gauderio_ranks": sorted(GAUDERIO_RANKS),
			"coordinates": ["nx", "ny", "nw", "nh", "rot_deg"],
			"do_not": [
				"copiar formas, personagens, traços ou texturas do SVG",
				"colar elementos vetoriais no projeto",
				"incluir SVGs no build/export final",
			],
			"do": [
				"usar coordenadas como guia invisível de layout",
				"gerar a carta inteira por IA no estilo CardHub aprovado",
			],
		},
		"extractor": "tools/extract_spanish_svg_layout_v2.py",
		"cards": by_key,
		"gauderio_mapped_count": len(by_key),
		"count_mismatches": mismatches,
	}
	OUT_JSON.write_text(json.dumps(manifest, indent=2, ensure_ascii=False), encoding="utf-8")
	README.write_text(
		"""# Spanish SVG layout reference (technical only)

Upstream: https://github.com/gjenkins20/spanish-playing-cards-svg  
Original art: [Basquetteur](https://commons.wikimedia.org/wiki/User:Basquetteur) (Wikimedia Commons)  
License: **CC BY-SA 3.0** — https://creativecommons.org/licenses/by-sa/3.0/

## Classification

**Referência técnica de composição; nenhum asset incorporado ao produto final.**

| Item | Role |
| --- | --- |
| `upstream_spanish-playing-cards-svg/` | Clone de pesquisa (**gitignored**) — não importar no Godot |
| `layout_manifest.json` | Coordenadas relativas (`nx`,`ny`,`nw`,`nh`,`rot_deg`) |
| `guides/*_layout_guide.png` | Esquemas de posição (círculos) — não são arte de jogo |
| `point_clouds/` | Debug técnico da extração — não são arte de jogo |

## Future CardHub redraws

1. Read the card key in `layout_manifest.json`.
2. Ignore ranks **8** and **9**.
3. Use positions / scale / orientation / spacing as an **invisible** layout guide.
4. Generate the **entire** card with approved CardHub AI style.
5. Do **not** copy SVG shapes, characters, strokes, or textures.
6. Do **not** paste vector elements into finals.

## Extract

```bash
python tools/extract_spanish_svg_layout_v2.py
```
""",
		encoding="utf-8",
	)
	print("DONE", len(by_key), "mismatches", mismatches)


if __name__ == "__main__":
	main()
