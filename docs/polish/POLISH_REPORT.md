# Relatório de Polimento Alpha — CardHub

## 1. Resumo executivo

Polimento Alpha do Truco Gaudério 1v1: tema central expandido, menu e mesa refinados,
pausa com confirmações, AudioManager com buses e 24 SFX procedurais, input de controle,
testes de proteção do baralho. As 40 cartas finais permaneceram byte a byte intactas.

## 2. Estado inicial

- Commit base: `eeb42c0`
- Checkpoint: `5cad820` (`checkpoint: baseline antes do polimento alpha`)
- Testes: 150/150
- Baralho aprovado + `paus_3` fita azul

## 3. Commits criados

| Commit | Mensagem |
|--------|----------|
| `5cad820` | checkpoint: baseline antes do polimento alpha |
| (esta sessão) | feat/test/docs de polimento (ver log git) |

## 4. Arquivos criados

- `docs/polish/DESIGN_TOKENS.md`
- `docs/polish/baseline_card_hashes.json`
- `docs/polish/POLISH_REPORT.md`
- `docs/polish/UI_AUDIT.md`
- `docs/polish/AUDIO_ASSETS.md`
- `scripts/ui/ui_icons.gd`
- `scripts/ui/pause_overlay.gd`
- `scripts/ui/settings_overlay.gd`
- `assets/audio/sfx/*.wav` (24)
- `tools/generate_polish_sfx.py`
- `tests/test_polish_alpha.gd`
- Screenshots em `docs/screenshots/polish/baseline/`

## 5. Arquivos modificados

- `scripts/ui/cardhub_theme.gd` — variantes de botão, tokens, touch min
- `scripts/audio/audio_manager.gd` — buses + SFX reais
- `scripts/main.gd` — menu, modos bloqueados, Alpha, Sair mobile
- `scripts/games/gauderio/gauderio_board.gd` — pausa, HUD, áudio, resultado, input
- `scripts/games/gauderio/gauderio_match.gd` — `is_bot_thinking()`
- `scripts/ui/how_to_play.gd` — notas futuras
- `scripts/game/game_board.gd` — usa AudioManager autoload
- `scripts/settings/settings_facade.gd` — tipagem de tween
- `project.godot` — autoload AudioManager + InputMap

## 6. Botões e componentes

Variantes: Primary, Secondary, Danger, Ghost, Icon, Truco, Accept, Refuse, Disabled.  
Estados: normal/hover/pressed/focus/disabled. Touch mínimo 48×48.

## 7. Telas refinadas

Menu (modos + badge Em breve), mesa (marcadores de rodada, status do bot, pausa),
resultado (placar/mãos/truco aceitos), Como Jogar, configurações embutidas na pausa.

## 8. Animações

Entrada de menu/modal, pulso Truco (respeita reduzir movimento), impacto de carta,
stamps TRUCO/RETRUCO/VALE 4 existentes preservados.

## 9. Sons

24 WAV procedurais originais (UI, cartas, Truco, resultados). Mute e volumes via buses.

## 10. Música/ambiência

Infraestrutura de buses pronta; música não incluída (qualidade insuficiente / composição humana futura).

## 11. Configurações

Seções já existentes; overlay embutido na pausa preserva a partida.

## 12. Acessibilidade

Alto contraste, reduzir movimento, vibração segura no desktop, escala de interface existente.

## 13. Controles

Ações: pause, select_card_left/right, play_selected_card, request_truco, hide_card.

## 14. Resoluções

Baseline capturado em 1280×720. Validação Steam Deck/mobile ampla: parcial nesta sessão.

## 15–16. Testes

- Antes: 150/150
- Depois: **157/157** (suite `polish` + 7 testes de hashes/tema/input/deck)

## 17. Ciclos de refinamento

1 ciclo principal de implementação + correção de tipagem GDScript / suite de testes.

## 18–19. Erros encontrados e corrigidos

- Inferência de tipo em `get_tween_duration` / PauseOverlay
- Suite polish quebrava ao tipar `load(... ) as GDScript` do AudioManager
- Menu Button ia direto ao menu sem pausa

## 20. Problemas restantes

- Screenshots finais multi-resolução incompletos
- Pulso do Truco ainda simples (um ciclo no refresh)
- Configurações embutidas reinstanciam a cena Settings (pode resetar scroll)
- Alguns `.wav.import` podem precisar de reimport no editor

## 21. Itens para aprovação humana

- Visual do menu/mesa após polimento
- Mix de volumes dos SFX
- Decisão sobre música futura

## 22–23. Hashes e cartas

Ver `docs/polish/baseline_card_hashes.json`.  
Confirmação: **nenhuma das 40 cartas finais foi modificada nesta sessão de polimento** (hashes idênticos ao baseline).
