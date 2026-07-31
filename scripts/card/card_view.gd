class_name CardView
extends Control

## View reutilizável de carta (frente/verso) com input e feedback.

signal card_pressed(card_view: CardView)

const FACE_SIZE := Vector2(72, 104)

@onready var _panel: Panel = $Panel
@onready var _rank_label: Label = $Panel/RankLabel
@onready var _suit_label: Label = $Panel/SuitLabel
@onready var _name_label: Label = $Panel/NameLabel
@onready var _back_overlay: ColorRect = $Panel/BackOverlay

var data: CardData
var face_up: bool = true:
	set(value):
		face_up = value
		_apply_face()

var interactable: bool = false
var playable_hint: bool = false:
	set(value):
		playable_hint = value
		_update_hint()
var _base_y: float = 0.0
var _shake_tween: Tween


func _ready() -> void:
	custom_minimum_size = FACE_SIZE
	size = FACE_SIZE
	mouse_filter = Control.MOUSE_FILTER_STOP
	gui_input.connect(_on_gui_input)
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	_apply_face()
	if data != null:
		apply_data(data)


func apply_data(card: CardData) -> void:
	data = card
	if not is_node_ready():
		return
	_rank_label.text = CardRank.short_label(card.rank)
	_suit_label.text = CardSuit.display_name(card.suit).substr(0, 1)
	_name_label.text = CardRank.display_name(card.rank)
	_apply_style(CardSuit.color(card.suit))
	_apply_face()
	_update_hint()


func show_back() -> void:
	face_up = false


func show_face() -> void:
	face_up = true


func play_error_shake() -> void:
	if _shake_tween != null and _shake_tween.is_running():
		_shake_tween.kill()
	var origin := position.x
	_shake_tween = create_tween()
	_shake_tween.tween_property(self, "position:x", origin + 6.0, 0.04)
	_shake_tween.tween_property(self, "position:x", origin - 6.0, 0.06)
	_shake_tween.tween_property(self, "position:x", origin, 0.04)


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
	if interactable and face_up:
		_base_y = position.y
		var tw := create_tween()
		tw.tween_property(self, "position:y", _base_y - 10.0, 0.08)


func _on_mouse_exited() -> void:
	if face_up:
		var tw := create_tween()
		tw.tween_property(self, "position:y", 0.0, 0.08)


func _apply_face() -> void:
	if _back_overlay == null:
		return
	_back_overlay.visible = not face_up
	_rank_label.visible = face_up
	_suit_label.visible = face_up
	_name_label.visible = face_up


func _update_hint() -> void:
	if data == null or not is_node_ready():
		return
	var accent := CardSuit.color(data.suit)
	if playable_hint and face_up:
		modulate = Color(1.08, 1.08, 1.0, 1.0)
		_apply_style(accent.lightened(0.15))
	else:
		modulate = Color.WHITE
		_apply_style(accent)


func _apply_style(accent: Color) -> void:
	if _panel == null:
		return
	var style := StyleBoxFlat.new()
	style.bg_color = Color("f7f4ef")
	style.border_color = accent
	style.set_border_width_all(3)
	style.set_corner_radius_all(8)
	style.content_margin_left = 6
	style.content_margin_right = 6
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	_panel.add_theme_stylebox_override("panel", style)
	_rank_label.add_theme_color_override("font_color", accent)
	_suit_label.add_theme_color_override("font_color", accent)
	_name_label.add_theme_color_override("font_color", accent.darkened(0.15))
