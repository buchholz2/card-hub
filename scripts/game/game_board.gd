extends Control

## Mesa do Modo Clássico — UI + orquestração async do bot.

const CARD_SCENE: PackedScene = preload("res://scenes/Card.tscn")

@onready var _background: Control = $Overlay/Background
@onready var _margin: MarginContainer = $Overlay/Margin
@onready var _status_label: Label = $Overlay/Margin/VBox/StatusLabel
@onready var _title_label: Label = $Overlay/Margin/VBox/TopBar/TitleLabel
@onready var _turn_badge: Label = $Overlay/Margin/VBox/TopBar/TurnBadge
@onready var _bot_hand: HBoxContainer = $Overlay/Margin/VBox/BotSection/BotHandScroll/BotHand
@onready var _bot_label: Label = $Overlay/Margin/VBox/BotSection/BotLabel
@onready var _player_hand: HBoxContainer = $Overlay/Margin/VBox/PlayerSection/PlayerHandScroll/PlayerHand
@onready var _player_label: Label = $Overlay/Margin/VBox/PlayerSection/PlayerLabel
@onready var _table_center: PanelContainer = $Overlay/Margin/VBox/TableCenter
@onready var _draw_slot: Panel = $Overlay/Margin/VBox/TableCenter/TableInner/TableRow/DrawPileSlot
@onready var _discard_slot: Panel = $Overlay/Margin/VBox/TableCenter/TableInner/TableRow/DiscardPileSlot
@onready var _draw_count: Label = $Overlay/Margin/VBox/TableCenter/TableInner/TableRow/DrawPileSlot/DrawCount
@onready var _discard_hint: Label = $Overlay/Margin/VBox/TableCenter/TableInner/TableRow/DiscardPileSlot/DiscardHint
@onready var _active_suit_label: Label = $Overlay/Margin/VBox/TableCenter/TableInner/ActiveSuitLabel
@onready var _back_button: Button = $Overlay/Margin/VBox/TopBar/BackButton
@onready var _vbox: VBoxContainer = $Overlay/Margin/VBox

var _manager: GameManager = GameManager.new()
var _audio: Node
var _feedback_label: Label
var _pass_button: Button
var _suit_dimmer: ColorRect
var _suit_panel: PanelContainer
var _end_dimmer: ColorRect
var _end_panel: PanelContainer
var _end_title: Label
var _end_turns: Label
var _bot_busy: bool = false
var _seed_override: int = -1


func _ready() -> void:
	_audio = get_tree().root.get_node_or_null("/root/AudioManager")
	if _audio == null:
		_audio = load("res://scripts/audio/audio_manager.gd").new()
		add_child(_audio)
	_apply_board_theme()
	_build_extra_ui()
	_connect_manager()
	_back_button.pressed.connect(_on_back_pressed)
	_draw_slot.gui_input.connect(_on_draw_slot_gui_input)
	_draw_slot.mouse_filter = Control.MOUSE_FILTER_STOP
	resized.connect(_on_resized)
	SettingsFacade.S().setting_changed.connect(_on_setting_changed)
	SettingsFacade.S().settings_reloaded.connect(_on_settings_reloaded)
	_on_resized()
	_apply_interface_scale()
	if _seed_override >= 0:
		_manager.start_new_match(_seed_override)
	else:
		_manager.start_new_match()


func start_with_seed(match_seed: int) -> void:
	_seed_override = match_seed
	if is_node_ready():
		_manager.start_new_match(match_seed)


func get_manager() -> GameManager:
	return _manager


