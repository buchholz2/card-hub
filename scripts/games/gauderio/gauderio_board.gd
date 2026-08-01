extends Control

## Mesa Truco Gaudério 1v1 — preparada para 4 assentos.

const CARD_SCENE: PackedScene = preload("res://scenes/Card.tscn")
const RotateOverlayScript := preload("res://scripts/ui/rotate_device_overlay.gd")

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
var _pause: PauseOverlay
var _settings_overlay: SettingsOverlay
var _bot_status: Label
var _round_markers: HBoxContainer
var _selected_hand_index: int = 0
var _hands_played: int = 0
var _truco_accepted: int = 0
var _truco_btn_busy: bool = false
var _audio: Node
var _replay_btn: Button
var _menu_result_btn: Button
var _active_tweens: Array[Tween] = []


func _ready() -> void:
	## Preview: naipe final + fallback.
	GauderioCardTextures.apply_match_redraw_preview()
	_audio = get_tree().root.get_node_or_null("/root/AudioManager")
	_apply_theme()
	_ensure_hud_extras()
	_west_anchor.modulate.a = 0.35
	_east_anchor.modulate.a = 0.35
	_truco_modal.visible = false
	_result_panel.visible = false
	_fx_flash.modulate.a = 0.0
	_menu_btn.text = "Pausa"
	_menu_btn.pressed.connect(_on_pause_pressed)
	_truco_btn.pressed.connect(_on_truco_pressed)
	_hide_btn.pressed.connect(_on_hide_pressed)
	_accept_btn.pressed.connect(_on_accept)
	_flee_btn.pressed.connect(_on_flee)
	_raise_btn.pressed.connect(_on_raise)
	_continue_btn.pressed.connect(_on_continue)
	_pause = PauseOverlay.new()
	add_child(_pause)
	_pause.restart_requested.connect(_restart_match)
	_pause.quit_to_menu_requested.connect(func(): SceneNav.go_menu(get_tree()))
	_pause.open_settings_requested.connect(_open_settings_from_pause)
	_settings_overlay = SettingsOverlay.new()
	add_child(_settings_overlay)
	_settings_overlay.closed.connect(_on_settings_overlay_closed)
	add_child(RotateOverlayScript.new())
	_start_match()


func _exit_tree() -> void:
	for tw in _active_tweens:
		if tw != null and tw.is_valid():
			tw.kill()
	_active_tweens.clear()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		if _truco_modal.visible:
			return
		if _result_panel.visible and _match != null and _match.state == GauderioState.Value.MATCH_RESULT:
			return
		_on_pause_pressed()
		accept_event()
		return
	if _pause != null and _pause.blocks_input():
		return
	if event.is_action_pressed("request_truco"):
		_on_truco_pressed()
		accept_event()
	elif event.is_action_pressed("hide_card"):
		_on_hide_pressed()
		accept_event()
	elif event.is_action_pressed("select_card_left"):
		_move_hand_selection(-1)
		accept_event()
	elif event.is_action_pressed("select_card_right"):
		_move_hand_selection(1)
		accept_event()
	elif event.is_action_pressed("play_selected_card") or event.is_action_pressed("ui_accept"):
		_play_selected_card()
		accept_event()


func _ensure_hud_extras() -> void:
	if _bot_status == null:
		_bot_status = Label.new()
		_bot_status.name = "BotStatus"
		_bot_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_bot_status.visible = false
		$Table/NorthSeat.add_child(_bot_status)
	if _round_markers == null:
		_round_markers = HBoxContainer.new()
		_round_markers.name = "RoundMarkers"
		_round_markers.alignment = BoxContainer.ALIGNMENT_CENTER
		_round_markers.add_theme_constant_override("separation", 8)
		$UI/TopBar.add_child(_round_markers)
		for i in 3:
			var m := Label.new()
			m.text = "○"
			m.add_theme_font_size_override("font_size", 18)
			_round_markers.add_child(m)
	var result_vbox := _result_panel.get_node_or_null("VBox") as VBoxContainer
	if result_vbox != null and _replay_btn == null:
		_replay_btn = Button.new()
		_replay_btn.text = "Jogar novamente"
		_replay_btn.visible = false
		_replay_btn.custom_minimum_size = Vector2(220, 48)
		result_vbox.add_child(_replay_btn)
		_replay_btn.pressed.connect(_restart_match)
		_menu_result_btn = Button.new()
		_menu_result_btn.text = "Voltar ao menu"
		_menu_result_btn.visible = false
		_menu_result_btn.custom_minimum_size = Vector2(220, 48)
		result_vbox.add_child(_menu_result_btn)
		_menu_result_btn.pressed.connect(func(): SceneNav.go_menu(get_tree()))


