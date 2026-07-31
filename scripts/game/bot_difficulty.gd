class_name BotDifficulty
extends RefCounted

## Identificadores de dificuldade do bot local.

const EASY := "easy"
const NORMAL := "normal"
const HARD := "hard"

const ALL: Array[String] = [EASY, NORMAL, HARD]


static func display_name(id: String) -> String:
	match id:
		EASY:
			return "Fácil"
		HARD:
			return "Difícil"
		_:
			return "Normal"
