# Development Log — CardHub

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