func _apply_board_theme() -> void:
	if _background is TableFelt:
		(_background as TableFelt).base_color = CardHubTheme.TABLE_GREEN
		(_background as TableFelt).queue_redraw()
	CardHubTheme.apply_secondary_button(_back_button)
	CardHubTheme.apply_body_label(_title_label)
	_title_label.add_theme_font_size_override("font_size", 22)
	CardHubTheme.apply_body_label(_status_label)
	CardHubTheme.apply_body_label(_bot_label, true)
	CardHubTheme.apply_body_label(_player_label, true)
	CardHubTheme.apply_body_label(_draw_count)
	CardHubTheme.apply_body_label(_discard_hint, true)
	CardHubTheme.apply_body_label(_active_suit_label)
	CardHubTheme.apply_body_label(_turn_badge)
	_turn_badge.add_theme_color_override("font_color", CardHubTheme.AGED_GOLD)

	var table_style := CardHubTheme.make_panel_style(
		Color(CardHubTheme.TABLE_GREEN_DEEP.r, CardHubTheme.TABLE_GREEN_DEEP.g, CardHubTheme.TABLE_GREEN_DEEP.b, 0.55),
		Color(CardHubTheme.AGED_GOLD.r, CardHubTheme.AGED_GOLD.g, CardHubTheme.AGED_GOLD.b, 0.4),
		CardHubTheme.RADIUS_PANEL,
		CardHubTheme.BORDER_MD,
		CardHubTheme.SPACE_MD,
		true
	)
	_table_center.add_theme_stylebox_override("panel", table_style)
	_draw_slot.add_theme_stylebox_override("panel", CardHubTheme.make_table_slot_style())
	_discard_slot.add_theme_stylebox_override("panel", CardHubTheme.make_table_slot_style())


func _on_resized() -> void:
	var w := size.x
	var h := size.y
	var m := CardHubTheme.SPACE_LG
	if w < 1400 or h < 800:
		m = CardHubTheme.SPACE_MD
	if w < 1100 or h < 700:
		m = CardHubTheme.SPACE_SM
	_margin.add_theme_constant_override("margin_left", m)
	_margin.add_theme_constant_override("margin_right", m)
	_margin.add_theme_constant_override("margin_top", maxi(8, m - 4))
	_margin.add_theme_constant_override("margin_bottom", maxi(8, m - 4))

	var slot_w := 96
	var slot_h := 128
	if w < 1280 or h < 720:
		slot_w = 88
		slot_h = 118
	if w < 1100:
		slot_w = 80
		slot_h = 110
	_draw_slot.custom_minimum_size = Vector2(slot_w, slot_h)
	_discard_slot.custom_minimum_size = Vector2(slot_w, slot_h)


func _connect_manager() -> void:
	_manager.status_message.connect(_on_status)
	_manager.ui_refresh_needed.connect(_refresh_ui)
	_manager.suit_choice_required.connect(_on_suit_choice_required)
	_manager.match_ended.connect(_on_match_ended)
	_manager.invalid_play_feedback.connect(_on_invalid)
	_manager.card_played.connect(func(_c, _h): _audio.play_card())
	_manager.card_drawn.connect(func(_c, _h): _audio.play_draw())
	_manager.effect_applied.connect(func(_m): _audio.play_special())
	_manager.state_changed.connect(_on_state_changed)


