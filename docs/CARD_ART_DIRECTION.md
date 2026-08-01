# Direção de arte — baralho Truco Gaudério

**Status (2026-07-31):** piloto **redraw_ai** (IA de imagem) em preview na mesa.  
`redraw_v1` (formas programáticas) **rejeitado**. A/B/C rejeitados.  
Folha espanhola = referência estrutural/visual; recortes em `reference_crops/`.

## Decisão atual

| Item | Decisão |
| --- | --- |
| Estilo A / B / C | **Rejeitados** |
| redraw_v1 (programático) | **Rejeitado** (simplório / ícone) |
| redraw_ai (IA de imagem) | **Piloto em preview** (6 cartas + verso) |
| Folha de referência | Estrutura + identidade (`references/spanish_deck_sheet/`) |
| Recortes | 40 em `reference_crops/` — **não** são arte de jogo |
| Produzir 40 redesenhadas agora | **Não** — aguardar aprovação do piloto IA |
| Distribuição | **3 cartas** por jogador |

## Motivos da rejeição do piloto

- Três estilos quase iguais
- Linguagens inconsistentes entre Sota / Cavalo / Rei
- Rei com cara de fantasia medieval
- Cavalo com cara de gravura monocromática
- Sota com cara de retrato isolado
- Aparência forte de geração por IA
- Molduras e texturas excessivamente carregadas
- Não formam um baralho coerente

## Pipeline futura (obrigatória)

1. **Uma única moldura** compartilhada por todas as cartas.
2. **Um único sistema tipográfico** (número TL / número BR invertido / nome da figura).
3. **Símbolos vetoriais consistentes** (Ouros, Copas, Espadas, Paus).
4. **Cartas numéricas montadas programaticamente** (1–7) com pips + moldura + tipografia.
5. **12 ilustrações finais** apenas:
   - 4 Sotas
   - 4 Cavalos
   - 4 Reis
6. Todas as figuras com o **mesmo traço, paleta, luz, proporção e enquadramento**.
7. **Fundo marfim limpo**.
8. Aparência de **gravura colorida** (não render fotográfico).
9. **Sem** fantasia medieval.
10. **Sem** textura envelhecida forte.
11. **Legibilidade prioritária no celular**.

## Template visual vazio

Cena: `scenes/games/gauderio/CardArtTemplate.tscn`  
Desenho: `GauderioNeutralArt.draw_template` / `gauderio_card_art_template.gd`

Contém (sem personagens):

- moldura definitiva provisória
- número superior
- número inferior invertido (área)
- área do símbolo
- área reservada à ilustração
- nome da figura
- estados: seleção e manilha

## Integração técnica

| Contexto | Comportamento |
| --- | --- |
| `GauderioBoard` | `GauderioCardTextures.apply_match_neutral()` |
| `PilotGallery` | Liga `pilot_v2` só na tela; ao sair restaura neutro |
| `CardView` | Se neutro → `GauderioNeutralArt`; senão sprites/galeria |

## Fora de escopo desta etapa

- Envido, Flor, 2v2, multiplayer
- Mudança de regras do Truco
- Baralho ilustrado completo (40 faces)
