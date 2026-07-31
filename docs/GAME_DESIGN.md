# Game Design — CardHub

## Visão

**CARDHUB** é um jogo de cartas original para mobile e Steam. O primeiro modo jogável é o **Modo Clássico CardHub**: ritmo de descarte compatível (inspiração de fluidez tipo UNO), baralho espanhol e identidade visual inspirada em truco espanhol — **sem** ser cópia de UNO nem truco tradicional.

## Modo Clássico — regras definitivas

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

Ao jogar a **última** carta válida, a partida termina **na hora** — efeitos pendentes (incluindo escolha de naipe) **não** são resolvidos. Decisão documentada para simplicidade e clareza de fim de jogo.

### Reciclagem da compra

Compra vazia → cartas do descarte (exceto topo) voltam à compra e são embaralhadas. Se não houver cartas suficientes para um efeito (+2/+4), compra-se o disponível sem travar.

### Máquina de estados

`SETUP` → `HUMAN_TURN` / `HUMAN_DRAW_RESULT` / `HUMAN_CHOOSING_SUIT` → `BOT_TURN` / `BOT_CHOOSING_SUIT` → `RESOLVING_EFFECT` → `GAME_OVER`

Um estado ativo por vez; cliques bloqueados no turno do bot e na escolha de naipe; nada após `GAME_OVER`.

### Bot

Prioridade: vitória → pressão (2/7/sota/rei) → comum preservando naipe numeroso → curingas por último → comprar. Naipe: mais frequente na mão; empate na ordem **ouros > copas > espadas > paus**. Delay 0,6–1,2 s. Não vê a mão humana.

### Futuro

Multiplayer, ranking, bot avançado, novos modos — fora desta etapa.
