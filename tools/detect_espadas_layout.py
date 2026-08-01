"""Detecta centros e estima orientação das espadas nas reference_crops."""
from __future__ import annotations

from pathlib import Path

import cv2
import numpy as np

REF = Path(r"D:\CardHub\card-hub\assets\cards\reference_crops")
OUT = Path(r"D:\CardHub\card-hub\assets\cards\gauderio\final\espadas\source\layout_debug")


def detect(rank: int) -> None:
	im = cv2.imread(str(REF / f"espadas_{rank}.png"))
	h, w = im.shape[:2]
	rgb = cv2.cvtColor(im, cv2.COLOR_BGR2RGB)
	paper = (rgb[:, :, 0] > 230) & (rgb[:, :, 1] > 230) & (rgb[:, :, 2] > 230)
	black = (rgb[:, :, 0] < 45) & (rgb[:, :, 1] < 45) & (rgb[:, :, 2] < 45)
	obj = (~paper & ~black).astype(np.uint8) * 255
	m = 6
	obj[:m, :] = 0
	obj[-m:, :] = 0
	obj[:, :m] = 0
	obj[:, -m:] = 0
	obj[0 : int(h * 0.11), 0 : int(w * 0.16)] = 0
	obj[int(h * 0.89) :, int(w * 0.84) :] = 0
	obj = cv2.morphologyEx(obj, cv2.MORPH_OPEN, np.ones((2, 2), np.uint8), iterations=1)
	## Contornos individuais
	cnts, _ = cv2.findContours(obj, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
	items = []
	for c in cnts:
		area = cv2.contourArea(c)
		if area < 120:
			continue
		x, y, bw, bh = cv2.boundingRect(c)
		if bw > w * 0.7 and bh < h * 0.15:
			continue
		M = cv2.moments(c)
		if M["m00"] == 0:
			continue
		cx = M["m10"] / M["m00"] / w
		cy = M["m01"] / M["m00"] / h
		## eixo principal via PCA / minAreaRect
		rect = cv2.minAreaRect(c)
		(_rcx, _rcy), (rw, rh), angle = rect
		long_axis = max(rw, rh)
		short_axis = min(rw, rh)
		## angle of long axis in image coords
		if rw < rh:
			orient = angle - 90
		else:
			orient = angle
		items.append((area, cx, cy, orient, long_axis / h, short_axis / w))
	items.sort(key=lambda t: -t[0])
	keep = items[:rank]
	keep = sorted(keep, key=lambda t: (t[2], t[1]))
	OUT.mkdir(parents=True, exist_ok=True)
	dbg = im.copy()
	for a, cx, cy, ang, lh, sw in keep:
		p = (int(cx * w), int(cy * h))
		cv2.circle(dbg, p, 5, (0, 0, 255), 2)
		rad = np.deg2rad(ang)
		p2 = (int(p[0] + 20 * np.cos(rad)), int(p[1] + 20 * np.sin(rad)))
		cv2.arrowedLine(dbg, p, p2, (255, 0, 0), 1, tipLength=0.3)
	cv2.imwrite(str(OUT / f"detect_{rank}.png"), dbg)
	print(f"=== espadas_{rank} n={len(keep)}")
	for a, cx, cy, ang, lh, sw in keep:
		print(f"  nx={cx:.3f} ny={cy:.3f} ang={ang:6.1f} len={lh:.3f}")


def main() -> None:
	for r in range(1, 8):
		detect(r)


if __name__ == "__main__":
	main()
