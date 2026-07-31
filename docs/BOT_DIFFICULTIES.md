# Dificuldades do Bot — CardHub

## Visão geral

Três dificuldades locais (`BotDifficulty`: easy / normal / hard).  
A escolha sempre passa por `GameRules.valid_plays` / `can_play` antes de ser aceita pelo `GameManager`.

## Informações permitidas

- mão do bot;
- topo do descarte;
- naipe ativo;
- (Hard) quantidade de cartas do humano (`human_card_count`).

## Informações proibidas

- valores/naipes da mão humana;
- ordem do monte de compra;
- cartas futuras / “visão” do deck.

## Fácil

- só considera jogadas válidas;
- preferência simples por comuns; ~30% (determinístico via tamanhos) pode gastar curinga cedo;
- naipe: mais numeroso na mão (empate ouros > copas > espadas > paus);
- nunca joga inválido.

## Normal (atual)

- vitória imediata;
- pressão (2/7/sota) com mão curta;
- comum preservando naipe numeroso;
- curingas por último (Cavalo antes de Rei);
- compra se não houver jogada.

## Difícil

- vitória imediata;
- pressiona quando o humano tem poucas cartas (≤3);
- preserva curingas; Cavalo antes de Rei;
- avalia composição remanescente da mão;
- empates: ordem de naipe documentada + `id` lexicográfico;
- não prevê o monte.

## Velocidade (`bot_speed`)

| Valor | Delay (s) |
| --- | --- |
| fast | 0,25–0,5 |
| normal | 0,6–1,2 |
| slow | 1,2–2,0 |