func _build_extra_ui() -> void:
	_feedback_label = Label.new()
	_feedback_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CardHubTheme.apply_body_label(_feedback_label)
	_feedback_label.add_theme_color_override("font_color", CardHubTheme.AGED_GOLD)
	_vbox.add_child(_feedback_label)

	_pass_button = Button.new()
	_pass_button.text = "Passar turno"
	_pass_button.visible = false
	CardHubTheme.apply_primary_button(_pass_button)
	_pass_button.pressed.connect(_on_pass_pressed)
	_vbox.add_child(_pass_button)

	_suit_dimmer = ColorRect.new()
	_suit_dimmer.color = CardHubTheme.OVERLAY_DIM
	_suit_dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_suit_dimmer.visible = false
	_suit_dimmer.mouse_filter = Control.MOUSE_FILTER_STOP
	$Overlay.add_child(_suit_dimmer)

	var suit_center := CenterContainer.new()
	suit_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	suit_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$Overlay.add_child(suit_center)

	_suit_panel = PanelContainer.new()
	_suit_panel.visible = false
	_suit_panel.custom_minimum_size = Vector2(360, 260)
	CardHubTheme.apply_panel_container(_suit_panel)
	var suit_v := VBoxContainer.new()
	suit_v.add_theme_constant_override("separation", CardHubTheme.SPACE_MD)
	_suit_panel.add_child(suit_v)
	var suit_title := Label.new()
	suit_title.text = "Escolha o naipe"
	suit_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CardHubTheme.apply_title_label(suit_title, 24)
	suit_v.add_child(suit_title)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", CardHubTheme.SPACE_MD)
	grid.add_theme_constant_override("v_separation", CardHubTheme.SPACE_MD)
	suit_v.add_child(grid)
	for suit in CardSuit.ALL:
		var b := Button.new()
		b.text = CardSuit.display_name(suit)
		b.custom_minimum_size = Vector2(150, 52)
		CardHubTheme.apply_secondary_button(b)
		b.add_theme_color_override("font_color", CardHubTheme.suit_color(suit))
		b.add_theme_color_override("font_hover_color", CardHubTheme.suit_color(suit).lightened(0.15))
		var captured := suit
		b.pressed.connect(func(): _on_suit_picked(captured))
		grid.add_child(b)
	suit_center.add_child(_suit_panel)

	_end_dimmer = ColorRect.new()
	_end_dimmer.color = CardHubTheme.OVERLAY_DIM
	_end_dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_end_dimmer.visible = false
	_end_dimmer.mouse_filter = Control.MOUSE_FILTER_STOP
	$Overlay.add_child(_end_dimmer)

	var end_center := CenterContainer.new()
	end_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	end_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$Overlay.add_child(end_center)

	_end_panel = PanelContainer.new()
	_end_panel.visible = false
	_end_panel.custom_minimum_size = Vector2(380, 240)
	CardHubTheme.apply_panel_container(_end_panel)
	var end_v := VBoxContainer.new()
	end_v.add_theme_constant_override("separation", CardHubTheme.SPACE_MD)
	_end_panel.add_child(end_v)
	_end_title = Label.new()
	_end_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CardHubTheme.apply_title_label(_end_title, 28)
	end_v.add_child(_end_title)
	_end_turns = Label.new()
	_end_turns.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CardHubTheme.apply_body_label(_end_turns, true)
	end_v.add_child(_end_turns)
	var again := Button.new()
	again.text = "Jogar novamente"
	CardHubTheme.apply_primary_button(again)
	again.pressed.connect(_on_restart_pressed)
	end_v.add_child(again)
	var menu_btn := Button.new()
	menu_btn.text = "Voltar ao menu"
	CardHubTheme.apply_secondary_button(menu_btn)
	menu_btn.pressed.connect(_on_back_pressed)
	end_v.add_child(menu_btn)
	end_center.add_child(_end_panel)


func _on_status(text: String) -> void:
	_status_label.text = text


func _on_invalid(message: String) -> void:
	_audio.play_invalid()
	_feedback_label.text = message
	var tw := create_tween()
	tw.tween_interval(1.2)
	tw.tween_callback(func(): _feedback_label.text = "")


func _on_state_changed(state: MatchState.Value) -> void:
	_pass_button.visible = state == MatchState.Value.HUMAN_DRAW_RESULT
	_update_turn_badge(state)
	if state == MatchState.Value.BOT_TURN and not _bot_busy:
		_run_bot_turn()


func _update_turn_badge(state: MatchState.Value) -> void:
	match state:
		MatchState.Value.HUMAN_TURN, MatchState.Value.HUMAN_DRAW_RESULT, MatchState.Value.HUMAN_CHOOSING_SUIT:
			_turn_badge.text = "Seu turno"
			_turn_badge.add_theme_color_override("font_color", CardHubTheme.AGED_GOLD)
		MatchState.Value.BOT_TURN, MatchState.Value.BOT_CHOOSING_SUIT:
			_turn_badge.text = "Turno do bot"
			_turn_badge.add_theme_color_override("font_color", CardHubTheme.TEXT_MUTED)
		MatchState.Value.GAME_OVER:
			_turn_badge.text = "Fim"
			_turn_badge.add_theme_color_override("font_color", CardHubTheme.BORDO_LIGHT)
		_:
			_turn_badge.text = "…"


