class_name AudioManager
extends Node

## Pontos de áudio do CardHub. Funciona sem arquivos (no-op seguro).

enum Sfx {
	PLAY_CARD,
	DRAW_CARD,
	INVALID,
	SPECIAL,
	WIN,
	LOSE,
	BUTTON,
}


func play_sfx(kind: Sfx) -> void:
	## Sons provisórios: silêncio se não houver stream.
	## Hooks prontos para assets futuros em res://assets/audio/.
	match kind:
		Sfx.PLAY_CARD, Sfx.DRAW_CARD, Sfx.INVALID, Sfx.SPECIAL, Sfx.WIN, Sfx.LOSE, Sfx.BUTTON:
			pass


func play_button() -> void:
	play_sfx(Sfx.BUTTON)


func play_card() -> void:
	play_sfx(Sfx.PLAY_CARD)


func play_draw() -> void:
	play_sfx(Sfx.DRAW_CARD)


func play_invalid() -> void:
	play_sfx(Sfx.INVALID)


func play_special() -> void:
	play_sfx(Sfx.SPECIAL)


func play_win() -> void:
	play_sfx(Sfx.WIN)


func play_lose() -> void:
	play_sfx(Sfx.LOSE)
