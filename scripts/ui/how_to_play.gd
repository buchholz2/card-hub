extends Control

## Como jogar — Truco Gaudério (modo principal).

const CARD_SCENE: PackedScene = preload("res://scenes/Card.tscn")

@onready var _title: Label = $Margin/VBox/TitleLabel
@onready var _content: VBoxContainer = $Margin/VBox/Scroll/Content
@onready var _back: Button = $Margin/VBox/BackButton
@onready var _background: Control = $Background


func _ready() -> void:
	GauderioCardTextures.apply_match_redraw_preview()
	_apply_chrome()
	_build_content()
	add_child(preload("res://scripts/ui/rotate_device_overlay.gd").new())
	_back.pressed.connect(func(): SceneNav.go_menu(get_tree()))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		SceneNav.go_menu(get_tree())
		get_viewport().set_input_as_handled()


func _apply_chrome() -> void:
	if _background is TableFelt:
		(_background as TableFelt).base_color = CardHubTheme.TABLE_GREEN_DEEP
		(_background as TableFelt).queue_redraw()
	CardHubTheme.apply_title_label(_title, 36)
	_title.text = "Como jogar — Truco Gaudério"
	CardHubTheme.apply_primary_button(_back)
	_back.custom_minimum_size = Vector2(180, 48)


func _build_content() -> void:
	_paragraph("Cada participante recebe 3 cartas.")
	_paragraph("Não existe compra de carta durante a mão.")
	_paragraph("Cada mão tem até 3 rodadas. Vence a rodada quem joga a carta mais forte.")
	_paragraph("Vence a mão quem ganhar duas rodadas.")
	_paragraph("A partida atual termina em 12 pontos.")

	_heading("Ordem normal (menor → maior)")
	_paragraph("4 · 5 · 6 · 7 · 10 · 11 · 12 · 1 · 2 · 3")

	_heading("Manilhas (mais fortes)")
	_manilha_row(CardSuit.OUROS, CardRank.V7, "7 de Ouros")
	_manilha_row(CardSuit.ESPADAS, CardRank.V7, "7 de Espadas")
	_manilha_row(CardSuit.PAUS, CardRank.V1, "1 de Paus")
	_manilha_row(CardSuit.ESPADAS, CardRank.V1, "1 de Espadas — a maior")

	_heading("Truco")
	_paragraph("A mão começa valendo 1.")
	_paragraph("Truco → 2 · Retruco → 3 · Vale 4 → 4.")
	_paragraph("Ao receber um pedido: Aceitar, Fugir ou Aumentar (quando permitido).")
	_paragraph("Se fugir, o adversário recebe o valor anterior da mão.")

	_heading("Em breve")
	_paragraph("Envido e Flor serão adicionados em uma etapa futura.")
	_paragraph("2 contra 2 e jogo online estão em desenvolvimento.")
	_paragraph("O Modo Descarte permanece como modo adicional futuro (não faz parte das regras atuais).")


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


func _manilha_row(suit: String, rank: String, desc: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var card: CardView = CARD_SCENE.instantiate()
	row.add_child(card)
	var data := CardData.new()
	data.setup(suit, rank)
	data.special_type = CardSpecial.NONE
	card.gauderio_style = true
	card.apply_data(data)
	card.show_face()
	card.interactable = false
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.custom_minimum_size = Vector2(72, 102)
	card.scale = Vector2(0.85, 0.85)
	var lbl := Label.new()
	lbl.text = desc
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	CardHubTheme.apply_body_label(lbl)
	row.add_child(lbl)
	_content.add_child(row)
