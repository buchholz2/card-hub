# Assets de áudio — CardHub

## Política

- Sons originais gerados proceduralmente (Python) ou CC0 com licença comprovada
- Nenhuma cópia de jogos comerciais
- Jogo continua funcional se um arquivo estiver ausente
- Volumes apenas via buses / `AudioManager` + SettingsManager

## Regeneração

```bash
python tools/generate_polish_sfx.py
```

Saída: `assets/audio/sfx/*.wav` (16-bit mono, 44100 Hz, pico normalizado ~ -6 dBFS).

## Buses previstos

| Bus | Uso |
|-----|-----|
| Master | Volume geral / mute |
| Music | Música (opcional) |
| SFX | Cartas, Truco, resultados |
| UI | Hover, clique, toggle |
| Ambience | Mesa (opcional, baixo) |

## Inventário SFX (`assets/audio/sfx/`)

| Arquivo | Categoria | Origem | Duração | Sample rate |
|---------|-----------|--------|---------|-------------|
| `ui_hover.wav` | UI | original procedural Python | 40 ms | 44100 Hz |
| `ui_click.wav` | UI | original procedural Python | 60 ms | 44100 Hz |
| `ui_back.wav` | UI | original procedural Python | 80 ms | 44100 Hz |
| `ui_toggle.wav` | UI | original procedural Python | 70 ms | 44100 Hz |
| `ui_slider.wav` | UI | original procedural Python | 40 ms | 44100 Hz |
| `ui_error.wav` | UI | original procedural Python | 120 ms | 44100 Hz |
| `card_deal.wav` | Cartas | original procedural Python | 100 ms | 44100 Hz |
| `card_select.wav` | Cartas | original procedural Python | 50 ms | 44100 Hz |
| `card_play.wav` | Cartas | original procedural Python | 90 ms | 44100 Hz |
| `card_table_hit.wav` | Cartas | original procedural Python | 80 ms | 44100 Hz |
| `card_flip.wav` | Cartas | original procedural Python | 100 ms | 44100 Hz |
| `card_collect.wav` | Cartas | original procedural Python | 150 ms | 44100 Hz |
| `card_shuffle.wav` | Cartas | original procedural Python | 300 ms | 44100 Hz |
| `truco_call.wav` | Truco | original procedural Python | 250 ms | 44100 Hz |
| `retruco_call.wav` | Truco | original procedural Python | 300 ms | 44100 Hz |
| `vale4_call.wav` | Truco | original procedural Python | 350 ms | 44100 Hz |
| `truco_accept.wav` | Truco | original procedural Python | 150 ms | 44100 Hz |
| `truco_flee.wav` | Truco | original procedural Python | 180 ms | 44100 Hz |
| `round_win.wav` | Resultados | original procedural Python | 200 ms | 44100 Hz |
| `round_draw.wav` | Resultados | original procedural Python | 150 ms | 44100 Hz |
| `round_lose.wav` | Resultados | original procedural Python | 200 ms | 44100 Hz |
| `point_gain.wav` | Resultados | original procedural Python | 120 ms | 44100 Hz |
| `match_win.wav` | Resultados | original procedural Python | 500 ms | 44100 Hz |
| `match_lose.wav` | Resultados | original procedural Python | 400 ms | 44100 Hz |

Formato de todos os itens acima: **PCM 16-bit, mono**.

## Placeholders

| Diretório | Conteúdo |
|-----------|----------|
| `assets/audio/music/` | `.gitkeep` (música pendente) |
| `assets/audio/ambience/` | `.gitkeep` (ambiente pendente) |

## Normalização

- Peak alvo ~ -6 dBFS (aplicado no script de geração)
- Duração típica UI/cartas: 40–300 ms
- Truco/resultados: até ~500 ms

## Música

Decisão pendente: só incluir se qualidade original for aceitável.
Caso contrário, manter apenas buses e registrar necessidade de composição humana.
