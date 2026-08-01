class_name CardView
extends Control

## View reutilizável de carta (frente/verso) com input e feedback visual.

signal card_pressed(card_view: CardView)

@onready var _panel: Panel = $Panel
@onready var _face_root: Control = $Panel/FaceRoot
@onready var _face_tex: TextureRect = $Panel/FaceRoot/FaceTexture
@onready var _rank_tl: Label = $Panel/FaceRoot/RankTL
@onready var _suit_tl: Control = $Panel/FaceRoot/SuitTL
@onready var _rank_br: Label = $Panel/FaceRoot/InvertedCorner/RankBR
@onready var _suit_br: Control = $Panel/FaceRoot/InvertedCorner/SuitBR
@onready var _center_art: Control = $Panel/FaceRoot/CenterArt
@onready var _back_root: Control = $Panel/BackRoot
@onready var _back_tex: TextureRect = $Panel/BackRoot/BackTexture

var data: CardData
var face_up: bool = true:
	set(value):
		face_up = value
		_apply_face()

var interactable: bool = false
var playable_hint: bool = false:
	set(value):
		playable_hint = value
		_refresh_visual_state()

var selected: bool = false:
	set(value):
		selected = value
		_refresh_visual_state()

var visual_state: CardHubTheme.CardVisualState = CardHubTheme.CardVisualState.NORMAL
## Estilo Truco Gaudério: números 10/11/12; sprites CardHub quando disponíveis.
var gauderio_style: bool = false
## Força estilo procedural na galeria (-1 = config). Só fallback.
var art_style_override: int = -1
## Galeria: forçar crop original CC0 (não adaptado).
var force_original_crop: bool = false
## Galeria: forçar variante de verso ( -1 = config ).
var back_variant_override: int = -1
var _base_y: float = 0.0
var _shake_tween: Tween
var _hovering: bool = false
var _using_face_sprite: bool = false
var _using_back_sprite: bool = false


func _ready() -> void:
	custom_minimum_size = CardHubTheme.CARD_SIZE
	size = CardHubTheme.CARD_SIZE
	mouse_filter = Control.MOUSE_FILTER_STOP
	gui_input.connect(_on_gui_input)
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	_suit_tl.draw.connect(_on_corner_suit_draw.bind(_suit_tl))
	_suit_br.draw.connect(_on_corner_suit_draw.bind(_suit_br))
	_center_art.draw.connect(_on_center_art_draw)
	_back_root.draw.connect(_on_back_draw)
	_apply_face()
	if data != null:
		apply_data(data)
	else:
		_refresh_visual_state()


func resolved_art_style() -> int:
	return GauderioArtConfig.resolve(art_style_override)


func uses_sprite_art() -> bool:
	return gauderio_style and GauderioCardTextures.use_sprites and not force_procedural_fallback()


func force_procedural_fallback() -> bool:
	## art_style_override >= 0 na galeria antiga; agora só se sprites desligados
	return not GauderioCardTextures.use_sprites


func apply_data(card: CardData) -> void:
	data = card
	if not is_node_ready():
		return
	var rank_text: String
	if gauderio_style:
		rank_text = GauderioLabels.face_number(card.rank)
	else:
		rank_text = CardRank.short_label(card.rank)
	_rank_tl.text = rank_text
	_rank_br.text = rank_text
	_apply_face()
	_refresh_visual_state()
	_queue_art_redraw()


func show_back() -> void:
	face_up = false


func show_face() -> void:
	face_up = true


func set_blocked(blocked: bool) -> void:
	if blocked:
		visual_state = CardHubTheme.CardVisualState.BLOCKED
		interactable = false
	_refresh_visual_state()


func play_error_shake() -> void:
	if _shake_tween != null and _shake_tween.is_running():
		_shake_tween.kill()
	var origin: float = position.x
	var prev: CardHubTheme.CardVisualState = visual_state
	visual_state = CardHubTheme.CardVisualState.INVALID
	_refresh_visual_state()
	SettingsFacade.try_vibrate(25)
	var d1: float = float(SettingsFacade.get_tween_duration(0.04))
	var d2: float = float(SettingsFacade.get_tween_duration(0.06))
	var d3: float = float(SettingsFacade.get_tween_duration(0.04))
	if d1 <= 0.0 and d2 <= 0.0:
		visual_state = prev
		_refresh_visual_state()
		return
	_shake_tween = create_tween()
	_shake_tween.tween_property(self, "position:x", origin + 6.0, maxf(d1, 0.01))
	_shake_tween.tween_property(self, "position:x", origin - 6.0, maxf(d2, 0.01))
	_shake_tween.tween_property(self, "position:x", origin, maxf(d3, 0.01))
	_shake_tween.tween_callback(func():
		visual_state = prev
		_refresh_visual_state()
	)


