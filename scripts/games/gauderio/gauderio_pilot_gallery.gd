extends Control

## Galeria de desenvolvimento — arquivo piloto V2 (A/B/C) REJEITADO.
## Não altera o visual da partida. Partida real = 3 cartas + arte neutra.

const CARD_SCENE: PackedScene = preload("res://scenes/Card.tscn")

const PILOTS: Array = [
	[CardSuit.ESPADAS, CardRank.V1],
	[CardSuit.OUROS, CardRank.V7],
	[CardSuit.COPAS, CardRank.SOTA],
	[CardSuit.PAUS, CardRank.CAVALO],
	[CardSuit.ESPADAS, CardRank.REI],
]

@onready var _title: Label = $Margin/VBox/Title
@onready var _hint: Label = $Margin/VBox/Hint
@onready var _rows: VBoxContainer = $Margin/VBox/Scroll/Rows
@onready var _back: Button = $Margin/VBox/BackButton
@onready var _fx_host: Control = $FxHost

var _focus_style: String = "a"


func _ready() -> void:
	move_child(_fx_host, get_child_count() - 1)
	CardHubTheme.apply_title_label(_title, 24)
	_title.text = "Arquivo piloto V2 (rejeitado) — só desenvolvimento"
	CardHubTheme.apply_body_label(_hint, true)
	_hint.text = (
		"A/B/C não foram adotados. Teclas 1/2/3 só destacam a linha nesta tela. "
		+ "Partida real: 3 cartas + visual neutro. Isto NÃO é uma mão de partida."
	)
	CardHubTheme.apply_primary_button(_back)
	_back.pressed.connect(_on_back)
	## Galeria liga sprites piloto só aqui; ao sair restaura neutro.
	GauderioCardTextures.apply_gallery_pilot()
	_build()


func _exit_tree() -> void:
	GauderioCardTextures.apply_match_neutral()


func _on_back() -> void:
	GauderioCardTextures.apply_match_neutral()
	SceneNav.go_menu(get_tree())


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_on_back()
		accept_event()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_1:
				_focus_style = "a"
				_hint.text = "Foco: arquivo A — Tradicional (rejeitado). Não altera a partida."
				_build()
			KEY_2:
				_focus_style = "b"
				_hint.text = "Foco: arquivo B — Gaudério premium (rejeitado). Não altera a partida."
				_build()
			KEY_3:
				_focus_style = "c"
				_hint.text = "Foco: arquivo C — Moderna (rejeitado). Não altera a partida."
				_build()


func _build() -> void:
	for c in _rows.get_children():
		c.queue_free()
	var banner := Label.new()
	banner.text = "AMOSTRAS DE ARQUIVO · não é mão · partida = 3 cartas"
	banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CardHubTheme.apply_body_label(banner, true)
	_rows.add_child(banner)
	for style in ["a", "b", "c"]:
		_add_style_row(style)


func _add_style_row(style: String) -> void:
	var box := VBoxContainer.new()
	var names := {
		"a": "A — Tradicional (arquivo · rejeitado)",
		"b": "B — Gaudério premium (arquivo · rejeitado)",
		"c": "C — Moderna (arquivo · rejeitado)",
	}
	var lbl := Label.new()
	lbl.text = names.get(style, style)
	if style == _focus_style:
		lbl.text = "▶ " + lbl.text
	CardHubTheme.apply_title_label(lbl, 18)
	box.add_child(lbl)
	## Grade de amostras isoladas (rótulo por carta) — evita parecer mão de 5.
	var grid := HBoxContainer.new()
	grid.add_theme_constant_override("separation", 14)
	grid.alignment = BoxContainer.ALIGNMENT_CENTER
	var prev := GauderioCardTextures.pilot_style
	GauderioCardTextures.pilot_style = style
	GauderioCardTextures.clear_cache()
	for p in PILOTS:
		grid.add_child(_make_sample(p[0], p[1], Vector2(72, 110)))
	grid.add_child(_make_back_sample(Vector2(72, 110)))
	GauderioCardTextures.pilot_style = prev
	GauderioCardTextures.clear_cache()
	box.add_child(grid)
	_rows.add_child(box)
	var sep := Control.new()
	sep.custom_minimum_size = Vector2(0, 10)
	_rows.add_child(sep)


func _make_sample(suit: String, rank: String, sz: Vector2) -> Control:
	var wrap := VBoxContainer.new()
	wrap.alignment = BoxContainer.ALIGNMENT_CENTER
	var cap := Label.new()
	cap.text = "%s %s" % [GauderioLabels.face_number(rank), suit.substr(0, 1).to_upper()]
	cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CardHubTheme.apply_body_label(cap, true)
	wrap.add_child(cap)
	wrap.add_child(_make_card(suit, rank, sz))
	return wrap


func _make_back_sample(sz: Vector2) -> Control:
	var wrap := VBoxContainer.new()
	wrap.alignment = BoxContainer.ALIGNMENT_CENTER
	var cap := Label.new()
	cap.text = "verso"
	cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CardHubTheme.apply_body_label(cap, true)
	wrap.add_child(cap)
	wrap.add_child(_make_back(sz))
	return wrap


func _make_card(suit: String, rank: String, sz: Vector2) -> CardView:
	var d := CardData.new()
	d.setup(suit, rank)
	d.special_type = CardSpecial.NONE
	var v: CardView = CARD_SCENE.instantiate()
	v.gauderio_style = true
	v.force_original_crop = false
	v.custom_minimum_size = sz
	v.size = sz
	v.apply_data(d)
	v.show_face()
	v.interactable = false
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return v


func _make_back(sz: Vector2) -> CardView:
	var d := CardData.new()
	d.setup(CardSuit.OUROS, CardRank.V1)
	d.special_type = CardSpecial.NONE
	var v: CardView = CARD_SCENE.instantiate()
	v.gauderio_style = true
	v.custom_minimum_size = sz
	v.size = sz
	v.apply_data(d)
	v.show_back()
	v.interactable = false
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return v