func _apply_theme() -> void:
	if _background is TableFelt:
		(_background as TableFelt).base_color = (
			Color("001A0F") if CardHubTheme.is_high_contrast() else CardHubTheme.TABLE_GREEN_DEEP
		)
		(_background as TableFelt).queue_redraw()
	CardHubTheme.apply_secondary_button(_menu_btn)
	CardHubTheme.apply_truco_button(_truco_btn)
	CardHubTheme.apply_secondary_button(_hide_btn)
	CardHubTheme.apply_accept_button(_accept_btn)
	CardHubTheme.apply_danger_button(_flee_btn)
	CardHubTheme.apply_truco_button(_raise_btn)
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
	if _bot_status != null:
		CardHubTheme.apply_body_label(_bot_status, true)
	if _replay_btn != null:
		CardHubTheme.apply_primary_button(_replay_btn)
	if _menu_result_btn != null:
		CardHubTheme.apply_secondary_button(_menu_result_btn)
	_score_you.add_theme_font_size_override("font_size", CardHubTheme.FONT_SCORE)
	_score_bot.add_theme_font_size_override("font_size", CardHubTheme.FONT_SCORE)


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
	_score_bot.text = "Bot %d" % _match.score_b
	_hand_value.text = "Mão: %d pt" % _match.truco.stake
	var bits: PackedStringArray = []
	for i in _match.trick_winners.size():
		var w: int = _match.trick_winners[i]
		if w < 0:
			bits.append("R%d: =" % (i + 1))
		else:
			bits.append("R%d: %s" % [i + 1, "Você" if w == GauderioSeats.SEAT_SOUTH else "Bot"])
	_tricks.text = " · ".join(bits) if bits.size() > 0 else "Rodada %d/3" % (_match.trick_index + 1)
	_update_round_markers()


func _update_round_markers() -> void:
	if _round_markers == null:
		return
	for i in 3:
		var m: Label = _round_markers.get_child(i) as Label
		if m == null:
			continue
		if i < _match.trick_winners.size():
			var w: int = _match.trick_winners[i]
			if w < 0:
				m.text = "◆"
				m.add_theme_color_override("font_color", CardHubTheme.AGED_GOLD)
			elif w == GauderioSeats.SEAT_SOUTH:
				m.text = "●"
				m.add_theme_color_override("font_color", CardHubTheme.ACCEPT_GREEN)
			else:
				m.text = "●"
				m.add_theme_color_override("font_color", CardHubTheme.DANGER)
		elif i == _match.trick_index:
			m.text = "◎"
			m.add_theme_color_override("font_color", CardHubTheme.text_primary())
		else:
			m.text = "○"
			m.add_theme_color_override("font_color", CardHubTheme.text_secondary())