func _on_gui_input(event: InputEvent) -> void:
	if not interactable or not face_up:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		card_pressed.emit(self)
		accept_event()
	elif event is InputEventScreenTouch and event.pressed:
		card_pressed.emit(self)
		accept_event()


func _on_mouse_entered() -> void:
	_hovering = true
	if interactable and face_up:
		_base_y = position.y
		var dur: float = float(SettingsFacade.get_tween_duration(0.08))
		if dur <= 0.0:
			position.y = _base_y - 12.0
		else:
			var tw: Tween = create_tween()
			tw.tween_property(self, "position:y", _base_y - 12.0, dur)
	_refresh_visual_state()


func _on_mouse_exited() -> void:
	_hovering = false
	if face_up:
		var dur: float = float(SettingsFacade.get_tween_duration(0.08))
		if dur <= 0.0:
			position.y = 0.0
		else:
			var tw: Tween = create_tween()
			tw.tween_property(self, "position:y", 0.0, dur)
	_refresh_visual_state()


func _apply_face() -> void:
	if _back_root == null or _face_root == null:
		return
	_back_root.visible = not face_up
	_face_root.visible = face_up
	_sync_sprite_layers()
	if face_up:
		var stylebox: StyleBoxFlat = CardHubTheme.make_card_face_style()
		if gauderio_style and _using_face_sprite:
			## Sprite já traz o papel; painel só para estados (borda)
			stylebox.bg_color = Color(0, 0, 0, 0)
			stylebox.set_border_width_all(0)
		elif gauderio_style and GauderioCardTextures.prefers_neutral_procedural():
			stylebox.bg_color = GauderioNeutralArt.paper()
		elif gauderio_style:
			stylebox.bg_color = GauderioCardArt.face_paper(resolved_art_style())
		_panel.add_theme_stylebox_override("panel", stylebox)
	else:
		_panel.add_theme_stylebox_override("panel", CardHubTheme.make_card_back_style())
	_queue_art_redraw()


func _sync_sprite_layers() -> void:
	_using_face_sprite = false
	_using_back_sprite = false
	if _face_tex == null or _back_tex == null:
		return
	if gauderio_style and GauderioCardTextures.use_sprites and data != null:
		var adapted := not force_original_crop
		var face: Texture2D = GauderioCardTextures.get_face(data.suit, data.rank, adapted)
		if face != null:
			_face_tex.texture = face
			_face_tex.visible = face_up
			_using_face_sprite = true
		else:
			_face_tex.visible = false
			_face_tex.texture = null
	else:
		_face_tex.visible = false
		_face_tex.texture = null

	if gauderio_style and GauderioCardTextures.use_sprites:
		var bv := back_variant_override if back_variant_override >= 0 else -1
		var back: Texture2D = GauderioCardTextures.get_back(bv)
		if back != null:
			_back_tex.texture = back
			_back_tex.visible = not face_up
			_using_back_sprite = true
		else:
			_back_tex.visible = false
			_back_tex.texture = null
	else:
		_back_tex.visible = false
		_back_tex.texture = null

	var show_proc_chrome := face_up and not _using_face_sprite
	_rank_tl.visible = show_proc_chrome
	_rank_br.visible = show_proc_chrome
	_suit_tl.visible = show_proc_chrome
	_suit_br.get_parent().visible = show_proc_chrome
	_center_art.visible = show_proc_chrome


func _resolve_state() -> CardHubTheme.CardVisualState:
	if visual_state == CardHubTheme.CardVisualState.INVALID:
		return CardHubTheme.CardVisualState.INVALID
	if visual_state == CardHubTheme.CardVisualState.BLOCKED:
		return CardHubTheme.CardVisualState.BLOCKED
	if selected:
		return CardHubTheme.CardVisualState.SELECTED
	if _hovering and interactable and face_up:
		return CardHubTheme.CardVisualState.HOVER
	if playable_hint and face_up and interactable:
		return CardHubTheme.CardVisualState.VALID
	if face_up and interactable and not playable_hint:
		return CardHubTheme.CardVisualState.BLOCKED
	return CardHubTheme.CardVisualState.NORMAL


