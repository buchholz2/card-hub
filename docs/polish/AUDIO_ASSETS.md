# Assets de áudio — CardHub

## Política

- Sons originais gerados proceduralmente (Python) ou CC0 com licença comprovada
- Nenhuma cópia de jogos comerciais
- Jogo continua funcional se um arquivo estiver ausente
- Volumes apenas via buses / `AudioManager` + SettingsManager

## Buses previstos

| Bus | Uso |
|-----|-----|
| Master | Volume geral / mute |
| Music | Música (opcional) |
| SFX | Cartas, Truco, resultados |
| UI | Hover, clique, toggle |
| Ambience | Mesa (opcional, baixo) |

## Inventário

| ID | Arquivo | Origem | Status |
|----|---------|--------|--------|
| — | — | — | Infraestrutura pendente (Fase 8–10) |

## Normalização

- Peak alvo ~ -6 dBFS
- Duração típica UI/cartas: 40–250 ms
- Truco/resultados: até ~600 ms

## Música

Decisão pendente: só incluir se qualidade original for aceitável.
Caso contrário, manter apenas buses e registrar necessidade de composição humana.
