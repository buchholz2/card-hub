# Truco Gaudério — CardHub

## Status desta fase

Implementado: 1 contra 1 humano vs bot, até 12 pontos, Truco/Retruco/Vale 4, empates, manilhas fixas.

Preparado (não jogável ainda): 2v2, online, Envido, Flor.

## Baralho

40 cartas espanholas (sem 8, 9, curingas). Figuras: Sota=10, Cavalo=11, Rei=12.

## Força (menor → maior)

Normais: 4, 5, 6, 7, 10, 11, 12, 1, 2, 3

Manilhas: 7 Ouros < 7 Espadas < 1 Paus < 1 Espadas

Comparação central: `GauderioStrength.compare`.

## Mão

3 cartas cada; até 3 vazas; melhor de 3; sem compra durante a mão.

## Empates

Ver `GauderioHandResolver` e `docs` desta pasta — regras documentadas no código.

## Truco

1 → Truco(2) → Retruco(3) → Vale 4(4). Fugir concede o valor anterior a quem pediu.

## Envido / Flor (próxima etapa)

Documentar e implementar:

- Envido, Real Envido, Falta Envido
- Flor, Contra-flor, Contra-flor e o resto

Estados preparados: `WAITING_ENVIDO_RESPONSE`, `WAITING_FLOR_RESPONSE`.

## Modo Descarte

O modo Alpha antigo permanece em `scenes/GameBoard.tscn` / `scripts/game/*` e voltará na seleção de modos.