func _refresh_visual_state() -> void:
	if not is_node_ready() or _panel == null:
		return
	_sync_sprite_layers()
	if not face_up:
		if _using_back_sprite:
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color(0, 0, 0, 0)
			sb.set_border_width_all(0)
			_panel.add_theme_stylebox_override("panel", sb)
		else:
			_panel.add_theme_stylebox_override("panel", CardHubTheme.make_card_back_style())
		modulate = Color.WHITE
		return

	var accent := CardHubTheme.AGED_GOLD
	if data != null:
		accent = CardHubTheme.suit_color(data.suit)
		if gauderio_style and not _using_face_sprite:
			if GauderioCardTextures.prefers_neutral_procedural():
				accent = GauderioNeutralArt.ink(data.suit)
			else:
				accent = GauderioCardArt.ink_for(data.suit, resolved_art_style())

	var state := _resolve_state()
	var face_sb := CardHubTheme.make_card_face_style(state, accent)
	if gauderio_style and _using_face_sprite:
		face_sb.bg_color = Color(0, 0, 0, 0)
		## Mantém borda de estado sobre o sprite
		if state == CardHubTheme.CardVisualState.NORMAL:
			face_sb.set_border_width_all(0)
		## Manilha: contorno dourado discreto
		if data != null and GauderioStrength.is_manilha(data):
			face_sb.border_color = CardHubTheme.AGED_GOLD
			face_sb.set_border_width_all(maxi(face_sb.get_border_width(SIDE_LEFT), 2))
	elif gauderio_style and GauderioCardTextures.prefers_neutral_procedural():
		face_sb.bg_color = GauderioNeutralArt.paper()
	elif gauderio_style:
		face_sb.bg_color = GauderioCardArt.face_paper(resolved_art_style())
	_panel.add_theme_stylebox_override("panel", face_sb)

	if state == CardHubTheme.CardVisualState.BLOCKED:
		modulate = Color(0.82, 0.8, 0.76, 1.0)
	elif CardHubTheme.is_high_contrast() and _using_face_sprite:
		modulate = Color(1.08, 1.08, 1.05, 1.0)
	else:
		modulate = Color.WHITE

	if not _using_face_sprite:
		_rank_tl.add_theme_color_override("font_color", accent)
		_rank_br.add_theme_color_override("font_color", accent)
		_rank_tl.add_theme_font_size_override("font_size", CardHubTheme.FONT_CARD_RANK)
		_rank_br.add_theme_font_size_override("font_size", CardHubTheme.FONT_CARD_RANK_SMALL)
	_queue_art_redraw()


func _queue_art_redraw() -> void:
	if _suit_tl:
		_suit_tl.queue_redraw()
	if _suit_br:
		_suit_br.queue_redraw()
	if _center_art:
		_center_art.queue_redraw()
	if _back_root:
		_back_root.queue_redraw()


func _on_corner_suit_draw(node: Control) -> void:
	if data == null or not face_up or _using_face_sprite:
		return
	var color := CardHubTheme.suit_color(data.suit)
	if visual_state == CardHubTheme.CardVisualState.BLOCKED:
		color = CardHubTheme.STATE_BLOCKED
	if gauderio_style and GauderioCardTextures.prefers_neutral_procedural():
		CardArt.draw_suit(
			node,
			data.suit,
			node.size * 0.5,
			minf(node.size.x, node.size.y) * 0.85,
			GauderioNeutralArt.ink(data.suit)
		)
	elif gauderio_style:
		GauderioCardArt.draw_corner_suit(
			node,
			data.suit,
			node.size * 0.5,
			minf(node.size.x, node.size.y) * 0.85,
			resolved_art_style()
		)
	else:
		CardArt.draw_suit(node, data.suit, node.size * 0.5, minf(node.size.x, node.size.y) * 0.85, color)


func _on_center_art_draw() -> void:
	if data == null or not face_up or _center_art == null or _using_face_sprite:
		return
	var color := CardHubTheme.suit_color(data.suit)
	if visual_state == CardHubTheme.CardVisualState.BLOCKED:
		color = CardHubTheme.STATE_BLOCKED
	var s := minf(_center_art.size.x, _center_art.size.y) * 0.9
	var c := _center_art.size * 0.5
	if gauderio_style and GauderioCardTextures.prefers_neutral_procedural():
		GauderioNeutralArt.draw_face(
			_center_art,
			data,
			Rect2(Vector2.ZERO, _center_art.size)
		)
		return
	if gauderio_style:
		GauderioCardArt.draw_face(
			_center_art,
			data,
			Rect2(Vector2.ZERO, _center_art.size),
			resolved_art_style()
		)
		return
	if CardArt.is_face_rank(data.rank):
		CardArt.draw_face_figure(_center_art, data.rank, c, s * 0.85, color)
		CardArt.draw_suit(_center_art, data.suit, c + Vector2(0, s * 0.38), s * 0.28, color)
	else:
		CardArt.draw_suit(_center_art, data.suit, c, s * 0.72, color)


func _on_back_draw() -> void:
	if face_up or _back_root == null or _using_back_sprite:
		return
	if gauderio_style and GauderioCardTextures.prefers_neutral_procedural():
		GauderioNeutralArt.draw_back(_back_root, Rect2(Vector2.ZERO, _back_root.size))
	elif gauderio_style:
		GauderioCardArt.draw_back(_back_root, Rect2(Vector2.ZERO, _back_root.size), resolved_art_style())
	else:
		CardArt.draw_card_back(_back_root, Rect2(Vector2.ZERO, _back_root.size))
