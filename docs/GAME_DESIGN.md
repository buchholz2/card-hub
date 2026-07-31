# Game Design — CardHub

## Visão

**CARDHUB** é um jogo de cartas original para mobile e Steam.

**Modo principal:** **Truco Gaudério** (ver `docs/TRUCO_GAUDERIO.md`).

**Modo adicional (preservado):** **Modo Descarte** — antigo “Modo Clássico” Alpha (7 cartas, compra, efeitos). Voltará na seleção de modos; não é o modo principal.

## Modo Descarte — regras (legado Alpha)

| Item | Definição |
| --- | --- |
| Jogadores | 1 humano vs 1 bot local |
| Objetivo | Ficar sem cartas |
| Baralho | 40 cartas espanholas |
| Distribuição | 7 + 7 + 1 descarte + 25 compra |

### Compatibilidade

Jogável se:
- mesmo **naipe ativo**; ou
- mesmo **valor** do topo; ou
- **Cavalo** / **Rei** (curinga).

Naipe ativo: normalmente o naipe do topo; após Cavalo/Rei, o naipe escolhido vale até nova carta concreta.

### Efeitos

| Carta | Efeito |
| --- | --- |
| **2** | Adversário compra 2 e perde o turno; **quem jogou continua** |
| **7** | Adversário perde o turno; **quem jogou continua** |
| **Sota** | Em 1v1 = pular turno; **quem jogou continua** (no multiplayer futuro: inverter sentido) |
| **Cavalo** | Escolhe naipe; **turno passa** depois |
| **Rei** | Escolhe naipe; adversário compra 4 e perde o turno; **quem jogou continua** |

Sem empilhamento de efeitos.

### Compra

- Só compra se **não** houver jogada válida.
- Uma compra por turno.
- Carta comprada válida → pode jogar imediatamente (ou passar).
- Carta inválida → turno passa.
- Mesmas regras para o bot (bot joga compra válida na hora).

### Carta inicial

A primeira carta do descarte **não ativa efeito**.

### Vitória imediata

Ao jogar a **última** carta válida, a partida termina **na hora** — efeitos pendentes (incluindo escolha de naipe) **não** são resolvidos.

### Reciclagem da compra

Compra vazia → cartas do descarte (exceto topo) voltam à compra e são embaralhadas.

### Máquina de estados

`SETUP` → `HUMAN_TURN` / `HUMAN_DRAW_RESULT` / `HUMAN_CHOOSING_SUIT` → `BOT_TURN` / `BOT_CHOOSING_SUIT` → `RESOLVING_EFFECT` → `GAME_OVER`

### Bot (Alpha 2A)

Três dificuldades: **Fácil**, **Normal**, **Difícil**. Detalhes em `docs/BOT_DIFFICULTIES.md`.  
Velocidade configurável (rápida / normal / lenta). Nunca vê a mão humana.

### Configurações (Alpha 2A)

Persistidas em `user://cardhub_settings.cfg`. Ver `docs/SETTINGS.md` e `docs/ACCESSIBILITY.md`.

### Futuro

Multiplayer, ranking, Steamworks, áudio definitivo — fora desta etapa.
