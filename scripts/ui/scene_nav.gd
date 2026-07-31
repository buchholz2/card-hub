class_name SceneNav
extends RefCounted

## Rotas centralizadas — evita strings espalhadas e cenas empilhadas.

const MAIN := "res://scenes/Main.tscn"
const GAME_BOARD := "res://scenes/GameBoard.tscn"
const SETTINGS := "res://scenes/Settings.tscn"
const HOW_TO_PLAY := "res://scenes/HowToPlay.tscn"
const CREDITS := "res://scenes/Credits.tscn"


static func go(tree: SceneTree, path: String) -> void:
	if tree == null:
		return
	tree.change_scene_to_file(path)


static func go_menu(tree: SceneTree) -> void:
	go(tree, MAIN)


static func go_game(tree: SceneTree) -> void:
	go(tree, GAME_BOARD)


static func go_settings(tree: SceneTree) -> void:
	go(tree, SETTINGS)


static func go_how_to_play(tree: SceneTree) -> void:
	go(tree, HOW_TO_PLAY)


static func go_credits(tree: SceneTree) -> void:
	go(tree, CREDITS)
