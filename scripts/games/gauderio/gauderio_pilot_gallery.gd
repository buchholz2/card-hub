extends Control

## Galeria comparativa — três estilos piloto (A / B / C).
## Dev: teclas 1/2/3 definem match_style; não aparece no menu do jogador.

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
@onready var _scroll: ScrollContainer = $Margin/VBox/Scroll
@onready var _rows: VBoxContainer = $Margin/VBox/Scroll/Rows
@onready var _back: Button = $Margin/VBox/BackButton
@onready var _fx_host: Control = $FxHost


func _ready() -> void:
	move_child(_fx_host, get_child_count() - 1)
	CardHubTheme.apply_title_label(_title, 26)
	_title.text = "Propostas visuais — Truco Gaudério"
	CardHubTheme.apply_body_label(_hint, true)
	_hint.text = "Dev: teclas 1 / 2 / 3 definem o estilo da partida (temporário). Galeria mostra os três."
	CardHubTheme.apply_primary_button(_back)
	_back.pressed.connect(func(): SceneNav.go_menu(get_tree()))
	_build_rows()
	## Demo leve dos carimbos
	await get_tree().create_timer(0.4).timeout
	if is_instance_valid(self):
		GauderioFx.stamp_truco(_fx_host)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		SceneNav.go_menu(get_tree())
		accept_event()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_1:
				GauderioArtConfig.set_dev_style(GauderioArtStyle.Id.TRADITIONAL)
				_flash_dev("Match → Estilo A")
			KEY_2:
				GauderioArtConfig.set_dev_style(GauderioArtStyle.Id.GAUDERIO)
				_flash_dev("Match → Estilo B")
			KEY_3:
				GauderioArtConfig.set_dev_style(GauderioArtStyle.Id.MODERN)
				_flash_dev("Match → Estilo C")


func _flash_dev(msg: String) -> void:
	_hint.text = msg + "  (só desenvolvimento)"
	GauderioFx.stamp_label(_fx_host, msg, CardHubTheme.AGED_GOLD, 0.7)


func _build_rows() -> void:
	for child in _rows.get_children():
		child.queue_free()
	for style in [
		GauderioArtStyle.Id.TRADITIONAL,
		GauderioArtStyle.Id.GAUDERIO,
		GauderioArtStyle.Id.MODERN,
	]:
		_add_style_row(style)


func _add_style_row(style: int) -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	var lbl := Label.new()
	lbl.text = GauderioArtStyle.display_name(style)
	CardHubTheme.apply_title_label(lbl, 18)
	box.add_child(lbl)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	for p in PILOTS:
		row.add_child(_make_card(p[0], p[1], style, true))
	row.add_child(_make_card(CardSuit.OUROS, CardRank.V1, style, false))
	box.add_child(row)
	_rows.add_child(box)
	## Separador
	var sep := Control.new()
	sep.custom_minimum_size = Vector2(0, 12)
	_rows.add_child(sep)


func _make_card(suit: String, rank: String, style: int, face: bool) -> CardView:
	var d := CardData.new()
	d.setup(suit, rank)
	d.special_type = CardSpecial.NONE
	var v: CardView = CARD_SCENE.instantiate()
	v.gauderio_style = true
	v.art_style_override = style
	v.custom_minimum_size = Vector2(88, 128)
	v.apply_data(d)
	if face:
		v.show_face()
	else:
		v.show_back()
	v.interactable = false
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return v
