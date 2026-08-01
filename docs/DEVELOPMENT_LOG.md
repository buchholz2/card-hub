# Development Log — CardHub

## 2026-08-01 — Restaura arte aprovada do 3 de Paus

- Versão anterior ornamentada com fita azul aprovada como arte final do 3 de Paus.
- Restaurado por cópia byte a byte de `_paus_before_3_last_fix/paus_3.png` → `final/paus/paus_3.png`.
- Demais 39 cartas intactas (SHA-256). Sem regeneração/recompressão.

## 2026-08-01 — Paus 3 SVG layout fix

- Somente `paus_3`; layout via PCA do crop SVG-source (`bastos_3` / `card_clubs_03.svg`).
- Overlay: `paus_layout_guides/paus_3_svg_layout_overlay.png` (ângulos ~-90 / 71 / -61).
- Estilo: `paus_2`, `paus_5`, `paus_7`. Escolhido `svgfix_v2` (feixe compacto).
- Screens: `docs/screenshots/alpha/gauderio/paus_3_svg_fix/`.

## 2026-08-01 — Paus 3 retry (layout tradicional)

- Rejeitado open-X com cordão; regenerado `paus_3` v3 (feixe apertado estilo crop).
- Comparado prev (fita azul) / rejected / v1–v3 → escolhido **v3**.
- Demais cartas preservadas. Screens: `docs/screenshots/alpha/gauderio/paus_3_retry/`.

## 2026-08-01 — Paus 3 last fix (cruzamento + fita)

- Somente `paus_3` regenerado; demais Paus e outros naipes preservados (hashes).
- Cruzamento X + vertical; amarração dourada discreta (sem laço azul dominante).
- Refs: `paus_2`, `paus_5` + crop `bastos_3` (layout).
- Screenshots: `docs/screenshots/alpha/gauderio/paus_final_last_fix/`.

## 2026-08-01 — Paus refine final (2, 4, 10–12)

- Regenerados só: `paus_2`, `paus_4`, `paus_10`, `paus_11`, `paus_12`.
- Preservados: `paus_1`, `paus_3`, `paus_5`, `paus_6`, `paus_7` (hashes).
- Estilo bastões alinhado a `paus_3`/`paus_7`; figuras 10–12 com Sota como master.
- Screenshots: `docs/screenshots/alpha/gauderio/paus_refine_final/`.

## 2026-08-01 — Paus color rework (naipe rejeitado → regenerado)

- Somente Paus regenerado (Ouros/Copas/Espadas intactos — hashes baseline OK).
- Bastões coloridos ornamentados: vermelho / verde / dourado + filigrana ouro.
- Layout de `reference_crops/bastos_*`; full-card IA (sem patch/colagem).
- `paus_6`/`paus_7` em 2ª tentativa (orientações); 3/4/5 aceitos na 1ª.
- Screenshots: `docs/screenshots/alpha/gauderio/paus_color_rework/`.
- Backup: `final/_paus_before_color_rework/`.

## 2026-08-01 — Overnight: Paus completo + baralho 40

- Fase 0 baseline: `e754e27`, hashes 30 cartas, testes 136/136.
- Paus 1–7/10–12 gerados por IA (full card); `final/paus/paus_*.png`.
- Layout primário: `reference_crops/bastos_*` (SVG bastos ruidoso).
- `paus_7` regenerado até v4 (orientações 3-1-3).
- Integração: `final_face_path` usa pasta `paus/`; suites `gauderio_paus` + `gauderio_full_deck`.
- Testes finais: **150/150**.
- Galerias: `docs/screenshots/alpha/gauderio/final_deck/paus/` + `full_review/`.
- Auditoria: `docs/overnight/card_audit.json` (40 approved; notas humanas de textura madeira).

## 2026-08-01 — Referência técnica SVG (layout only)

- Upstream: `gjenkins20/spanish-playing-cards-svg` (CC BY-SA 3.0) — clone só pesquisa, gitignored.
- Extração: `tools/extract_spanish_svg_layout_v2.py` → 40 cartas Gaudério (1–7, 10–12), ranks 8/9 ignorados.
- Saídas: `references/spanish_svg_layout/layout_manifest.json` + `guides/` (esquemas; não arte de jogo).
- Classificação: referência técnica de composição; nenhum asset no produto final.
- Docs: `RESEARCH_REFERENCES.md`, `ASSET_LICENSES.md`.

## 2026-08-01 — Copas 6/7 style fix (cálice aprovado)

- Regeneradas do zero: `copas_6`, `copas_7` com estilo de `copas_5`/`copas_4`.
- Layout das `reference_crops`; sem modelo simplificado.
- Ouros 3 e demais 28 cartas preservadas (SHA-256).
- Screenshots: `docs/screenshots/alpha/gauderio/copas_6_7_style_fix/`.

## 2026-08-01 — Layout fix pontual (Copas 6/7, Ouros 3)

