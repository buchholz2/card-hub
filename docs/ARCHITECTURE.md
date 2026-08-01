# Arquitetura do CardHub

Godot **4.7.1** / GDScript — CARDHUB para mobile e Steam.

## Pastas

| Pasta | Função |
| --- | --- |
| `scenes/` | Main, Settings, HowToPlay, Credits, Card |
| `scenes/GameBoard.tscn` | **Modo Descarte** (preservado) |
| `scenes/games/gauderio/` | Mesa Truco Gaudério + galeria piloto |
| `scripts/card/` | CardData, baralho compartilhado, view, art |
| `scripts/game/` | Lógica do **Modo Descarte** |
| `scripts/games/gauderio/` | Regras / match / bot / mesa Gaudério |
| `scripts/settings/` | SettingsManager (autoload) |
| `scripts/ui/` | Tema, feltro, SceneNav |
| `tests/` | classic_mode + alpha2a (Descarte) |
| `tests/gauderio/` | Suite Truco Gaudério |
| `docs/` | Design, settings, Truco, research, licenses |

## Autoloads

- `_mcp_game_helper` — Godot AI
- `SettingsManager` — configurações persistentes

## Camadas

- **Modo principal**: `GauderioMatch` + `GauderioBoard` + `GauderioBot`
- **Modo Descarte**: `GameManager` + `GameRules` + `BotController` (inalterado em regras)
- **Compartilhado**: tema, settings, CardView, SceneNav
- **Navegação**: `Jogar` → Gaudério; Descarte via `SceneNav.go_descarte` (menu futuro)

## Fluxo de cenas

`Main` → GauderioBoard | HowToPlay | Settings | Credits → Menu.

## Limitações atuais

- Sem multiplayer / Envido / Flor / 2v2 jogável.
- Modo Descarte não listado como principal.
- Visual de partida: neutro temporário; piloto A/B/C rejeitado (só galeria).
- 12 figuras finais ainda não produzidas (ver `docs/CARD_ART_DIRECTION.md`).