func _refresh_all() -> void:
	_refresh_score()
	_clear(_north_hand)
	_clear(_south_hand)
	_clear(_trick_area)
	_north_label.text = "Bot"
	_south_label.text = "Você"
	var starter := "Você" if _match.hand_starter == GauderioSeats.SEAT_SOUTH else "Bot"
	var turn := "Você" if _match.turn_seat == GauderioSeats.SEAT_SOUTH else "Bot"
	if _match.is_bot_thinking():
		turn = "Bot pensando"
	_status.text = "Mão %d · Inicia: %s · Turno: %s" % [_match.hand_number, starter, turn]
	if _bot_status != null:
		_bot_status.visible = _match.is_bot_thinking()
		_bot_status.text = "Oponente está pensando..."
	for c in _match.get_hand(GauderioSeats.SEAT_NORTH):
		var v := _make_card(c, false, false)
		_north_hand.add_child(v)
	var south_cards := _match.get_hand(GauderioSeats.SEAT_SOUTH)
	if _selected_hand_index >= south_cards.size():
		_selected_hand_index = maxi(0, south_cards.size() - 1)
	for i in south_cards.size():
		var c2: CardData = south_cards[i]
		var can := _match.can_play_card(GauderioSeats.SEAT_SOUTH, c2)
		var v2 := _make_card(c2, true, can and not (_pause != null and _pause.blocks_input()))
		if i == _selected_hand_index and _match.is_human_turn():
			v2.position.y = -10
			v2.modulate = v2.modulate.lightened(0.05)
		v2.card_pressed.connect(_on_card_pressed)
		_south_hand.add_child(v2)
	for p in _match.current_trick:
		var face := true
		var v3 := _make_card(p["card"] as CardData, face, false)
		_trick_area.add_child(v3)
	var truco_ok := (
		_match.is_human_turn()
		and not _match.plays_blocked()
		and _match.truco.can_team_request(GauderioSeats.TEAM_A)
		and _match.truco.next_raise_value() > 0
		and not _truco_btn_busy
		and not (_pause != null and _pause.blocks_input())
	)
	_truco_btn.disabled = not truco_ok
	_truco_btn.text = _match.truco.raise_label() if _match.truco.next_raise_value() > 0 else "Truco"
	_hide_btn.disabled = not _match.is_human_turn() or (_pause != null and _pause.blocks_input())
	_pulse_truco_if_needed(truco_ok)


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
	if _pause != null and _pause.blocks_input():
		return
	if _match.play_card(GauderioSeats.SEAT_SOUTH, view.data):
		_sfx("play_card")
		SettingsFacade.try_vibrate(18)
		_fx_play_impact()
		_refresh_all()
		_maybe_bot()
	else:
		_sfx("play_invalid")
		SettingsFacade.try_vibrate(25)
		view.play_error_shake()


func _on_truco_pressed() -> void:
	if _truco_btn_busy or _truco_btn.disabled:
		return
	if _pause != null and _pause.blocks_input():
		return
	_truco_btn_busy = true
	if _match.request_truco(GauderioSeats.SEAT_SOUTH):
		_sfx_truco(_match.truco.pending_stake)
		SettingsFacade.try_vibrate(35)
		_fx_truco_pulse(_match.truco.pending_stake)
		_bot_respond_truco()
	_truco_btn_busy = false


func _on_hide_pressed() -> void:
	_card_hidden = not _card_hidden
	_hide_btn.text = "Mostrar" if _card_hidden else "Esconder"
	_sfx("play_draw")
	if _card_hidden:
		GauderioFx.cover_card(_south_hand)
	else:
		_south_hand.modulate.a = 1.0


func _on_truco_prompt(from_seat: int, to_stake: int, label: String) -> void:
	if from_seat == GauderioSeats.SEAT_NORTH:
		_show_truco_modal(label, to_stake)
		_sfx_truco(to_stake)
		_fx_truco_pulse(to_stake)


func _show_truco_modal(label: String, to_stake: int) -> void:
	_truco_modal.visible = true
	_truco_modal.modulate.a = 0.0
	_truco_title.text = "%s!" % label.to_upper()
	_raise_btn.visible = to_stake < GauderioTruco.STAKE_VALE4
	if to_stake == 2:
		_raise_btn.text = "Retruco"
	elif to_stake == 3:
		_raise_btn.text = "Vale 4"
	else:
		_raise_btn.visible = false
	_refresh_all()
	_accept_btn.grab_focus()
	var dur: float = float(SettingsFacade.get_tween_duration(float(CardHubTheme.ANIM_MODAL_IN)))
	if dur > 0.0:
		var tw := create_tween()
		_active_tweens.append(tw)
		tw.tween_property(_truco_modal, "modulate:a", 1.0, dur)
	else:
		_truco_modal.modulate.a = 1.0


func _hide_truco_modal() -> void:
	_truco_modal.visible = false


func _on_accept() -> void:
	_match.respond_accept()
	_truco_accepted += 1
	_sfx_named("truco_accept")
	_hide_truco_modal()
	_refresh_all()
	_maybe_bot()


