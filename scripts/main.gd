extends Control

## Menu principal — Truco Gaudério como modo principal; Descarte preservado.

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


func _ready() -> void:
	_apply_theme()
	_build_future_buttons()
	await get_tree().process_frame
	_play_enter_animation()


func _apply_theme() -> void:
	if _background is TableFelt:
		(_background as TableFelt).base_color = CardHubTheme.TABLE_GREEN_DEEP
		(_background as TableFelt).queue_redraw()
	_vignette.color = Color(0, 0, 0, 0.22)
	CardHubTheme.apply_panel_container(_panel)
	CardHubTheme.apply_title_label(_title, CardHubTheme.FONT_TITLE)
	_title.add_theme_color_override("font_color", CardHubTheme.AGED_GOLD)
	CardHubTheme.apply_body_label(_subtitle, true)
	_subtitle.text = "Truco Gaudério"
	_subtitle.add_theme_font_size_override("font_size", CardHubTheme.FONT_SUBTITLE)
	CardHubTheme.apply_body_label(_play_hint, true)
	_play_hint.text = "1 contra 1 — Contra o bot"
	_play.text = "Jogar"
	CardHubTheme.apply_primary_button(_play)
	CardHubTheme.apply_secondary_button(_how)
	CardHubTheme.apply_secondary_button(_settings)
	CardHubTheme.apply_secondary_button(_credits)
	CardHubTheme.apply_secondary_button(_quit)
	for b in [_play, _how, _settings, _credits, _quit]:
		b.custom_minimum_size = Vector2(280, 48)


func _build_future_buttons() -> void:
	for child in _future_box.get_children():
		child.queue_free()
	_add_future("2 contra 2 — em breve")
	_add_future("Jogar online — em breve")
	_add_future("Modo Descarte — em breve")


func _add_future(text: String) -> void:
	var b := Button.new()
	b.text = text
	b.disabled = true
	b.custom_minimum_size = Vector2(280, 40)
	CardHubTheme.apply_secondary_button(b)
	b.modulate = Color(1, 1, 1, 0.55)
	_future_box.add_child(b)


func _play_enter_animation() -> void:
	var dur: float = SettingsFacade.get_tween_duration(0.45)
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
