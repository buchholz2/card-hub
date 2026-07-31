# Arquitetura do CardHub

Godot **4.7.1** / GDScript — CARDHUB para mobile e Steam.

## Pastas

| Pasta | Função |
| --- | --- |
| `scenes/` | Main, GameBoard, Card, Settings, HowToPlay, Credits |
| `scripts/card/` | CardData, baralho, view, art |
| `scripts/game/` | GameManager, GameRules, MatchState, BotController, HandSorter, GameBoard |
| `scripts/settings/` | SettingsManager (autoload) |
| `scripts/ui/` | Tema, feltro, telas auxiliares, SceneNav |
| `scripts/audio/` | AudioManager (hooks) |
| `tests/` | Suites `test_*.gd` (McpTestSuite) |
| `docs/` | Design, settings, bots, acessibilidade |

## Autoloads

- `_mcp_game_helper` — Godot AI
- `SettingsManager` — configurações persistentes

## Camadas

- **UI**: Main, Settings, HowToPlay, Credits, GameBoard, CardView
- **Navegação**: `SceneNav` (change_scene, sem empilhar)
- **Controle**: `GameManager`
- **Regras**: `GameRules`
- **Bot**: `BotController` + `BotDifficulty`
- **Dados**: `CardData`, `SpanishDeck`

## Fluxo de cenas

`Main` → GameBoard | HowToPlay | Settings | Credits → Menu (Voltar / Escape nas auxiliares).

## Limitações atuais

- Sem multiplayer / ranking / Steamworks.
- Áudio apenas hooks.
- Sem drag-and-drop.
