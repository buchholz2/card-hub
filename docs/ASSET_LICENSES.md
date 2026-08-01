# Asset Licenses — CardHub

## Assets incorporados nesta fase

| Arquivo / recurso | Origem | Licença | Observação |
| --- | --- | --- | --- |
| `scripts/card/card_art.gd` | Original CardHub | Proprietary / projeto | Geometria própria |
| `scripts/games/gauderio/gauderio_card_art.gd` | Original CardHub | Proprietary / projeto | Estilos A/B/C |
| `scripts/games/gauderio/gauderio_figure_art.gd` | Original CardHub | Proprietary / projeto | Figuras Sota/Cavalo/Rei |
| `scripts/games/gauderio/gauderio_fx.gd` | Original CardHub | Proprietary / projeto | Tweens leves (sem código externo) |
| `scripts/ui/table_felt.gd` | Original CardHub | Proprietary / projeto | Feltro procedural |
| Tema `cardhub_theme.gd` | Original CardHub | Proprietary / projeto | Cores e StyleBox |

**Nenhum** SVG/PNG de terceiros foi baixado ou embutido nesta etapa (exceto CC0 registrado abaixo).
**Nenhum** trecho de shader/código externo foi incorporado nos efeitos piloto.

## Assets pesquisados e NÃO incorporados

| Recurso | Licença | Motivo |
| --- | --- | --- |
| spanish-playing-cards-svg (gjenkins20) | CC BY-SA 3.0 | **Referência técnica de composição; nenhum asset incorporado ao produto final.** Só coords derivadas em `references/spanish_svg_layout/` (manifest + guias esquemáticos). SVGs: clone local gitignored; não entram no build Godot. Ranks 8/9 ignorados (Truco Gaudério). |
| Basquetteur Commons | CC BY-SA 3.0 | Origem artística do repo SVG acima — idem: sem embedding |
| Spanish deck Fournier.jpg | CC0 (foto) | Política: não usar Fournier |
| Godot Card FX | CC0 | Interessante para etapa de polish; não baixado ainda |
| SVGCards | Public domain | Baralho francês; referência de pipeline |

## Cartas Tatú (CC0) — incorporado 2026-07-31

| Item | Detalhe |
| --- | --- |
| Arquivo fonte | `assets/cards/sources/tatu_cc0/Cartas_Tatu.png` |
| Página | https://commons.wikimedia.org/wiki/File:Cartas_Tat%C3%BA.png |
| Autor upload | GlyphEnjoyer |
| Licença | CC0 1.0 |
| LICENSE | `assets/cards/sources/tatu_cc0/LICENSE.txt` |
| Derivados | `assets/cards/gauderio/tatu_base/`, `tatu_opt/`, `cardhub/` |
| Versos | Originais CardHub em `assets/cards/gauderio/backs/` |

Ver também `docs/CARD_ASSET_RESEARCH.md` e `docs/CARD_ART_RESEARCH_V2.md`.

## Arte piloto V2 (2026-07-31) — rejeitada

| Item | Detalhe |
| --- | --- |
| Pasta | `assets/cards/gauderio/pilot_v2/{a,b,c}/` |
| Licença | Original CardHub (`pilot_v2/LICENSE.txt`) |
| Padrão | Nenhum (rejeitado) — só galeria |
| Status | Arquivo preservado |

## Redesenho cartoon V1 (2026-07-31) — REJEITADO

| Item | Detalhe |
| --- | --- |
| Pasta | `assets/cards/gauderio/redraw_v1/` |
| Motivo | Simplificado demais / cara de ícone |
| Status | Arquivo preservado; **não** usar na partida |

## Redesenho IA (2026-07-31) — preview

| Item | Detalhe |
| --- | --- |
| Referência estrutural | `references/spanish_deck_sheet/` + `reference_crops/` |
| Piloto jogável | `assets/cards/gauderio/redraw_ai/` (6 + verso) |
| Pipeline | IA de imagem (Cursor GenerateImage) + `tools/import_redraw_ai.py` |
| Licença | Arte gerada para CardHub (`redraw_ai/LICENSE.txt`) |
| Status | Preview temporário na mesa + fallback neutro |

## Referência técnica SVG espanhol (2026-08-01) — sem embedding

| Item | Detalhe |
| --- | --- |
| Fonte | https://github.com/gjenkins20/spanish-playing-cards-svg |
| Arte original | Basquetteur (Wikimedia Commons) |
| Licença | CC BY-SA 3.0 |
| Classificação | **Referência técnica de composição; nenhum asset incorporado ao produto final.** |
| Derivados permitidos | Coordenadas relativas + guias esquemáticos em `references/spanish_svg_layout/` |
| Proibido | Copiar formas/personagens/traços/texturas; colar vetores; incluir SVGs no build |
| Truco Gaudério | Ranks 8 e 9 ignorados |

## Arte final Paus (2026-08-01)

| Item | Detalhe |
| --- | --- |
| Pasta | `assets/cards/gauderio/final/paus/` |
| Arquivos | `paus_1`…`paus_7`, `paus_10`…`paus_12` (sem 8/9) |
| Pipeline | IA full-card + `tools/import_paus_suit.py` |
| Layout | `reference_crops/bastos_*` (+ manifesto local `paus/source/layout_manifest.json`) |
| Licença | Arte gerada CardHub (não deriva vetorial do SVG CC BY-SA) |

## Política

- Só incorporar com licença comercial clara.
- Preferir CC0 / public domain / MIT sem copyleft viral, ou arte original.
- Remover marcas de terceiros nas derivadas CardHub.
- Registrar qualquer inclusão futura nesta tabela.
