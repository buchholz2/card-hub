extends Control

## Mesa do Modo Clássico — UI + orquestração async do bot.

const CARD_SCENE: PackedScene = preload("res://scenes/Card.tscn")
const BOT_THINK_MIN := 0.6
const BOT_THINK_MAX := 1.2

@onready var _status_label: Label = $Overlay/Margin/VBox/StatusLabel
@onready var _bot_hand: HBoxContainer = $Overlay/Margin/VBox/BotSection/BotHand
@onready var _bot_label: Label = $Overlay/Margin/VBox/BotSection/BotLabel
@onready var _player_hand: HBoxContainer = $Overlay/Margin/VBox/PlayerSection/PlayerHand
@onready var _draw_slot: Control = $Overlay/Margin/VBox/TableRow/DrawPileSlot
@onready var _discard_slot: Control = $Overlay/Margin/VBox/TableRow/DiscardPileSlot
@onready var _draw_count: Label = $Overlay/Margin/VBox/TableRow/DrawPileSlot/DrawCount
@onready var _back_button: Button = $Overlay/Margin/VBox/TopBar/BackButton
@onready var _vbox: VBoxContainer = $Overlay/Margin/VBox

var _manager: GameManager = GameManager.new()
var _audio: AudioManager = AudioManager.new()
var _active_suit_label: Label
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
	add_child(_audio)
	_build_extra_ui()
	_connect_manager()
	_back_button.pressed.connect(_on_back_pressed)
	_draw_slot.gui_input.connect(_on_draw_slot_gui_input)
	_draw_slot.mouse_filter = Control.MOUSE_FILTER_STOP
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
	_active_suit_label = Label.new()
	_active_suit_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_active_suit_label.add_theme_font_size_override("font_size", 16)
	_active_suit_label.add_theme_color_override("font_color", Color("e8f6ef"))
	_vbox.add_child(_active_suit_label)
	_vbox.move_child(_active_suit_label, 2)

	_feedback_label = Label.new()
	_feedback_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_feedback_label.add_theme_color_override("font_color", Color("f5b041"))
	_vbox.add_child(_feedback_label)

	_pass_button = Button.new()
	_pass_button.text = "Passar turno"
	_pass_button.visible = false
	_pass_button.pressed.connect(_on_pass_pressed)
	_vbox.add_child(_pass_button)

	_suit_dimmer = ColorRect.new()
	_suit_dimmer.color = Color(0, 0, 0, 0.55)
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
	_suit_panel.custom_minimum_size = Vector2(340, 240)
	var suit_v := VBoxContainer.new()
	suit_v.add_theme_constant_override("separation", 12)
	_suit_panel.add_child(suit_v)
	var suit_title := Label.new()
	suit_title.text = "Escolha o naipe"
	suit_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	suit_title.add_theme_font_size_override("font_size", 22)
	suit_v.add_child(suit_title)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	suit_v.add_child(grid)
	for suit in CardSuit.ALL:
		var b := Button.new()
		b.text = CardSuit.display_name(suit)
		b.custom_minimum_size = Vector2(150, 52)
		b.add_theme_color_override("font_color", CardSuit.color(suit))
		var captured := suit
		b.pressed.connect(func(): _on_suit_picked(captured))
		grid.add_child(b)
	suit_center.add_child(_suit_panel)

	_end_dimmer = ColorRect.new()
	_end_dimmer.color = Color(0, 0, 0, 0.6)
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
	var end_v := VBoxContainer.new()
	end_v.add_theme_constant_override("separation", 12)
	_end_panel.add_child(end_v)
	_end_title = Label.new()
	_end_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_end_title.add_theme_font_size_override("font_size", 28)
	end_v.add_child(_end_title)
	_end_turns = Label.new()
	_end_turns.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	end_v.add_child(_end_turns)
	var again := Button.new()
	again.text = "Jogar novamente"
	again.pressed.connect(_on_restart_pressed)
	end_v.add_child(again)
	var menu_btn := Button.new()
	menu_btn.text = "Voltar ao menu"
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
	if state == MatchState.Value.BOT_TURN and not _bot_busy:
		_run_bot_turn()


func _run_bot_turn() -> void:
	_bot_busy = true
	while is_instance_valid(self):
		if _manager.state == MatchState.Value.BOT_CHOOSING_SUIT:
			await get_tree().create_timer(0.45).timeout
			if _manager.state == MatchState.Value.BOT_CHOOSING_SUIT:
				_manager.bot_auto_choose_suit()
			continue
		if _manager.state != MatchState.Value.BOT_TURN:
			break
		var delay := randf_range(BOT_THINK_MIN, BOT_THINK_MAX)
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
	get_tree().change_scene_to_file("res://scenes/Main.tscn")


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
	_active_suit_label.text = "Naipe ativo: %s" % CardSuit.display_name(_manager.active_suit)
	_active_suit_label.add_theme_color_override("font_color", CardSuit.color(_manager.active_suit))

	var human_can := _manager.can_human_click_cards()
	for card in _manager.player_hand:
		var view: CardView = CARD_SCENE.instantiate()
		_player_hand.add_child(view)
		view.apply_data(card)
		view.show_face()
		view.interactable = human_can
		view.playable_hint = _manager.is_card_playable_now(card)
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
		draw_view.position = Vector2(8, 4)
		draw_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_draw_count.text = "Compra\n%d" % _manager.draw_pile.size()
	_draw_count.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var top: CardData = _manager.get_top()
	if top != null:
		var discard_view: CardView = CARD_SCENE.instantiate()
		_discard_slot.add_child(discard_view)
		discard_view.apply_data(top)
		discard_view.show_face()
		discard_view.position = Vector2(8, 4)
		discard_view.scale = Vector2(1.05, 1.05)
		discard_view.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _hand_separation(count: int) -> int:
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
