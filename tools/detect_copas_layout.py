"""Detecta centros dos cálices com máscara de cor (sem fundir blobs)."""
from __future__ import annotations

from pathlib import Path

import cv2
import numpy as np

REF = Path(r"D:\CardHub\card-hub\assets\cards\reference_crops")
OUT = Path(r"D:\CardHub\card-hub\assets\cards\gauderio\final\copas\source\layout_debug")


def cup_mask(rgb: np.ndarray) -> np.ndarray:
	## não-papel + não-preto fino
	paper = (rgb[:, :, 0] > 235) & (rgb[:, :, 1] > 235) & (rgb[:, :, 2] > 235)
	black = (rgb[:, :, 0] < 40) & (rgb[:, :, 1] < 40) & (rgb[:, :, 2] < 40)
	## texto azul do 4
	blue_text = (rgb[:, :, 2] > 140) & (rgb[:, :, 0] < 100) & (rgb[:, :, 1] < 140)
	obj = (~paper & ~black & ~blue_text).astype(np.uint8) * 255
	return obj


def detect(rank: int) -> list[dict]:
	im = cv2.imread(str(REF / f"copas_{rank}.png"))
	h, w = im.shape[:2]
	rgb = cv2.cvtColor(im, cv2.COLOR_BGR2RGB)
	obj = cup_mask(rgb)
	## limpa bordas e índices
	m = 6
	obj[:m, :] = 0
	obj[-m:, :] = 0
	obj[:, :m] = 0
	obj[:, -m:] = 0
	obj[0 : int(h * 0.11), 0 : int(w * 0.16)] = 0
	obj[int(h * 0.89) :, int(w * 0.84) :] = 0
	## open leve para separar; close mínimo
	obj = cv2.morphologyEx(obj, cv2.MORPH_OPEN, np.ones((2, 2), np.uint8), iterations=1)
	## distância + picos para cups empilhados
	bin8 = (obj > 0).astype(np.uint8)
	dist = cv2.distanceTransform(bin8, cv2.DIST_L2, 5)
	## limiar adaptativo
	thr = max(3.0, float(dist.max()) * 0.35)
	peaks = (dist > thr).astype(np.uint8) * 255
	peaks = cv2.morphologyEx(peaks, cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))
	n, labels, stats, cents = cv2.connectedComponentsWithStats(peaks, 8)
	cands = []
	for i in range(1, n):
		area = float(stats[i, cv2.CC_STAT_AREA])
		if area < 4:
			continue
		cx = float(cents[i][0]) / w
		cy = float(cents[i][1]) / h
		## confina área útil (fora dos índices)
		if cy < 0.10 or cy > 0.92:
			continue
		cands.append((area, cx, cy, float(dist[int(cents[i][1]), int(cents[i][0])])))
	## NMS por distância
	cands.sort(key=lambda t: -t[3])
	kept = []
	min_d = 0.14 if rank >= 4 else 0.18
	for a, cx, cy, d in cands:
		ok = True
		for _, kx, ky, _ in kept:
			if (cx - kx) ** 2 + (cy - ky) ** 2 < min_d ** 2:
				ok = False
				break
		if ok:
			kept.append((a, cx, cy, d))
		if len(kept) >= rank:
			break
	kept = sorted(kept, key=lambda t: (t[2], t[1]))
	## debug overlay
	OUT.mkdir(parents=True, exist_ok=True)
	dbg = im.copy()
	for _, cx, cy, _ in kept:
		cv2.circle(dbg, (int(cx * w), int(cy * h)), 6, (0, 0, 255), 2)
	cv2.imwrite(str(OUT / f"detect_{rank}.png"), dbg)
	print(f"=== copas_{rank} peaks={len(kept)}")
	for a, cx, cy, d in kept:
		print(f"  nx={cx:.3f} ny={cy:.3f} dist={d:.1f}")
	return [{"nx": cx, "ny": cy} for _, cx, cy, _ in kept]


def main() -> None:
	for rank in range(1, 8):
		detect(rank)


if __name__ == "__main__":
	main()
