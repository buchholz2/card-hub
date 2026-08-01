# Auditoria de recuperação — interrupção por queda de energia

**Data:** 2026-08-01  
**Projeto:** `D:/CardHub/card-hub/`  
**Checkpoint baseline:** `5cad820`  
**HEAD na auditoria inicial:** `8fb8645`  
**Branch:** `main` (ahead of `origin/main`; **sem push**)

## 1. Comandos de recuperação

| Comando | Resultado |
|---------|-----------|
| `git status` | Sem modificações tracked na auditoria; untracked de regeneração Paus / overnight preservados |
| `git diff --stat` | Vazio na auditoria inicial |
| `git log --oneline -15` | Commits de polimento presentes (secção 2) |
| `git fsck --full` | OK; dangling blobs normais; sem corrupção |

## 2. Confirmação dos commits do relatório anterior

| Hash | Existe? | Mensagem |
|------|---------|----------|
| `5cad820` | SIM | checkpoint: baseline antes do polimento alpha |
| `dc92193` | SIM | feat: centraliza tema e refina componentes de interface |
| `ead930f` | SIM | feat: melhora menu e mesa do truco gauderio |
| `9acc053` | SIM | feat: adiciona animacoes e feedback visual |
| `af8663f` | SIM | feat: implementa efeitos sonoros e mixer de audio |
| `270b1fa` | SIM | feat: adiciona pausa e melhora telas de resultado |
| `04fa4c6` | SIM | test: adiciona cobertura do polimento alpha |
| `27b0b02` | SIM | docs: finaliza relatorio de polimento |
| `8fb8645` | SIM | feat: melhora acessibilidade e suporte a controle |

## 3. Alterações não commitadas (auditoria inicial)

- Nenhuma alteração em tracked.
- Untracked preservados (não apagados): raw Paus, layout guides, overnight, `tests/test_polish.gd.uid`, `tools/build_paus3_svg_layout.py`.

## 4. Integridade

- Sem arquivos polish parciais/corrompidos.
- Working tree limpa → **Fase 2 sem commit de recuperação** (nada a recuperar no disco).
- MCP Godot AI estava em `error`; testes/jogo/screenshots via CLI Godot 4.7.1.

## 5–6. Testes

| Momento | Resultado |
|---------|-----------|
| Relatório anterior | 157/157 |
| Auditoria (CLI `tools/run_mcp_tests_cli.gd`) | **157/157** |
| Após QA recuperação | **158/158** |

## 7–8. Hashes das 40 cartas

`docs/polish/baseline_card_hashes.json` → **40/40 faces + verso OK**.  
**Nenhuma carta modificada.**

## 9–10. Execução / logs

Jogo aberto via Godot (1280×720); logs limpos (sem ERROR de script na execução).  
Captura multi-resolução: 0 `SCRIPT ERROR` após correção do `SettingsOverlay`.

## 11. Docs revisados

`POLISH_REPORT.md`, `UI_AUDIT.md`, `AUDIO_ASSETS.md`, `DESIGN_TOKENS.md` — presentes e coerentes.

## 12. Screenshots

### Antes
- `baseline/` (7 PNGs; várias capturas de mesa/truco/result idênticas em tamanho)
- `final/` ausente; `final_recovery/` ausente

### Depois
- `docs/screenshots/polish/final_recovery/` — **92 PNGs** reais por resolução/tela

---

# Inventário do pedido de polimento

## CONCLUÍDO

- Checkpoint + 8 commits de polimento até `8fb8645`
- Tema, botões, menu, mesa, animações, SFX, pausa, resultado, input
- Tweens cancelados ao sair; pausa preserva partida; reinício/menu com confirmação
- Mute/volumes via AudioManager + Settings
- Overlay “gire o aparelho” em retrato
- Suite de testes polish + CLI de testes
- Screenshots `final_recovery` (desktop / mobile / Steam Deck / retrato)
- Hashes 40 cartas intactos
- Sem push

## PARCIALMENTE CONCLUÍDO

- Baseline screenshots antigos (ainda existem; qualidade inferior à matriz nova)
- Pulso do botão Truco (um ciclo simples)
- Configurações embutidas (funcionam; reinstanciam cena)

## NÃO INICIADO

- Música de fundo (omitida de propósito — não improvisar)

## PRECISA DE REVISÃO HUMANA

- Feel de animações/SFX em hardware real (incl. Steam Deck físico)
- Mix de volumes
- Untracked de regeneração Paus (manter fora do git)

---

## Atualizações pós-recuperação

| Item | Valor |
|------|-------|
| Testes (antes) | 157/157 |
| Testes (depois) | 158/158 |
| Erros corrigidos | SettingsOverlay (`accept_event`); coluna settings; manilhas Como Jogar; matriz screenshots; overlay retrato |
| Commit Fase 2 (recuperação) | **nenhum** (working tree limpa na auditoria) |
| Commit Fase 3/QA | ver git log após esta sessão |
| Screenshots `final_recovery` | 92 PNGs |
| Push | **não realizado** |
| Arquivos recuperados de corrupção | nenhum |
