extends Control

## Galeria de aprovação — CC0 original × adaptação CardHub × mobile.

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
	_title.text = "Aprovação visual — Cartas Tatú / CardHub"
	CardHubTheme.apply_body_label(_hint, true)
	_hint.text = "Colunas: original CC0 · adaptação CardHub · mobile. Dev: B alterna verso A/B."
	CardHubTheme.apply_primary_button(_back)
	_back.pressed.connect(func(): SceneNav.go_menu(get_tree()))
	GauderioCardTextures.use_sprites = true
	_build_rows()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		SceneNav.go_menu(get_tree())
		accept_event()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_B:
			GauderioCardTextures.back_variant = 1 - GauderioCardTextures.back_variant
			GauderioCardTextures.clear_cache()
			_hint.text = "Verso ativo: %s" % ("A" if GauderioCardTextures.back_variant == 0 else "B")
			_build_rows()


func _build_rows() -> void:
	for child in _rows.get_children():
		child.queue_free()
	_add_header_row()
	for p in PILOTS:
		_add_pilot_row(p[0], p[1])
	_add_backs_row()


func _add_header_row() -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	for t in ["Original CC0", "CardHub", "Mobile"]:
		var lbl := Label.new()
		lbl.text = t
		lbl.custom_minimum_size = Vector2(100, 0)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		CardHubTheme.apply_title_label(lbl, 16)
		row.add_child(lbl)
	_rows.add_child(row)


func _add_pilot_row(suit: String, rank: String) -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	var lbl := Label.new()
	lbl.text = "%s %s" % [GauderioLabels.face_number(rank), suit.capitalize()]
	CardHubTheme.apply_body_label(lbl)
	box.add_child(lbl)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(_make_card(suit, rank, true, false, Vector2(90, 132)))
	row.add_child(_make_card(suit, rank, false, false, Vector2(90, 132)))
	row.add_child(_make_card(suit, rank, false, false, Vector2(56, 82)))
	box.add_child(row)
	_rows.add_child(box)


func _add_backs_row() -> void:
	var box := VBoxContainer.new()
	var lbl := Label.new()
	lbl.text = "Versos CardHub (A / B)"
	CardHubTheme.apply_title_label(lbl, 18)
	box.add_child(lbl)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(_make_back_card(0, Vector2(90, 132)))
	row.add_child(_make_back_card(1, Vector2(90, 132)))
	row.add_child(_make_back_card(0, Vector2(56, 82)))
	box.add_child(row)
	_rows.add_child(box)


func _make_card(suit: String, rank: String, original: bool, _unused: bool, sz: Vector2) -> CardView:
	var d := CardData.new()
	d.setup(suit, rank)
	d.special_type = CardSpecial.NONE
	var v: CardView = CARD_SCENE.instantiate()
	v.gauderio_style = true
	v.force_original_crop = original
	v.custom_minimum_size = sz
	v.size = sz
	v.apply_data(d)
	v.show_face()
	v.interactable = false
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return v


func _make_back_card(variant: int, sz: Vector2) -> CardView:
	var d := CardData.new()
	d.setup(CardSuit.OUROS, CardRank.V1)
	d.special_type = CardSpecial.NONE
	var v: CardView = CARD_SCENE.instantiate()
	v.gauderio_style = true
	v.back_variant_override = variant
	v.custom_minimum_size = sz
	v.size = sz
	v.apply_data(d)
	v.show_back()
	v.interactable = false
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return v