- Regeneradas do zero via IA: `copas_6`, `copas_7`, `ouros_3`.
- Demais 27 cartas de Ouros/Copas/Espadas preservadas (SHA-256).
- Coordenadas de `reference_crops` + guias em `layout_fix_guides/`.
- Screenshots: `docs/screenshots/alpha/gauderio/layout_fix_final/`.
- Suite `gauderio_layout_fix`.

## 2026-08-01 — Full regen IA (Ouros/Copas/Espadas)

- Cartas **inteiras geradas do zero** via IA (GenerateImage); `reference_crops` só para layout.
- Sem colagem/recorte/patch de símbolos; arte nova por carta.
- Índices limpos (só número TL + invertido BR).
- Raw: `assets/cards/gauderio/full_regen_raw/`; import `tools/import_full_regen.py`.
- Screenshots: `docs/screenshots/alpha/gauderio/full_regen_review/`.
- Bastos/Paus ainda não.

## 2026-08-01 — Regeneração com template de índice limpo

- Abordagem de cortar/remendar índices **rejeitada**; cartas regeneradas do template.
- Numéricas: blank + masters + layouts; 7 de Ouros: mesma composição de moedas no blank.
- Figuras/ás: arte remontada no blank sem transferir o pipzinho; só número nos cantos.
- Ouros, Copas e Espadas; Bastos/Paus ainda não.
- Screenshots: `docs/screenshots/alpha/gauderio/index_regenerated/`.

## 2026-08-01 — Correção limpa dos índices (sem remendos)

- Remoção LOCAL do pipzinho a partir de `_index_before` (arte intacta).
- Preenchimento com marfim amostrado da carta + remoção de restos soltos.
- Sem retângulos/inpaint borrado; corpo da carta inalterado (`body_ok`).
- Screenshots: `docs/screenshots/alpha/gauderio/index_cleanup_fix/`.

## 2026-08-01 — Limpeza de índices (sem pipzinho)

- Removido o símbolo pequeno de naipe abaixo do número nos cantos.
- Índices: só número TL + número invertido BR.
- Aplicado a Ouros, Copas e Espadas; regra nos scripts de build para Bastos/Paus.
- `redraw_ai/ouros_7.png` sincronizado com o final limpo (teste MD5).
- Screenshots: `docs/screenshots/alpha/gauderio/index_cleanup/`.

## 2026-07-31 — Naipe final de Espadas

- 10 cartas em `assets/cards/gauderio/final/espadas/`.
- 1: ás especial (IA, composição do original); 2–7: espada master + layouts/orientações das `reference_crops`.
- 10–12: figuras IA alinhadas a Ouros/Copas.
- Ouros e Copas intactos.
- Suite `gauderio_espadas`; screenshots em `final_deck/espadas/`.

## 2026-07-31 — Correção de layout Copas 1–7

- Layouts inventados (ex.: 3 vertical, 7 em 3-1-3) substituídos pelas posições das `reference_crops`.
- Figuras 10–12 inalteradas; Ouros intacto.
- Screenshots: `docs/screenshots/alpha/gauderio/final_deck/copas_fix_layout/`.

## 2026-07-31 — Naipe final de Copas

- 10 cartas em `assets/cards/gauderio/final/copas/`.
- 1–7: composição com cálice master; 10–12: IA alinhada a Ouros.
- Ouros intacto (incluindo 7 aprovado).
- Preview `final_mixed`; Espadas/Bastos = piloto/fallback.
- Suite `gauderio_copas`; screenshots em `final_deck/copas/`.

## 2026-07-31 — Naipe final de Ouros

- 10 cartas em `assets/cards/gauderio/final/ouros/`.
- 7 preservado (mesmo MD5 do piloto aprovado).
- 1–6: composição com moeda master; 10–12: IA + refs piloto.
- Preview `final_mixed` na mesa; outros naipes = piloto/fallback.
- Suite `gauderio_ouros`.

## 2026-07-31 — 7 de Ouros FINAL (B limpo)

- Base: opção B (composição/moedas); sem arabescos de fundo.
- Moldura alinhada às outras 5 piloto; só `ouros_7.png` alterado.
- Screenshots: `docs/screenshots/alpha/gauderio/redraw_ai_pilot/final_7oros/`.

## 2026-07-31 — Refine 7 de Ouros (redraw_ai)

- 3 variações IA (A/B/C); **C** aplicada no pacote ativo.
- Outras 5 cartas + verso: hashes inalterados.
- Screenshots: `docs/screenshots/alpha/gauderio/redraw_ai_pilot/refine_7oros/`.

## 2026-07-31 — Piloto redraw_ai (IA de imagem)

- `redraw_v1` rejeitado (simplificado demais).
- 6 cartas + verso gerados com IA de imagem + refs dos recortes.
- Pacote `assets/cards/gauderio/redraw_ai/` + screenshots `redraw_ai_pilot/`.
- Preview na mesa; fallback neutro nas demais.
- Suite `gauderio_redraw` atualizada.

