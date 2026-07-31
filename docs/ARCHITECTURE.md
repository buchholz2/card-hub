# Arquitetura do CardHub

Godot **4.7.1** / GDScript — CARDHUB para mobile e Steam.

## Pastas

| Pasta | Função |
| --- | --- |
| `scenes/` | Main, GameBoard, Card |
| `scripts/card/` | CardData, baralho, view |
| `scripts/game/` | GameManager, GameRules, MatchState, BotController, GameBoard UI |
| `scripts/audio/` | AudioManager (hooks; áudio opcional) |
| `data/` | Dados futuros |
| `tests/` | Suites `test_*.gd` (McpTestSuite) |
| `docs/` | Design e histórico |

## Camadas

- **UI** (`game_board.gd`, `card_view.gd`): input, animações, seletor de naipe, fim de partida.
- **Controle** (`GameManager`): único dono do fluxo/estado da partida.
- **Regras** (`GameRules`): validação, compra, reciclagem, efeitos (testáveis sem UI).
- **Dados** (`CardData`, `SpanishDeck`): baralho espanhol 40 cartas.

## Fluxo de cenas

`Main.tscn` → `GameBoard.tscn` (Jogar) → Menu (voltar).

## Limitações atuais

- Sem multiplayer / ranking / Steamworks.
- Áudio apenas como hooks (sem samples obrigatórios).
- Sem drag-and-drop (clique/toque).
