extends Control

## Tela de configurações — salva automaticamente via SettingsFacade.S().

@onready var _scroll: ScrollContainer = $Margin/VBox/Scroll
@onready var _content: VBoxContainer = $Margin/VBox/Scroll/Content
@onready var _title: Label = $Margin/VBox/TitleLabel
@onready var _hint: Label = $Margin/VBox/HintLabel
@onready var _reset_btn: Button = $Margin/VBox/BottomBar/ResetButton
@onready var _back_btn: Button = $Margin/VBox/BottomBar/BackButton
@onready var _background: Control = $Background
@onready var _margin: MarginContainer = $Margin

var _controls: Dictionary = {}
var _updating: bool = false


func _ready() -> void:
	_apply_chrome()
	_build_sections()
	_load_into_controls()
	_reset_btn.pressed.connect(_on_reset)
	_back_btn.pressed.connect(_on_back)
	SettingsFacade.S().settings_reloaded.connect(_load_into_controls)
	SettingsFacade.S().settings_reset.connect(_load_into_controls)
	add_child(preload("res://scripts/ui/rotate_device_overlay.gd").new())
	get_viewport().size_changed.connect(_apply_readable_column)
	_apply_readable_column()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_on_back()
		get_viewport().set_input_as_handled()


func _apply_chrome() -> void:
	if _background is TableFelt:
		(_background as TableFelt).base_color = (
			Color("001A0F") if CardHubTheme.is_high_contrast() else CardHubTheme.TABLE_GREEN_DEEP
		)
		(_background as TableFelt).queue_redraw()
	CardHubTheme.apply_title_label(_title, 36)
	CardHubTheme.apply_body_label(_hint, true)
	CardHubTheme.apply_secondary_button(_reset_btn)
	CardHubTheme.apply_primary_button(_back_btn)
	_reset_btn.custom_minimum_size = Vector2(200, 48)
	_back_btn.custom_minimum_size = Vector2(160, 48)
	_restyle_dynamic_labels()


func _apply_readable_column() -> void:
	## Evita faixa vazia enorme entre rótulos e controles em monitores largos.
	if _margin == null:
		return
	var w: float = get_viewport().get_visible_rect().size.x
	var side: float = maxf(24.0, (w - 720.0) * 0.5)
	_margin.add_theme_constant_override("margin_left", int(side))
	_margin.add_theme_constant_override("margin_right", int(side))


func _restyle_dynamic_labels() -> void:
	if _content == null:
		return
	for node in _content.get_children():
		_restyle_tree(node)


func _restyle_tree(node: Node) -> void:
	if node is Label:
		var lbl := node as Label
		if bool(lbl.get_meta("ch_section", false)):
			_style_section_label(lbl)
		else:
			CardHubTheme.apply_body_label(lbl, false)
	for child in node.get_children():
		_restyle_tree(child)


func _build_sections() -> void:
	_add_section("Áudio")
	_add_slider("master_volume", "Volume geral", 0.0, 1.0, 0.05)
	_add_slider("music_volume", "Música", 0.0, 1.0, 0.05)
	_add_slider("effects_volume", "Efeitos", 0.0, 1.0, 0.05)
	_add_toggle("muted", "Silenciar tudo")

	_add_section("Visual")
	_add_toggle("animations_enabled", "Animações")
	_add_toggle("reduced_motion", "Reduzir movimento")
	_add_toggle("reduced_effects", "Reduzir efeitos")
	_add_toggle("vibration_enabled", "Vibração")
	_add_option("animation_speed", "Velocidade das animações", SettingsFacade.ANIMATION_SPEEDS, {
		"slow": "Lenta", "normal": "Normal", "fast": "Rápida"
	})

	_add_section("Jogabilidade")
	_add_option("bot_difficulty", "Dificuldade do bot", SettingsFacade.BOT_DIFFICULTIES, {
		"easy": "Fácil", "normal": "Normal", "hard": "Difícil"
	})
	_add_option("bot_speed", "Velocidade do bot", SettingsFacade.BOT_SPEEDS, {
		"fast": "Rápida", "normal": "Normal", "slow": "Lenta"
	})
	_add_toggle("show_valid_cards", "Destacar cartas válidas")
	_add_option("hand_sort", "Organização da mão", SettingsFacade.HAND_SORTS, {
		"suit": "Por naipe", "rank": "Por valor", "fixed": "Fixa"
	})

	_add_section("Acessibilidade")
	_add_option("interface_scale", "Tamanho da interface", SettingsFacade.INTERFACE_SCALES, {
		"small": "Pequeno", "normal": "Normal", "large": "Grande"
	})
	_add_toggle("high_contrast", "Alto contraste")
	_add_toggle("show_suit_names", "Mostrar nomes dos naipes")