func _run_bot_turn() -> void:
	_bot_busy = true
	while is_instance_valid(self):
		if _manager.state == MatchState.Value.BOT_CHOOSING_SUIT:
			var suit_delay: float = SettingsFacade.get_tween_duration(0.45)
			if suit_delay <= 0.0:
				suit_delay = 0.05
			await get_tree().create_timer(suit_delay).timeout
			if _manager.state == MatchState.Value.BOT_CHOOSING_SUIT:
				_manager.bot_auto_choose_suit()
			continue
		if _manager.state != MatchState.Value.BOT_TURN:
			break
		var think: Vector2 = SettingsFacade.get_bot_think_range()
		var delay := randf_range(think.x, think.y)
		await get_tree().create_timer(delay).timeout
		if not is_instance_valid(self):
			return
		if _manager.state == MatchState.Value.BOT_CHOOSING_SUIT:
			continue
		if _manager.state != MatchState.Value.BOT_TURN:
			break
		_manager.execute_bot_turn()
	_bot_busy = false


func _on_suit_choice_required(is_human: bool) -> void:
	if is_human:
		_suit_dimmer.visible = true
		_suit_panel.visible = true


func _on_suit_picked(suit: String) -> void:
	_audio.play_button()
	_suit_dimmer.visible = false
	_suit_panel.visible = false
	_manager.choose_suit(suit)


func _on_pass_pressed() -> void:
	_audio.play_button()
	_manager.try_human_pass_after_draw()


func _on_match_ended(human_won: bool, turns: int) -> void:
	if human_won:
		_audio.play_win()
		_end_title.text = "Você venceu!"
	else:
		_audio.play_lose()
		_end_title.text = "Oponente venceu"
	_end_turns.text = "Turnos: %d" % turns
	_end_dimmer.visible = true
	_end_panel.visible = true
	_suit_dimmer.visible = false
	_suit_panel.visible = false


func _on_restart_pressed() -> void:
	_audio.play_button()
	_end_dimmer.visible = false
	_end_panel.visible = false
	_suit_dimmer.visible = false
	_suit_panel.visible = false
	_feedback_label.text = ""
	_bot_busy = false
	_manager.start_new_match()


func _on_back_pressed() -> void:
	_audio.play_button()
	SceneNav.go_menu(get_tree())


func _unhandled_input(event: InputEvent) -> void:
	## Escape na partida não fecha o jogo — só volta ao menu se o usuário confirmar via botão.
	if event.is_action_pressed("ui_cancel"):
		accept_event()


func _on_draw_slot_gui_input(event: InputEvent) -> void:
	var pressed := false
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		pressed = true
	elif event is InputEventScreenTouch and event.pressed:
		pressed = true
	if not pressed:
		return
	if _manager.state == MatchState.Value.GAME_OVER:
		return
	if not _manager.can_human_draw():
		if _manager.state == MatchState.Value.HUMAN_TURN:
			_on_invalid("Você ainda tem jogadas válidas.")
		return
	_manager.try_human_draw()


func _on_card_pressed(view: CardView) -> void:
	if _manager.state == MatchState.Value.GAME_OVER:
		return
	if not _manager.can_human_click_cards():
		return
	var card: CardData = view.data
	if not _manager.is_card_playable_now(card):
		view.play_error_shake()
		_manager.try_human_play(card)
		return
	_manager.try_human_play(card)


