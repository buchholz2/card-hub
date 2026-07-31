extends Control

## Como jogar — regras curtas com exemplos de Card.tscn.

const CARD_SCENE: PackedScene = preload("res://scenes/Card.tscn")

@onready var _title: Label = $Margin/VBox/TitleLabel
@onready var _content: VBoxContainer = $Margin/VBox/Scroll/Content
@onready var _back: Button = $Margin/VBox/BackButton
@onready var _background: Control = $Background


func _ready() -> void:
	_apply_chrome()
	_build_content()
	_back.pressed.connect(func(): SceneNav.go_menu(get_tree()))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		SceneNav.go_menu(get_tree())
		accept_event()


func _apply_chrome() -> void:
	if _background is TableFelt:
		(_background as TableFelt).base_color = CardHubTheme.TABLE_GREEN_DEEP
		(_background as TableFelt).queue_redraw()
	CardHubTheme.apply_title_label(_title, 36)
	CardHubTheme.apply_primary_button(_back)
	_back.custom_minimum_size = Vector2(180, 48)


func _build_content() -> void:
	_paragraph("Fique sem cartas para vencer.")
	_paragraph("Jogue uma carta do mesmo naipe ou do mesmo valor.")
	_paragraph("Compre quando não possuir uma jogada válida.")

	_heading("Cartas especiais")
	_special_row(CardSuit.OUROS, CardRank.V2, "2 — adversário compra 2 e perde o turno.")
	_special_row(CardSuit.COPAS, CardRank.V7, "7 — adversário perde o turno.")
	_special_row(CardSuit.ESPADAS, CardRank.SOTA, "Sota — pula o adversário no modo 1v1.")
	_special_row(CardSuit.PAUS, CardRank.CAVALO, "Cavalo — escolha o próximo naipe.")
	_special_row(CardSuit.OUROS, CardRank.REI, "Rei — escolha o naipe e o adversário compra 4.")


func _heading(text: String) -> void:
	var lbl := Label.new()
	lbl.text = text
	CardHubTheme.apply_title_label(lbl, 22)
	_content.add_child(lbl)


func _paragraph(text: String) -> void:
	var lbl := Label.new()
	lbl.text = text
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CardHubTheme.apply_body_label(lbl)
	_content.add_child(lbl)


func _special_row(suit: String, rank: String, desc: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var card: CardView = CARD_SCENE.instantiate()
	row.add_child(card)
	var data := CardData.new()
	data.setup(suit, rank)
	card.apply_data(data)
	card.show_face()
	card.interactable = false
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.custom_minimum_size = Vector2(78, 110)
	card.scale = Vector2(0.82, 0.82)
	var lbl := Label.new()
	lbl.text = desc
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	CardHubTheme.apply_body_label(lbl)
	row.add_child(lbl)
	_content.add_child(row)
