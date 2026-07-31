# Settings — CardHub

## Arquivo

`user://cardhub_settings.cfg` (seção `[cardhub]`)

Nunca grava fora de `user://` em runtime.

## Serviço

Autoload `SettingsManager` (`scripts/settings/settings_manager.gd`):

- carrega ao iniciar;
- cria padrões se o arquivo não existir;
- sanitiza valores inválidos;
- salva a cada alteração (`set_value`);
- `reset_to_defaults()`;
- sinais: `setting_changed`, `settings_reloaded`, `settings_reset`.

Testes podem usar `path_override` para isolar o arquivo.

## Categorias e padrões

| Chave | Padrão | Faixa |
| --- | --- | --- |
| master_volume | 0.8 | 0–1 |
| music_volume | 0.5 | 0–1 |
| effects_volume | 0.8 | 0–1 |
| muted | false | bool |
| animations_enabled | true | bool |
| reduced_motion | false | bool |
| reduced_effects | false | bool |
| vibration_enabled | true | bool |
| animation_speed | normal | slow/normal/fast |
| bot_difficulty | normal | easy/normal/hard |
| bot_speed | normal | fast/normal/slow |
| show_valid_cards | true | bool |
| hand_sort | suit | suit/rank/fixed |
| interface_scale | normal | small/normal/large |
| high_contrast | false | bool |
| show_suit_names | false | bool |

## Aplicação

- `show_valid_cards`: só o destaque visual; regras intactas.
- `hand_sort`: `HandSorter` na mão do jogador.
- `interface_scale` / `high_contrast` / `reduced_*`: tema e tweens.
- `bot_speed`: delays do GameBoard.
- `vibration_enabled`: `Input.vibrate_handheld` só em mobile.

## Limitações

Áudio volume/mute preparados, sem mixer definitivo nesta etapa.