func _refresh_ui() -> void:
	_clear_container(_player_hand)
	_clear_container(_bot_hand)
	_clear_slot_cards(_draw_slot)
	_clear_slot_cards(_discard_slot)

	var sep := _hand_separation(_manager.player_hand.size())
	_player_hand.add_theme_constant_override("separation", sep)
	_bot_hand.add_theme_constant_override("separation", sep)

	_bot_label.text = "Bot · %d carta(s)" % _manager.bot_hand.size()
	if SettingsFacade.S().show_suit_names:
		_active_suit_label.text = "Naipe ativo: %s" % CardSuit.display_name(_manager.active_suit)
	else:
		_active_suit_label.text = "Naipe ativo"
	_active_suit_label.add_theme_color_override(
		"font_color",
		CardHubTheme.suit_color_on_dark(_manager.active_suit)
	)
	_update_turn_badge(_manager.state)

	var human_can := _manager.can_human_click_cards()
	var sorted_hand: Array[CardData] = HandSorter.sort_hand(
		_manager.player_hand,
		SettingsFacade.S().hand_sort
	)
	## Em modo fixed, HandSorter devolve cópia na ordem atual; sincroniza só a ordem visual.
	if SettingsFacade.S().hand_sort != "fixed":
		_manager.player_hand = sorted_hand

	for card in _manager.player_hand:
		var view: CardView = CARD_SCENE.instantiate()
		_player_hand.add_child(view)
		view.apply_data(card)
		view.show_face()
		view.interactable = human_can
		var playable := _manager.is_card_playable_now(card)
		view.playable_hint = playable and SettingsFacade.S().show_valid_cards
		view.card_pressed.connect(_on_card_pressed)

	for card in _manager.bot_hand:
		var view: CardView = CARD_SCENE.instantiate()
		_bot_hand.add_child(view)
		view.apply_data(card)
		view.show_back()
		view.interactable = false

	if not _manager.draw_pile.is_empty():
		var draw_view: CardView = CARD_SCENE.instantiate()
		_draw_slot.add_child(draw_view)
		_draw_slot.move_child(draw_view, 0)
		draw_view.apply_data(_manager.draw_pile.back())
		draw_view.show_back()
		draw_view.position = Vector2(10, 6)
		draw_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_draw_count.text = "Compra  ·  %d" % _manager.draw_pile.size()
	_draw_count.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_discard_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var top: CardData = _manager.get_top()
	if top != null:
		var discard_view: CardView = CARD_SCENE.instantiate()
		_discard_slot.add_child(discard_view)
		discard_view.apply_data(top)
		discard_view.show_face()
		discard_view.position = Vector2(10, 6)
		discard_view.scale = Vector2(1.05, 1.05)
		discard_view.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _on_setting_changed(key: String, _value: Variant) -> void:
	if key in ["show_valid_cards", "hand_sort", "high_contrast", "show_suit_names", "interface_scale", "reduced_effects"]:
		_apply_board_theme()
		_apply_interface_scale()
		_refresh_ui()


func _on_settings_reloaded() -> void:
	_apply_board_theme()
	_apply_interface_scale()
	_refresh_ui()


func _apply_interface_scale() -> void:
	var factor: float = SettingsFacade.get_interface_scale_factor()
	scale = Vector2.ONE
	## Escala tipográfica via tema; margem levemente ajustada
	if factor > 1.0:
		_margin.add_theme_constant_override("margin_left", maxi(8, int(12.0 * factor)))
		_margin.add_theme_constant_override("margin_right", maxi(8, int(12.0 * factor)))


func _hand_separation(count: int) -> int:
	var w := size.x if size.x > 0.0 else 1280.0
	if w < 1280.0:
		if count <= 7:
			return -16
		if count <= 10:
			return -26
		return -34
	if count <= 7:
		return -12
	if count <= 10:
		return -22
	return -30


func _clear_container(container: Node) -> void:
	if container == null:
		return
	for child in container.get_children():
		child.queue_free()


func _clear_slot_cards(slot: Node) -> void:
	if slot == null:
		return
	for child in slot.get_children():
		if child is CardView:
			child.queue_free()
