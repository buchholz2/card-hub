# Development Log — CardHub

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
