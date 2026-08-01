class_name PauseOverlay
extends CanvasLayer

## Menu de pausa + confirmações — não altera regras da partida.

signal continued
signal restart_requested
signal quit_to_menu_requested
signal open_settings_requested

var _dim: ColorRect
var _panel: PanelContainer
var _title: Label
var _continue_btn: Button
var _settings_btn: Button
var _restart_btn: Button
var _menu_btn: Button
var _confirm_panel: PanelContainer
var _confirm_label: Label
var _confirm_yes: Button
var _confirm_no: Button
var _confirm_kind: String = ""
var _blocked: bool = false
var _active_tweens: Array = []


func _ready() -> void:
	layer = 40
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	visible = false


func is_open() -> bool:
	return visible


func blocks_input() -> bool:
	return visible


func open_pause() -> void:
	if visible:
		return
	visible = true
	_confirm_panel.visible = false
	_panel.visible = true
	_apply_theme()
	_animate_in(_panel)
	_continue_btn.grab_focus()
	get_tree().paused = true


func resume_ui() -> void:
	visible = true
	_confirm_panel.visible = false
	_panel.visible = true
	_apply_theme()
	_continue_btn.grab_focus()
	get_tree().paused = true


func close_pause() -> void:
	if not visible:
		return
	_kill_tweens()
	get_tree().paused = false
	visible = false
	continued.emit()


func toggle_pause() -> void:
	if visible:
		if _confirm_panel.visible:
			_on_confirm_no()
			return
		close_pause()
	else:
		open_pause()


func _build() -> void:
	_dim = ColorRect.new()
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_dim.color = CardHubTheme.OVERLAY_DIM
	_dim.gui_input.connect(_on_dim_input)
	add_child(_dim)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(340, 320)
	center.add_child(_panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	_panel.add_child(v)

	_title = Label.new()
	_title.text = "Pausa"
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(_title)

	_continue_btn = Button.new()
	_continue_btn.text = "Continuar"
	_settings_btn = Button.new()
	_settings_btn.text = "Configurações"
	_restart_btn = Button.new()
	_restart_btn.text = "Reiniciar partida"
	_menu_btn = Button.new()
	_menu_btn.text = "Voltar ao menu"
	for b in [_continue_btn, _settings_btn, _restart_btn, _menu_btn]:
		b.custom_minimum_size = Vector2(280, 48)
		v.add_child(b)

	_continue_btn.pressed.connect(func(): _ui_click(); close_pause())
	_settings_btn.pressed.connect(func(): _ui_click(); open_settings_requested.emit())
	_restart_btn.pressed.connect(func(): _ui_click(); _ask_confirm("restart"))
	_menu_btn.pressed.connect(func(): _ui_click(); _ask_confirm("menu"))

	_confirm_panel = PanelContainer.new()
	_confirm_panel.visible = false
	_confirm_panel.custom_minimum_size = Vector2(360, 220)
	center.add_child(_confirm_panel)
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 12)
	_confirm_panel.add_child(cv)
	_confirm_label = Label.new()
	_confirm_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_confirm_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cv.add_child(_confirm_label)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	cv.add_child(row)
	_confirm_no = Button.new()
	_confirm_no.text = "Cancelar"
	_confirm_no.custom_minimum_size = Vector2(140, 48)
	_confirm_yes = Button.new()
	_confirm_yes.text = "Confirmar"
	_confirm_yes.custom_minimum_size = Vector2(140, 48)
	row.add_child(_confirm_no)
	row.add_child(_confirm_yes)
	_confirm_no.pressed.connect(_on_confirm_no)
	_confirm_yes.pressed.connect(_on_confirm_yes)


func _apply_theme() -> void:
	CardHubTheme.apply_panel_container(_panel)
	CardHubTheme.apply_panel_container(_confirm_panel)
	CardHubTheme.apply_title_label(_title, 32)
	CardHubTheme.apply_body_label(_confirm_label)
	CardHubTheme.apply_primary_button(_continue_btn)
	CardHubTheme.apply_secondary_button(_settings_btn)
	CardHubTheme.apply_secondary_button(_restart_btn)
	CardHubTheme.apply_danger_button(_menu_btn)
	CardHubTheme.apply_secondary_button(_confirm_no)
	CardHubTheme.apply_danger_button(_confirm_yes)


func _ask_confirm(kind: String) -> void:
	_confirm_kind = kind
	_panel.visible = false
	_confirm_panel.visible = true
	if kind == "restart":
		_confirm_label.text = "Reiniciar a partida atual?\nO progresso desta partida será perdido."
	else:
		_confirm_label.text = "Voltar ao menu?\nA partida atual será abandonada."
	_animate_in(_confirm_panel)
	_confirm_no.grab_focus()


func _on_confirm_no() -> void:
	_ui_click()
	_confirm_panel.visible = false
	_panel.visible = true
	_continue_btn.grab_focus()


func _on_confirm_yes() -> void:
	_ui_click()
	var kind := _confirm_kind
	_confirm_panel.visible = false
	get_tree().paused = false
	visible = false
	if kind == "restart":
		restart_requested.emit()
	else:
		quit_to_menu_requested.emit()


func _on_dim_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if _confirm_panel.visible:
			_on_confirm_no()
		else:
			close_pause()


func _animate_in(node: Control) -> void:
	var dur: float = float(SettingsFacade.get_tween_duration(float(CardHubTheme.ANIM_MODAL_IN)))
	if dur <= 0.0:
		node.modulate.a = 1.0
		node.scale = Vector2.ONE
		return
	node.modulate.a = 0.0
	node.pivot_offset = node.size * 0.5
	node.scale = Vector2(0.96, 0.96)
	var tw := create_tween()
	_active_tweens.append(tw)
	tw.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(node, "modulate:a", 1.0, dur)
	tw.parallel().tween_property(node, "scale", Vector2.ONE, dur)


func _kill_tweens() -> void:
	for tw in _active_tweens:
		if tw != null and tw.is_valid():
			tw.kill()
	_active_tweens.clear()


func _ui_click() -> void:
	var audio := get_tree().root.get_node_or_null("/root/AudioManager")
	if audio != null and audio.has_method("play_button"):
		audio.play_button()


func _exit_tree() -> void:
	_kill_tweens()
	if get_tree() != null:
		get_tree().paused = false
