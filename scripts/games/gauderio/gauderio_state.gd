class_name GauderioState
extends RefCounted

## Estados explícitos da partida Truco Gaudério.

enum Value {
	MATCH_SETUP,
	DEALING,
	WAITING_FOR_PLAY,
	BOT_THINKING,
	RESOLVING_TRICK,
	WAITING_TRUCO_RESPONSE,
	## Preparados para etapa futura (não usados nesta fase)
	WAITING_ENVIDO_RESPONSE,
	WAITING_FLOR_RESPONSE,
	HAND_RESULT,
	MATCH_RESULT,
}


static func to_string_id(v: Value) -> String:
	match v:
		Value.MATCH_SETUP:
			return "MATCH_SETUP"
		Value.DEALING:
			return "DEALING"
		Value.WAITING_FOR_PLAY:
			return "WAITING_FOR_PLAY"
		Value.BOT_THINKING:
			return "BOT_THINKING"
		Value.RESOLVING_TRICK:
			return "RESOLVING_TRICK"
		Value.WAITING_TRUCO_RESPONSE:
			return "WAITING_TRUCO_RESPONSE"
		Value.WAITING_ENVIDO_RESPONSE:
			return "WAITING_ENVIDO_RESPONSE"
		Value.WAITING_FLOR_RESPONSE:
			return "WAITING_FLOR_RESPONSE"
		Value.HAND_RESULT:
			return "HAND_RESULT"
		Value.MATCH_RESULT:
			return "MATCH_RESULT"
		_:
			return "UNKNOWN"
