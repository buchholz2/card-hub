# Auditoria visual — CardHub (baseline)

Data: 2026-08-01  
Commit base: `eeb42c0`

## Telas auditadas

| Tela | Estado baseline | Problemas observados |
|------|-----------------|----------------------|
| Menu principal | Funcional | Espaço vertical denso; modos futuros como botões disabled genéricos; Sair sempre visível |
| Mesa Gaudério | Funcional | Placar/status em faixa fina; áreas laterais vazias (“2v2 futuro”); feedback do bot limitado |
| Modal Truco | Funcional | Hierarquia Aceitar/Fugir/Raise ok, mas estilos pouco diferenciados |
| Resultado | Funcional | Painel básico; poucas estatísticas; animação mínima |
| Configurações | Funcional | Seções presentes; visual ainda “lista utilitária” |
| Como Jogar | Funcional | Texto denso; pouco uso visual do baralho final |
| Mobile / paisagem | Parcial | Safe area e Sair em mobile a melhorar |

## Componentes

| Componente | Notas |
|------------|-------|
| `CardHubTheme` | Já centraliza paleta e botões; faltam variantes Danger/Ghost/Truco/Accept e tokens documentados |
| Botões | Primary/Secondary; estados hover/pressed/disabled/focus existentes |
| Mesa | Felt procedural; cartas finais via `final_mixed` |
| Áudio | `AudioManager` stub (no-op) |
| Pausa | Ausente na partida Gaudério |
| InputMap | Ações padrão Godot; faltam pause / select_card / request_truco |

## Contraste e toque

- Paleta verde/bordô/creme/dourado adequada ao tema adulto
- Touch targets ~48px a validar em todos os botões
- Alto contraste e escala de interface já no SettingsManager

## Controles (pós-polimento)

InputMap adicionado: `pause`, `select_card_left/right`, `play_selected_card`, `request_truco`, `hide_card`.
Escape/B abre pausa na mesa. Foco inicial no Continuar / Aceitar.

## Acessibilidade

- Reduzir movimento encurta tweens via SettingsFacade
- Vibração no-op seguro no desktop
- Touch mínimo 48×48 nos botões temáticos
- Alto contraste preservado no tema