func _on_flee() -> void:
	_match.respond_flee()
	_sfx_named("truco_flee")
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
	_result_panel.modulate.a = 1.0
	if _match.state == GauderioState.Value.MATCH_RESULT:
		var win := _match.score_a >= _match.target_points
		var lines: PackedStringArray = []
		lines.append("Vitória!" if win else "Derrota")
		lines.append("Placar final: Você %d × Bot %d" % [_match.score_a, _match.score_b])
		lines.append("Mãos jogadas: %d" % maxi(1, _hands_played))
		lines.append("Truco aceitos: %d" % _truco_accepted)
		_result_label.text = "\n".join(lines)
		_continue_btn.visible = false
		if _replay_btn != null:
			_replay_btn.visible = true
			CardHubTheme.apply_primary_button(_replay_btn)
			_replay_btn.grab_focus()
		if _menu_result_btn != null:
			_menu_result_btn.visible = true
		if win:
			_sfx_named("play_win")
			SettingsFacade.try_vibrate(40)
		else:
			_sfx_named("play_lose")
	else:
		_hands_played = maxi(_hands_played, _match.hand_number)
		_result_label.text = "Mão encerrada · Você %d × Bot %d" % [_match.score_a, _match.score_b]
		_continue_btn.visible = true
		_continue_btn.text = "Próxima mão"
		if _replay_btn != null:
			_replay_btn.visible = false
		if _menu_result_btn != null:
			_menu_result_btn.visible = false
		_continue_btn.grab_focus()
		_sfx_named("point_gain")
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
	if CardHubTheme.reduce_fx():
		return
	_fx_flash.color = c
	_fx_flash.modulate.a = 1.0
	var dur: float = float(SettingsFacade.get_tween_duration(0.35))
	if dur <= 0.0:
		_fx_flash.modulate.a = 0.0
		return
	var tw := create_tween()
	_active_tweens.append(tw)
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
	_sfx_named("card_table_hit")


func _on_pause_pressed() -> void:
	if _pause == null:
		return
	_sfx("play_button")
	_pause.toggle_pause()


func _open_settings_from_pause() -> void:
	## Mantém a partida: configurações embutidas sobre a pausa.
	if _settings_overlay == null:
		return
	_pause.visible = false
	get_tree().paused = true
	_settings_overlay.open_embedded()


func _on_settings_overlay_closed() -> void:
	if _pause != null:
		_pause.resume_ui()
	_apply_theme()
	_refresh_all()

func _restart_match() -> void:
	get_tree().paused = false
	if _pause != null:
		_pause.visible = false
	_hands_played = 0
	_truco_accepted = 0
	_card_hidden = false
	_hide_btn.text = "Esconder"
	_south_hand.modulate.a = 1.0
	_result_panel.visible = false
	_truco_modal.visible = false
	_start_match()


func _move_hand_selection(delta: int) -> void:
	var n := _south_hand.get_child_count()
	if n <= 0:
		return
	_selected_hand_index = clampi(_selected_hand_index + delta, 0, n - 1)
	_sfx_named("card_select")
	_refresh_all()


func _play_selected_card() -> void:
	if _selected_hand_index < 0 or _selected_hand_index >= _south_hand.get_child_count():
		return
	var view := _south_hand.get_child(_selected_hand_index) as CardView
	if view != null:
		_on_card_pressed(view)


func _pulse_truco_if_needed(available: bool) -> void:
	if not available or CardHubTheme.reduce_fx():
		_truco_btn.scale = Vector2.ONE
		return
	var m := SettingsFacade.S()
	if m.reduced_motion or not m.animations_enabled:
		_truco_btn.scale = Vector2.ONE
		return
	## Pulso leve sem loop infinito: um ciclo curto sob demanda no refresh.
	if _truco_btn.scale.x > 1.01:
		return
	var tw := create_tween()
	_active_tweens.append(tw)
	tw.tween_property(_truco_btn, "scale", Vector2(1.04, 1.04), 0.18)
	tw.tween_property(_truco_btn, "scale", Vector2.ONE, 0.18)


func _sfx(method: String) -> void:
	if _audio != null and _audio.has_method(method):
		_audio.call(method)


func _sfx_named(id: String) -> void:
	if _audio == null:
		return
	match id:
		"truco_accept":
			if _audio.has_method("play_truco_accept"):
				_audio.play_truco_accept()
		"truco_flee":
			if _audio.has_method("play_truco_flee"):
				_audio.play_truco_flee()
		"point_gain":
			if _audio.has_method("play_point"):
				_audio.play_point()
		"card_table_hit":
			if _audio.has_method("play_table_hit"):
				_audio.play_table_hit()
		"card_select":
			if _audio.has_method("play_select"):
				_audio.play_select()
		"play_win":
			_sfx("play_win")
		"play_lose":
			_sfx("play_lose")


func _sfx_truco(stake: int) -> void:
	if _audio != null and _audio.has_method("play_truco_level"):
		_audio.play_truco_level(stake)
	else:
		_sfx("play_special")