## 2026-07-31 — Redesenho cartoon (folha de referência)

- Folha em `references/spanish_deck_sheet/` (estrutura only).
- 40 recortes em `assets/cards/reference_crops/`.
- 6 cartas piloto `redraw_v1` (cartoon original CardHub).
- Preview na mesa; fallback neutro nas demais.
- Screenshots: `docs/screenshots/alpha/gauderio/redraw_pilot/`.
- Suite `gauderio_redraw`.

## 2026-07-31 — Direção de arte: A/B/C rejeitados

- Nenhum estilo piloto adotado; B removido do padrão da partida.
- Partida: `GauderioNeutralArt` (marfim limpo, moldura fina).
- Piloto V2 só na galeria de desenvolvimento (amostras rotuladas, não mão).
- Template vazio: `CardArtTemplate.tscn` + `docs/CARD_ART_DIRECTION.md`.
- Distribuição real permanece 3 cartas.

## 2026-07-31 — Arte piloto V2 (Tatú rejeitada visualmente)

- Pesquisa V2 em `docs/CARD_ART_RESEARCH_V2.md` — redesenho original.
- Pacote `pilot_v2` estilos A/B/C; **depois rejeitados** (ver CARD_ART_DIRECTION).
- Suite `gauderio_art_v2`.

## 2026-07-31 — Assets Tatú CC0 + adaptação CardHub

- Pesquisa em `docs/CARD_ASSET_RESEARCH.md`; selecionado Cartas Tatú (CC0).
- Folha original em `assets/cards/sources/tatu_cc0/`; 40 recortes + otimizados.
- Adaptação CardHub remove TATÚ / ESTILO PARIS; versos A/B originais.
- `GauderioCardTextures` + `CardView` com sprites e fallback procedural.
- Galeria de aprovação (original × CardHub × mobile).
- Suite `gauderio_assets`.

## 2026-07-31 — Propostas visuais A/B/C + Como Jogar Gaudério

- Três estilos piloto (Tradicional / Gaudério Premium / Moderno) na galeria.
- Figuras de corpo (Sota/Cavalo/Rei); efeitos leves TRUCO/RETRUCO/VALE 4.
- Como Jogar atualizado para Truco Gaudério; legado Descarte em `MODO_DESCARTE.md`.
- Dev: teclas 1/2/3 na galeria; partida não fixa estilo até aprovação.
- Suite `gauderio_styles`.

## 2026-07-31 — Truco Gaudério 1v1 (modo principal)

- Correção de produto: Modo Clássico → **Modo Descarte** (preservado).
- Novo núcleo `scripts/games/gauderio/` + mesa 1v1 + bot + Truco/Retruco/Vale 4.
- Cartas piloto (6) + docs RESEARCH/ASSET/TRUCO_GAUDERIO.
- Suite de testes `gauderio` (+ 50 testes anteriores preservados).
- Screenshots: `docs/screenshots/alpha/gauderio/`.
- Simulação automática: partida até 12 pontos OK.

## 2026-07-31 — Fase Alpha 2A: Settings, bots e telas

- `SettingsManager` (autoload) + `user://cardhub_settings.cfg`.
- Telas Settings, HowToPlay, Credits + menu atualizado.
- Bot easy/normal/hard; `HandSorter`; aplicação de acessibilidade/tema.
- Docs: SETTINGS, BOT_DIFFICULTIES, ACCESSIBILITY.
- Testes: suite `alpha2a` (+ classic_mode preservada).
- Viewport padrão: 1280×720; screenshots em `docs/screenshots/alpha/fase2a/`.

## 2026-07-31 — Fase Alpha 1: Identidade visual

- `CardHubTheme`, `CardArt`, `TableFelt`.
- Cartas, verso CH, menu e mesa redesenhados; responsividade básica.

## 2026-07-31 — Etapa 3: Partida completa vs bot

- `GameManager` + `MatchState` + `GameRules` centralizam a partida.
- Jogadas humanas, compra, efeitos (2/7/sota/cavalo/rei), seletor de naipe, reciclagem.
- `BotController` funcional com delay e escolha de naipe determinística.
- UI: highlights, shake, modal de naipe, painel de fim, naipe ativo, contagem do bot.
- `AudioManager` com hooks (sem assets obrigatórios).
- Testes: `tests/test_classic_mode.gd` (suite classic_mode).
- Vitória imediata na última carta (sem resolver efeitos restantes).

## 2026-07-31 — Etapa 2: Redirecionamento — Modo Clássico

- Docs, baralho 40, Card.tscn, GameBoard layout, bot stub, navegação Jogar.

## 2026-07-31 — Etapa 1: Fundação

- Menu Main.tscn + estrutura de pastas.
