class_name MatchState
extends RefCounted

## Estados explícitos da partida (Modo Clássico).

enum Value {
	SETUP,
	HUMAN_TURN,
	HUMAN_DRAW_RESULT,
	HUMAN_CHOOSING_SUIT,
	BOT_TURN,
	BOT_CHOOSING_SUIT,
	RESOLVING_EFFECT,
	GAME_OVER,
}


static func to_string_name(state: Value) -> String:
	match state:
		Value.SETUP:
			return "SETUP"
		Value.HUMAN_TURN:
			return "HUMAN_TURN"
		Value.HUMAN_DRAW_RESULT:
			return "HUMAN_DRAW_RESULT"
		Value.HUMAN_CHOOSING_SUIT:
			return "HUMAN_CHOOSING_SUIT"
		Value.BOT_TURN:
			return "BOT_TURN"
		Value.BOT_CHOOSING_SUIT:
			return "BOT_CHOOSING_SUIT"
		Value.RESOLVING_EFFECT:
			return "RESOLVING_EFFECT"
		Value.GAME_OVER:
			return "GAME_OVER"
		_:
			return "UNKNOWN"
