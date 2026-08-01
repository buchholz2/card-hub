extends Control

## Menu principal — Truco Gaudério como modo principal; Descarte preservado.

const RotateOverlayScript := preload("res://scripts/ui/rotate_device_overlay.gd")

@onready var _background: Control = $Background
@onready var _vignette: ColorRect = $Vignette
@onready var _panel: PanelContainer = $CenterContainer/MenuPanel
@onready var _title: Label = $CenterContainer/MenuPanel/MenuVBox/TitleLabel
@onready var _subtitle: Label = $CenterContainer/MenuPanel/MenuVBox/SubtitleLabel
@onready var _play: Button = $CenterContainer/MenuPanel/MenuVBox/PlayButton
@onready var _play_hint: Label = $CenterContainer/MenuPanel/MenuVBox/PlayHint
@onready var _future_box: VBoxContainer = $CenterContainer/MenuPanel/MenuVBox/FutureBox
@onready var _how: Button = $CenterContainer/MenuPanel/MenuVBox/HowToPlayButton
@onready var _settings: Button = $CenterContainer/MenuPanel/MenuVBox/SettingsButton
@onready var _credits: Button = $CenterContainer/MenuPanel/MenuVBox/CreditsButton
@onready var _quit: Button = $CenterContainer/MenuPanel/MenuVBox/QuitButton
@onready var _menu_panel: Control = $CenterContainer/MenuPanel

var _version_label: Label
var _mode_label: Label


func _ready() -> void:
	_apply_theme()
	_build_mode_section()
	_ensure_version_label()
	_apply_platform_chrome()
	add_child(RotateOverlayScript.new())
	await get_tree().process_frame
	_play_enter_animation()
	_play.grab_focus()


func _apply_theme() -> void:
	if _background is TableFelt:
		(_background as TableFelt).base_color = (
			Color("001A0F") if CardHubTheme.is_high_contrast() else CardHubTheme.TABLE_GREEN_DEEP
		)
		(_background as TableFelt).queue_redraw()
	_vignette.color = Color(0, 0, 0, 0.28)
	CardHubTheme.apply_panel_container(_panel)
	CardHubTheme.apply_title_label(_title, CardHubTheme.FONT_TITLE)
	_title.text = "CARDHUB"
	_title.add_theme_color_override("font_color", CardHubTheme.AGED_GOLD)
	CardHubTheme.apply_body_label(_subtitle, true)
	_subtitle.text = "Truco Gaudério"
	_subtitle.add_theme_font_size_override("font_size", CardHubTheme.FONT_SUBTITLE)
	CardHubTheme.apply_body_label(_play_hint, true)
	_play_hint.text = "1 contra 1 — Contra o bot"
	_play.text = "Jogar"
	_how.text = "Como jogar"
	_settings.text = "Configurações"
	_credits.text = "Créditos"
	_quit.text = "Sair"
	CardHubTheme.apply_primary_button(_play)
	CardHubTheme.apply_secondary_button(_how)
	CardHubTheme.apply_secondary_button(_settings)
	CardHubTheme.apply_secondary_button(_credits)
	CardHubTheme.apply_ghost_button(_quit)
	for b in [_play, _how, _settings, _credits, _quit]:
		b.custom_minimum_size = Vector2(280, 48)
		CardHubTheme.ensure_touch_min(b)
	_wire_ui_sounds()


func _wire_ui_sounds() -> void:
	for b in [_play, _how, _settings, _credits, _quit]:
		if not b.pressed.is_connected(_on_any_button):
			b.pressed.connect(_on_any_button)


func _on_any_button() -> void:
	var audio := get_tree().root.get_node_or_null("/root/AudioManager")
	if audio != null and audio.has_method("play_button"):
		audio.play_button()


func _build_mode_section() -> void:
	for child in _future_box.get_children():
		child.queue_free()
	if _mode_label == null:
		_mode_label = Label.new()
		_mode_label.text = "Modos"
		CardHubTheme.apply_body_label(_mode_label, true)
		_future_box.get_parent().add_child(_mode_label)
		_future_box.get_parent().move_child(_mode_label, _future_box.get_index())
	_add_available_mode("Truco Gaudério — disponível")
	_add_future("2 contra 2", "Em breve")
	_add_future("Jogar online", "Em breve")
	_add_future("Modo Descarte", "Em breve")


func _add_available_mode(text: String) -> void:
	var lbl := Label.new()
	lbl.text = text
	CardHubTheme.apply_body_label(lbl)
	lbl.add_theme_color_override("font_color", CardHubTheme.AGED_GOLD)
	_future_box.add_child(lbl)


func _add_future(title: String, badge: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var b := Button.new()
	b.text = title
	b.disabled = true
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.custom_minimum_size = Vector2(200, 44)
	CardHubTheme.apply_secondary_button(b)
	b.modulate = Color(1, 1, 1, 0.45)
	row.add_child(b)
	var badge_lbl := Label.new()
	badge_lbl.text = badge
	CardHubTheme.apply_body_label(badge_lbl, true)
	badge_lbl.add_theme_font_size_override("font_size", 12)
	row.add_child(badge_lbl)
	_future_box.add_child(row)


func _ensure_version_label() -> void:
	if _version_label != null:
		return
	_version_label = Label.new()
	_version_label.text = "Alpha"
	_version_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CardHubTheme.apply_body_label(_version_label, true)
	_version_label.add_theme_font_size_override("font_size", 12)
	_panel.get_node("MenuVBox").add_child(_version_label)


func _apply_platform_chrome() -> void:
	## Sair oculto em mobile / touch principal.
	var mobile := OS.has_feature("mobile") or OS.has_feature("android") or OS.has_feature("ios")
	_quit.visible = not mobile


func _play_enter_animation() -> void:
	var dur: float = float(SettingsFacade.get_tween_duration(float(CardHubTheme.ANIM_UI_ENTER)))
	if dur <= 0.0:
		_menu_panel.modulate.a = 1.0
		_menu_panel.scale = Vector2.ONE
		return
	_menu_panel.modulate.a = 0.0
	_menu_panel.pivot_offset = _menu_panel.size * 0.5
	_menu_panel.scale = Vector2(0.96, 0.96)
	var tw := create_tween()
	tw.set_ease(Tween.EASE_OUT)
	tw.set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(_menu_panel, "modulate:a", 1.0, dur)
	tw.parallel().tween_property(_menu_panel, "scale", Vector2.ONE, dur)


func _on_play_pressed() -> void:
	SceneNav.go_gauderio(get_tree())


func _on_how_pressed() -> void:
	SceneNav.go_how_to_play(get_tree())


func _on_settings_pressed() -> void:
	SceneNav.go_settings(get_tree())


func _on_credits_pressed() -> void:
	SceneNav.go_credits(get_tree())


func _on_quit_pressed() -> void:
	get_tree().quit()
