# Relatório de Polimento Alpha — CardHub

## 1. Resumo executivo

Polimento Alpha do Truco Gaudério 1v1: tema central expandido, menu e mesa refinados,
pausa com confirmações, AudioManager com buses e 24 SFX procedurais, input de controle,
overlay de orientação retrato, testes de proteção do baralho e matriz de screenshots
multi-resolução em `docs/screenshots/polish/final_recovery/`.  
As 40 cartas finais permaneceram byte a byte intactas.

## 2. Estado inicial

- Commit base: `eeb42c0`
- Checkpoint: `5cad820` (`checkpoint: baseline antes do polimento alpha`)
- Testes: 150/150
- Baralho aprovado + `paus_3` fita azul

## 3. Commits criados (polimento)

| Commit | Mensagem |
|--------|----------|
| `5cad820` | checkpoint: baseline antes do polimento alpha |
| `dc92193` | feat: centraliza tema e refina componentes de interface |
| `ead930f` | feat: melhora menu e mesa do truco gauderio |
| `9acc053` | feat: adiciona animacoes e feedback visual |
| `af8663f` | feat: implementa efeitos sonoros e mixer de audio |
| `270b1fa` | feat: adiciona pausa e melhora telas de resultado |
| `04fa4c6` | test: adiciona cobertura do polimento alpha |
| `27b0b02` | docs: finaliza relatorio de polimento |
| `8fb8645` | feat: melhora acessibilidade e suporte a controle |

Recuperação pós-queda de energia: ver `docs/polish/POWER_OUTAGE_RECOVERY_AUDIT.md`.

## 4. Arquivos criados

- `docs/polish/DESIGN_TOKENS.md`
- `docs/polish/baseline_card_hashes.json`
- `docs/polish/POLISH_REPORT.md`
- `docs/polish/UI_AUDIT.md`
- `docs/polish/AUDIO_ASSETS.md`
- `docs/polish/POWER_OUTAGE_RECOVERY_AUDIT.md`
- `scripts/ui/ui_icons.gd`
- `scripts/ui/pause_overlay.gd`
- `scripts/ui/settings_overlay.gd`
- `scripts/ui/rotate_device_overlay.gd`
- `assets/audio/sfx/*.wav` (24)
- `tools/generate_polish_sfx.py`
- `tools/run_mcp_tests_cli.gd`
- `tools/capture_polish_recovery.gd`
- `tests/test_polish_alpha.gd`
- Screenshots: `docs/screenshots/polish/baseline/` + `final_recovery/`

## 5. Arquivos modificados (recuperação / QA)

- `scripts/ui/settings_overlay.gd` — `set_input_as_handled` (corrige falha de compile ao instanciar overlay)
- `scripts/ui/settings_screen.gd` — coluna legível ~720px; overlay de retrato
- `scripts/ui/how_to_play.gd` — arte final nas manilhas; overlay de retrato
- `scripts/main.gd` / `gauderio_board.gd` — `RotateDeviceOverlay`
- `tests/test_polish_alpha.gd` — cobertura do overlay de giro

## 6–13. Resumo funcional

Tema, botões, menu, mesa, animações, SFX (sem música improvisada), pausa com confirmação
de reinício/menu, configurações embutidas (partida preservada), InputMap de controle,
tweens cancelados em `_exit_tree` (board + pause), mute/volumes via buses.

## 14. Resoluções testadas (screenshots reais)

Desktop: 1920×1080, 1600×900, 1366×768, 1280×720  
Mobile paisagem: 2400×1080, 1920×1080, 1600×720, 1280×720  
Steam Deck: 1280×800  
Retrato: 720×1280 e 1080×1920 (pedido para girar)

Pasta: `docs/screenshots/polish/final_recovery/` (92 PNGs).

## 15–16. Testes

- Antes do polimento: 150/150
- Após polimento (`8fb8645`): **157/157**
- Após recuperação/QA: **158/158** (+ teste do overlay de retrato)

## 17. Ciclos de refinamento (recuperação)

Até 4 ciclos: testes → execução → logs → screenshots → defeitos → correção.

Defeitos corrigidos neste ciclo:
1. `SettingsOverlay` não instanciava (`accept_event` em contexto inválido)
2. Configurações com faixa vazia excessiva em monitores largos
3. Como Jogar sem `final_mixed` nas manilhas
4. Screenshots finais multi-resolução ausentes
5. Retrato sem solicitação de giro

## 20. Problemas restantes

- MCP Godot AI pode ficar offline após queda de energia (QA feito via CLI)
- Pulso do Truco ainda simples
- Configurações embutidas reinstanciam a cena Settings (scroll pode resetar)
- Música de fundo propositalmente omitida
- Placeholders “2v2 futuro” na mesa

## 21. Itens para aprovação humana

- Visual do menu/mesa / Steam Deck em hardware real
- Mix de volumes dos SFX
- Decisão sobre música futura

## 22–23. Hashes e cartas

Ver `docs/polish/baseline_card_hashes.json`.  
**Nenhuma das 40 cartas finais foi modificada** (40/40 + verso OK na recuperação).

## Push

**Não realizado** (branch `main` ahead de `origin` localmente).
