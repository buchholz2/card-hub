# Design Tokens — CardHub Alpha Polish

## Paleta (hex)

| Token | Hex | Uso |
|-------|-----|-----|
| `table_green` | `#0F3D2E` | Mesa |
| `table_green_deep` | `#0A2E22` | Fundo profundo |
| `table_green_mid` | `#164A38` | Destaques de felt |
| `paper_cream` | `#F3EBD8` | Papel / painéis claros |
| `paper_cream_dark` | `#E8DEC8` | Papel escurecido |
| `bordo` | `#6B1E2A` | Primário / Truco |
| `bordo_light` | `#8A2E3A` | Hover primário |
| `aged_gold` | `#C4A35A` | Títulos / bordas |
| `aged_gold_dim` | `#9A7F3E` | Borda secundária |
| `leather` | `#5C3A21` | Secundário |
| `leather_dark` | `#3D2615` | Painéis escuros |
| `ink` | `#1A1410` | Texto em creme |
| `text_light` | `#F5F0E6` | Texto em escuro |
| `text_muted` | `#C9BFAE` | Texto auxiliar |
| `danger` | `#8B2E2E` | Fugir / ações perigosas |
| `accept` | `#2E6B4A` | Aceitar |
| `ghost_border` | `#C4A35A66` | Ghost |

### Contraste

- Texto claro sobre verde profundo: razão estimada > 7:1
- Texto em creme sobre bordô: > 4.5:1
- Alto contraste: borda branca + papel `#FFF8EC` + texto branco em fundos escuros

## Tipografia (px @ escala normal)

| Papel | Tamanho |
|-------|---------|
| Título principal | 56 |
| Título de tela | 36 |
| Subtítulo | 20 |
| Placar | 22 |
| Botão principal | 18 |
| Botão secundário | 16 |
| Corpo | 16 |
| Auxiliar | 13 |
| Mensagens de partida | 15 |
| Números de pontuação | 28 |

Escalas: small ×0.88 · normal ×1.0 · large ×1.22

## Toque

- Mínimo recomendado: **48×48 px**
- Botões de ação da mesa: altura ≥ 48
- Ícones clicáveis: área ≥ 48 mesmo se o glyph for menor

## Animações (base)

| Token | Duração |
|-------|---------|
| `ui_enter` | 0.35–0.45 s |
| `button_press` | 0.08 s |
| `card_deal` | 0.28 s |
| `card_travel` | 0.22 s |
| `card_impact` | 0.12 s |
| `modal_in` | 0.22 s |
| `modal_out` | 0.16 s |
| `stamp_truco` | 0.9–1.1 s |
| `score_tick` | 0.25 s |

Com `reduced_motion`: duração ≈ min(base×0.15, 0.08) ou 0 se animações desligadas.  
Com `reduced_effects`: sem sombra/pulse.

## Botões — variantes

| Variante | Fundo | Uso |
|----------|-------|-----|
| Primary | Bordô | Ação principal |
| Secondary | Couro | Navegação |
| Danger | `#8B2E2E` | Fugir / sair destrutivo |
| Ghost | Transparente + borda ouro | Terciário |
| Icon | Quadrado ≥48 | Só ícone |
| Truco | Bordô forte | Pedido de Truco |
| Accept | Verde musgo | Aceitar |
| Refuse | Danger | Fugir |
| Disabled | Couro 45% | Indisponível |

Estados: normal · hover · pressed · focus · disabled · loading

## Painéis

| Variante | Uso |
|----------|-----|
| Menu | Couro escuro + ouro |
| Modal | Couro + overlay dim |
| HUD | Verde profundo translúcido |
| Badge | Ouro/creme compacto |

## Implementação

Fonte de verdade no código: `scripts/ui/cardhub_theme.gd` (`CardHubTheme`).