func _add_section(title: String) -> void:
	var lbl := Label.new()
	lbl.text = title
	lbl.set_meta("ch_section", true)
	_style_section_label(lbl)
	_content.add_child(lbl)
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 4)
	_content.add_child(spacer)


func _style_section_label(lbl: Label) -> void:
	CardHubTheme.apply_title_label(lbl, 22)
	if CardHubTheme.is_high_contrast():
		lbl.add_theme_color_override("font_color", Color("FFE566"))
	else:
		lbl.add_theme_color_override("font_color", CardHubTheme.AGED_GOLD)


func _add_toggle(key: String, label_text: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var lbl := Label.new()
	lbl.text = label_text
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	CardHubTheme.apply_body_label(lbl)
	var btn := CheckButton.new()
	btn.custom_minimum_size = Vector2(64, 44)
	btn.toggled.connect(func(on: bool): _commit(key, on))
	row.add_child(lbl)
	row.add_child(btn)
	_content.add_child(row)
	_controls[key] = btn


func _add_slider(key: String, label_text: String, mn: float, mx: float, step: float) -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	var lbl := Label.new()
	lbl.text = label_text
	CardHubTheme.apply_body_label(lbl)
	var slider := HSlider.new()
	slider.min_value = mn
	slider.max_value = mx
	slider.step = step
	slider.custom_minimum_size = Vector2(0, 36)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.value_changed.connect(func(v: float): _commit(key, v))
	box.add_child(lbl)
	box.add_child(slider)
	_content.add_child(box)
	_controls[key] = slider


func _add_option(key: String, label_text: String, values: Array[String], labels: Dictionary) -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	var lbl := Label.new()
	lbl.text = label_text
	CardHubTheme.apply_body_label(lbl)
	var opt := OptionButton.new()
	opt.custom_minimum_size = Vector2(0, 44)
	for i in values.size():
		var id: String = values[i]
		opt.add_item(str(labels.get(id, id)), i)
		opt.set_item_metadata(i, id)
	opt.item_selected.connect(func(idx: int):
		_commit(key, str(opt.get_item_metadata(idx)))
	)
	box.add_child(lbl)
	box.add_child(opt)
	_content.add_child(box)
	_controls[key] = opt


func _load_into_controls() -> void:
	_updating = true
	var data: Dictionary = SettingsFacade.S().to_dict()
	for key in _controls.keys():
		var ctrl: Control = _controls[key]
		var val: Variant = data[key]
		if ctrl is CheckButton:
			(ctrl as CheckButton).button_pressed = bool(val)
		elif ctrl is HSlider:
			(ctrl as HSlider).value = float(val)
		elif ctrl is OptionButton:
			var opt := ctrl as OptionButton
			for i in opt.item_count:
				if str(opt.get_item_metadata(i)) == str(val):
					opt.select(i)
					break
	_updating = false


func _commit(key: String, value: Variant) -> void:
	if _updating:
		return
	SettingsFacade.S().set_value(key, value)
	if key in ["high_contrast", "interface_scale", "reduced_effects"]:
		_apply_chrome()


func _on_reset() -> void:
	SettingsFacade.S().reset_to_defaults()
	_load_into_controls()
	_apply_chrome()


func _on_back() -> void:
	SceneNav.go_menu(get_tree())
