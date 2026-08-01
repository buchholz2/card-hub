# Spanish SVG layout reference (technical only)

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
