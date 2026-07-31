extends Control

## Mesa Truco Gaudério 1v1 — preparada para 4 assentos.

const CARD_SCENE: PackedScene = preload("res://scenes/Card.tscn")

@onready var _background: Control = $Background
@onready var _score_you: Label = $UI/TopBar/ScoreYou
@onready var _score_bot: Label = $UI/TopBar/ScoreBot
@onready var _status: Label = $UI/TopBar/StatusLabel
@onready var _hand_value: Label = $UI/TopBar/HandValue
@onready var _tricks: Label = $UI/TopBar/TricksLabel
@onready var _menu_btn: Button = $UI/TopBar/MenuButton
@onready var _truco_btn: Button = $UI/ActionBar/TrucoButton
@onready var _hide_btn: Button = $UI/ActionBar/HideButton
@onready var _north_hand: HBoxContainer = $Table/NorthSeat/Hand
@onready var _south_hand: HBoxContainer = $Table/SouthSeat/Hand
@onready var _west_anchor: Control = $Table/WestSeat
@onready var _east_anchor: Control = $Table/EastSeat
@onready var _trick_area: HBoxContainer = $Table/CenterTrick/Cards
@onready var _north_label: Label = $Table/NorthSeat/Label
@onready var _south_label: Label = $Table/SouthSeat/Label
@onready var _truco_modal: PanelContainer = $UI/TrucoModal
@onready var _truco_title: Label = $UI/TrucoModal/VBox/Title
@onready var _accept_btn: Button = $UI/TrucoModal/VBox/AcceptButton
@onready var _flee_btn: Button = $UI/TrucoModal/VBox/FleeButton
@onready var _raise_btn: Button = $UI/TrucoModal/VBox/RaiseButton
@onready var _result_panel: PanelContainer = $UI/ResultPanel
@onready var _result_label: Label = $UI/ResultPanel/VBox/ResultLabel
@onready var _continue_btn: Button = $UI/ResultPanel/VBox/ContinueButton
@onready var _fx_flash: ColorRect = $UI/FxFlash

var _match: GauderioMatch
var _bot: GauderioBot
var _bot_busy: bool = false
var _card_hidden: bool = false


func _ready() -> void:
	GauderioCardTextures.use_sprites = true
	GauderioCardTextures.art_pack = "pilot_v2"
	if GauderioCardTextures.pilot_style not in ["a", "b", "c"]:
		GauderioCardTextures.set_pilot_style("b")
	_apply_theme()
	_west_anchor.modulate.a = 0.35
	_east_anchor.modulate.a = 0.35
	_truco_modal.visible = false
	_result_panel.visible = false
	_fx_flash.modulate.a = 0.0
	_menu_btn.pressed.connect(func(): SceneNav.go_menu(get_tree()))
	_truco_btn.pressed.connect(_on_truco_pressed)
	_hide_btn.pressed.connect(_on_hide_pressed)
	_accept_btn.pressed.connect(_on_accept)
	_flee_btn.pressed.connect(_on_flee)
	_raise_btn.pressed.connect(_on_raise)
	_continue_btn.pressed.connect(_on_continue)
	_start_match()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		SceneNav.go_menu(get_tree())
		accept_event()


func _apply_theme() -> void:
	if _background is TableFelt:
		(_background as TableFelt).base_color = CardHubTheme.TABLE_GREEN_DEEP
		(_background as TableFelt).queue_redraw()
	CardHubTheme.apply_secondary_button(_menu_btn)
	CardHubTheme.apply_primary_button(_truco_btn)
	CardHubTheme.apply_secondary_button(_hide_btn)
	CardHubTheme.apply_primary_button(_accept_btn)
	CardHubTheme.apply_secondary_button(_flee_btn)
	CardHubTheme.apply_primary_button(_raise_btn)
	CardHubTheme.apply_primary_button(_continue_btn)
	CardHubTheme.apply_title_label(_truco_title, 28)
	CardHubTheme.apply_body_label(_status)
	CardHubTheme.apply_body_label(_score_you)
	CardHubTheme.apply_body_label(_score_bot)
	CardHubTheme.apply_body_label(_hand_value)
	CardHubTheme.apply_body_label(_tricks)
	CardHubTheme.apply_body_label(_north_label)
	CardHubTheme.apply_body_label(_south_label)
	CardHubTheme.apply_body_label(_result_label)
	CardHubTheme.apply_panel_container(_truco_modal)
	CardHubTheme.apply_panel_container(_result_panel)


