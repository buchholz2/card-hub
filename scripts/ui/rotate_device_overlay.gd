class_name RotateDeviceOverlay
extends CanvasLayer

## Pedido para girar o aparelho em orientação retrato (jogo é paisagem).

var _root: Control
var _label: Label


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	get_viewport().size_changed.connect(_refresh)
	_refresh()


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)

	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.04, 0.08, 0.06, 0.92)
	_root.add_child(dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(280, 180)
	center.add_child(panel)
	CardHubTheme.apply_panel_container(panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	panel.add_child(v)

	_label = Label.new()
	_label.text = "Gire o aparelho\npara jogar em paisagem"
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CardHubTheme.apply_title_label(_label, 28)
	v.add_child(_label)

	var hint := Label.new()
	hint.text = "CardHub é otimizado para tela horizontal."
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	CardHubTheme.apply_body_label(hint, true)
	v.add_child(hint)


func _refresh() -> void:
	var sz := get_viewport().get_visible_rect().size
	var portrait := sz.y > sz.x
	_root.visible = portrait
	visible = portrait
