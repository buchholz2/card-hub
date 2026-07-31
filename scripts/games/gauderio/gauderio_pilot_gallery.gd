extends Control

## Galeria de aprovação V2 — três direções originais CardHub (A/B/C).
## Teclas 1/2/3 escolhem o estilo da partida (dev). Tatú só na coluna de referência opcional.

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


func _ready() -> void:
	move_child(_fx_host, get_child_count() - 1)
	CardHubTheme.apply_title_label(_title, 24)
	_title.text = "Arte piloto V2 — escolha A / B / C"
	CardHubTheme.apply_body_label(_hint, true)
	_hint.text = "Dev: 1=Tradicional · 2=Gaudério premium · 3=Moderna. Padrão do jogo: B."
	CardHubTheme.apply_primary_button(_back)
	_back.pressed.connect(func(): SceneNav.go_menu(get_tree()))
	GauderioCardTextures.use_sprites = true
	GauderioCardTextures.art_pack = "pilot_v2"
	_build()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		SceneNav.go_menu(get_tree())
		accept_event()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_1:
				_set_style("a", "Estilo A — Tradicional elegante")
			KEY_2:
				_set_style("b", "Estilo B — Gaudério premium")
			KEY_3:
				_set_style("c", "Estilo C — Moderna limpa")


func _set_style(style: String, label: String) -> void:
	GauderioCardTextures.set_pilot_style(style)
	_hint.text = label + "  (aplicado à partida)"
	_build()


func _build() -> void:
	for c in _rows.get_children():
		c.queue_free()
	for style in ["a", "b", "c"]:
		_add_style_row(style)


func _add_style_row(style: String) -> void:
	var box := VBoxContainer.new()
	var names := {
		"a": "A — Tradicional elegante",
		"b": "B — Gaudério premium (padrão)",
		"c": "C — Moderna limpa",
	}
	var lbl := Label.new()
	lbl.text = names.get(style, style)
	CardHubTheme.apply_title_label(lbl, 18)
	box.add_child(lbl)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	var prev := GauderioCardTextures.pilot_style
	GauderioCardTextures.pilot_style = style
	GauderioCardTextures.clear_cache()
	for p in PILOTS:
		row.add_child(_make_card(p[0], p[1], Vector2(86, 132)))
	row.add_child(_make_back(Vector2(86, 132)))
	GauderioCardTextures.pilot_style = prev
	GauderioCardTextures.clear_cache()
	box.add_child(row)
	_rows.add_child(box)
	var sep := Control.new()
	sep.custom_minimum_size = Vector2(0, 10)
	_rows.add_child(sep)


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