func _start_match() -> void:
	_match = GauderioMatch.new()
	_bot = GauderioBot.new()
	_bot.sync_difficulty_from_settings()
	_bot.seat = GauderioSeats.SEAT_NORTH
	_match.state_changed.connect(_on_state)
	_match.hand_dealt.connect(_refresh_all)
	_match.card_played.connect(func(_s, _c): _refresh_all())
	_match.trick_resolved.connect(_on_trick_resolved)
	_match.hand_finished.connect(_on_hand_finished)
	_match.match_finished.connect(_on_match_finished)
	_match.truco_prompt.connect(_on_truco_prompt)
	_match.score_changed.connect(_refresh_score)
	_match.start_match(GauderioSeats.FORMAT_1V1, 12)
	_refresh_all()
	_maybe_bot()


func _refresh_score() -> void:
	_score_you.text = "Você %d" % _match.score_a
	_score_bot.text = "·  Bot %d" % _match.score_b
	_hand_value.text = "Mão: %d pt" % _match.truco.stake
	var bits: PackedStringArray = []
	for i in _match.trick_winners.size():
		var w: int = _match.trick_winners[i]
		if w < 0:
			bits.append("R%d: empate" % (i + 1))
		else:
			bits.append("R%d: %s" % [i + 1, "Você" if w == GauderioSeats.SEAT_SOUTH else "Bot"])
	_tricks.text = " · ".join(bits) if bits.size() > 0 else "Rodada %d/3" % (_match.trick_index + 1)


func _refresh_all() -> void:
	_refresh_score()
	_clear(_north_hand)
	_clear(_south_hand)
	_clear(_trick_area)
	_north_label.text = "Bot"
	_south_label.text = "Você"
	var starter := "Você" if _match.hand_starter == GauderioSeats.SEAT_SOUTH else "Bot"
	_status.text = "Mão %d · Inicia: %s · Turno: %s" % [
		_match.hand_number,
		starter,
		"Você" if _match.turn_seat == GauderioSeats.SEAT_SOUTH else "Bot",
	]
	for c in _match.get_hand(GauderioSeats.SEAT_NORTH):
		var v := _make_card(c, false, false)
		_north_hand.add_child(v)
	for c in _match.get_hand(GauderioSeats.SEAT_SOUTH):
		var can := _match.can_play_card(GauderioSeats.SEAT_SOUTH, c)
		var v := _make_card(c, true, can)
		v.card_pressed.connect(_on_card_pressed)
		_south_hand.add_child(v)
	for p in _match.current_trick:
		var face := true
		var v := _make_card(p["card"] as CardData, face, false)
		_trick_area.add_child(v)
	_truco_btn.disabled = (
		not _match.is_human_turn()
		or _match.plays_blocked()
		or not _match.truco.can_team_request(GauderioSeats.TEAM_A)
		or _match.truco.next_raise_value() < 0
	)
	_truco_btn.text = _match.truco.raise_label() if _match.truco.next_raise_value() > 0 else "Truco"
	_hide_btn.disabled = not _match.is_human_turn()


