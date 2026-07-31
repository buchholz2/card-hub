extends Control

## Galeria piloto das 6 cartas Gaudério para revisão visual.

const CARD_SCENE: PackedScene = preload("res://scenes/Card.tscn")

@onready var _row: HBoxContainer = $Margin/VBox/Row
@onready var _back: Button = $Margin/VBox/BackButton
@onready var _title: Label = $Margin/VBox/Title


func _ready() -> void:
	CardHubTheme.apply_title_label(_title, 28)
	CardHubTheme.apply_primary_button(_back)
	_back.pressed.connect(func(): SceneNav.go_menu(get_tree()))
	var pilots: Array = [
		[CardSuit.ESPADAS, CardRank.V1],
		[CardSuit.OUROS, CardRank.V7],
		[CardSuit.COPAS, CardRank.SOTA],
		[CardSuit.PAUS, CardRank.CAVALO],
		[CardSuit.ESPADAS, CardRank.REI],
	]
	for p in pilots:
		var d := CardData.new()
		d.setup(p[0], p[1])
		d.special_type = CardSpecial.NONE
		var v: CardView = CARD_SCENE.instantiate()
		v.gauderio_style = true
		_row.add_child(v)
		v.apply_data(d)
		v.show_face()
		v.interactable = false
	var back_card: CardView = CARD_SCENE.instantiate()
	back_card.gauderio_style = true
	_row.add_child(back_card)
	var dummy := CardData.new()
	dummy.setup(CardSuit.OUROS, CardRank.V1)
	back_card.apply_data(dummy)
	back_card.show_back()
	back_card.interactable = false