func _make_card(data: CardData, face: bool, interact: bool) -> CardView:
	var v: CardView = CARD_SCENE.instantiate()
	v.gauderio_style = true
	v.apply_data(data)
	if face:
		v.show_face()
	else:
		v.show_back()
	v.interactable = interact
	v.playable_hint = interact
	if GauderioStrength.is_manilha(data) and face:
		v.modulate = Color(1.05, 1.02, 0.92)
	return v


func _clear(node: Node) -> void:
	for c in node.get_children():
		c.queue_free()


func _on_card_pressed(view: CardView) -> void:
	if view.data == null:
		return
	if _match.play_card(GauderioSeats.SEAT_SOUTH, view.data):
		_fx_play_impact()
		_refresh_all()
		_maybe_bot()
	else:
		view.play_error_shake()


func _on_truco_pressed() -> void:
	if _match.request_truco(GauderioSeats.SEAT_SOUTH):
		_fx_truco_pulse(2)
		## Bot responde
		_bot_respond_truco()


func _on_hide_pressed() -> void:
	_card_hidden = not _card_hidden
	_hide_btn.text = "Mostrar" if _card_hidden else "Esconder"
	if _card_hidden:
		GauderioFx.cover_card(_south_hand)
	else:
		_south_hand.modulate.a = 1.0


func _on_truco_prompt(from_seat: int, to_stake: int, label: String) -> void:
	if from_seat == GauderioSeats.SEAT_NORTH:
		_show_truco_modal(label, to_stake)
		_fx_truco_pulse(to_stake)


func _show_truco_modal(label: String, to_stake: int) -> void:
	_truco_modal.visible = true
	_truco_title.text = "%s!" % label.to_upper()
	_raise_btn.visible = to_stake < GauderioTruco.STAKE_VALE4
	var nxt := to_stake + 1
	if to_stake == 2:
		_raise_btn.text = "Retruco"
	elif to_stake == 3:
		_raise_btn.text = "Vale 4"
	else:
		_raise_btn.visible = false
	_refresh_all()


func _hide_truco_modal() -> void:
	_truco_modal.visible = false


func _on_accept() -> void:
	_match.respond_accept()
	_hide_truco_modal()
	_refresh_all()
	_maybe_bot()


func _on_flee() -> void:
	_match.respond_flee()
	_hide_truco_modal()
	_refresh_all()
	if _match.state == GauderioState.Value.HAND_RESULT:
		_show_hand_result()
	elif _match.state == GauderioState.Value.MATCH_RESULT:
		pass
	else:
		_on_continue()


func _on_raise() -> void:
	if _match.respond_raise(GauderioSeats.SEAT_SOUTH):
		_hide_truco_modal()
		_fx_truco_pulse(_match.truco.pending_stake)
		_bot_respond_truco()


func _bot_respond_truco() -> void:
	_refresh_all()
	await get_tree().create_timer(_think_delay()).timeout
	if not is_instance_valid(self) or _match == null:
		return
	if _match.state != GauderioState.Value.WAITING_TRUCO_RESPONSE:
		return
	## Se o bot pediu, humano responde via modal; se humano pediu, bot responde aqui
	if _match.truco.pending_from_seat == GauderioSeats.SEAT_SOUTH:
		var choice := _bot.choose_truco_response(_match)
		match choice:
			"flee":
				_match.respond_flee()
				_refresh_all()
				if _match.state == GauderioState.Value.HAND_RESULT or _match.state == GauderioState.Value.MATCH_RESULT:
					_show_hand_result()
				else:
					_on_continue()
			"raise":
				_match.respond_raise(GauderioSeats.SEAT_NORTH)
				_show_truco_modal(_match.truco.raise_label(_match.truco.pending_stake), _match.truco.pending_stake)
			_:
				_match.respond_accept()
				_hide_truco_modal()
				_refresh_all()
				_maybe_bot()


func _maybe_bot() -> void:
	if _bot_busy:
		return
	if _match.state == GauderioState.Value.MATCH_RESULT:
		_show_hand_result()
		return
	if _match.state == GauderioState.Value.HAND_RESULT:
		_show_hand_result()
		return
	if not _match.is_bot_turn() or _match.plays_blocked():
		return
	_bot_busy = true
	_match.set_bot_thinking(true)
	_refresh_all()
	await get_tree().create_timer(_think_delay()).timeout
	if not is_instance_valid(self):
		return
	if _bot.wants_to_request_truco(_match):
		if _match.request_truco(GauderioSeats.SEAT_NORTH):
			_bot_busy = false
			_show_truco_modal(_match.truco.raise_label(_match.truco.pending_stake), _match.truco.pending_stake)
			_fx_truco_pulse(_match.truco.pending_stake)
			return
	var card := _bot.choose_card(_match)
	if card != null:
		_match.play_card(GauderioSeats.SEAT_NORTH, card)
		_fx_play_impact()
	_match.set_bot_thinking(false)
	_bot_busy = false
	_refresh_all()
	if _match.state == GauderioState.Value.HAND_RESULT or _match.state == GauderioState.Value.MATCH_RESULT:
		_show_hand_result()
	elif _match.is_bot_turn():
		_maybe_bot()


func _think_delay() -> float:
	var r: Vector2 = SettingsFacade.get_bot_think_range()
	return randf_range(r.x, r.y)


func _on_trick_resolved(winner: int, _idx: int) -> void:
	_refresh_all()
	if winner < 0:
		_fx_flash_color(Color(0.8, 0.8, 0.7, 0.35))
	else:
		_fx_flash_color(Color(0.85, 0.75, 0.3, 0.4))
	## Continuar bot se necessário após breve pausa
	await get_tree().create_timer(0.35).timeout
	_maybe_bot()


func _on_hand_finished(_team: int, _pts: int) -> void:
	_show_hand_result()


func _on_match_finished(_team: int) -> void:
	_show_hand_result()


func _show_hand_result() -> void:
	_result_panel.visible = true
	if _match.state == GauderioState.Value.MATCH_RESULT:
		var win := _match.score_a >= _match.target_points
		_result_label.text = "Vitória!" if win else "Derrota"
		_continue_btn.text = "Menu"
	else:
		var t := _match.last_hand_winner_team
		_result_label.text = "Você levou a mão (+%d)" % _match.truco.stake if t == GauderioSeats.TEAM_A else "Bot levou a mão (+%d)" % _match.truco.stake
		## stake já foi aplicado; mostrar pts da mão pelo last emit — usar placar
		_result_label.text = "Mão encerrada · Você %d × Bot %d" % [_match.score_a, _match.score_b]
		_continue_btn.text = "Próxima mão"
	_fx_flash_color(Color(1, 0.85, 0.3, 0.35))


func _on_continue() -> void:
	_result_panel.visible = false
	if _match.state == GauderioState.Value.MATCH_RESULT:
		SceneNav.go_menu(get_tree())
		return
	_match.continue_after_hand()
	_refresh_all()
	_maybe_bot()


func _on_state(_s: GauderioState.Value) -> void:
	_refresh_all()


func _fx_flash_color(c: Color) -> void:
	_fx_flash.color = c
	_fx_flash.modulate.a = 1.0
	var dur: float = SettingsFacade.get_tween_duration(0.35)
	if dur <= 0.0:
		_fx_flash.modulate.a = 0.0
		return
	var tw := create_tween()
	tw.tween_property(_fx_flash, "modulate:a", 0.0, dur)


func _fx_truco_pulse(level: int) -> void:
	match level:
		4:
			GauderioFx.stamp_vale4(self)
		3:
			GauderioFx.stamp_retruco(self)
		_:
			GauderioFx.stamp_truco(self)
	var intensity := 0.2 + 0.1 * float(level)
	_fx_flash_color(Color(0.9, 0.2, 0.15, intensity))


func _fx_play_impact() -> void:
	GauderioFx.table_impact(_trick_area)
