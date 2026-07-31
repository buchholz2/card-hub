class_name GauderioTruco
extends RefCounted

## Apostas Truco / Retruco / Vale 4.
## stake atual; pending_stake se houver pedido aberto.

signal stake_changed(new_stake: int)
signal truco_requested(by_seat: int, to_stake: int)
signal truco_resolved(accepted: bool, fled: bool, awarded_team: int, points: int)

const STAKE_BASE := 1
const STAKE_TRUCO := 2
const STAKE_RETRUCO := 3
const STAKE_VALE4 := 4

var stake: int = STAKE_BASE
var pending_stake: int = 0
var pending_from_seat: int = -1
var last_raiser_team: int = -1 ## equipe que fez o último aumento aceito/pedido
var can_raise: bool = true
var format: String = GauderioSeats.FORMAT_1V1


func reset_hand() -> void:
	stake = STAKE_BASE
	pending_stake = 0
	pending_from_seat = -1
	last_raiser_team = -1
	can_raise = true
	stake_changed.emit(stake)


func has_pending() -> bool:
	return pending_stake > 0


func next_raise_value() -> int:
	match stake:
		STAKE_BASE:
			return STAKE_TRUCO
		STAKE_TRUCO:
			return STAKE_RETRUCO
		STAKE_RETRUCO:
			return STAKE_VALE4
		_:
			return -1


func raise_label(to_stake: int = -1) -> String:
	var v := to_stake if to_stake > 0 else next_raise_value()
	match v:
		STAKE_TRUCO:
			return "Truco"
		STAKE_RETRUCO:
			return "Retruco"
		STAKE_VALE4:
			return "Vale 4"
		_:
			return ""


func can_team_request(team: int) -> bool:
	if has_pending():
		return false
	if next_raise_value() < 0:
		return false
	if last_raiser_team < 0:
		return true
	return team != last_raiser_team


func request(from_seat: int) -> bool:
	if has_pending():
		return false
	var team := GauderioSeats.team_of(from_seat, format)
	if not can_team_request(team):
		return false
	var nxt := next_raise_value()
	if nxt < 0:
		return false
	pending_stake = nxt
	pending_from_seat = from_seat
	truco_requested.emit(from_seat, pending_stake)
	return true


func accept() -> bool:
	if not has_pending():
		return false
	stake = pending_stake
	last_raiser_team = GauderioSeats.team_of(pending_from_seat, format)
	pending_stake = 0
	pending_from_seat = -1
	stake_changed.emit(stake)
	truco_resolved.emit(true, false, -1, 0)
	return true


func flee(p_format: String = "") -> Dictionary:
	if not has_pending():
		return {"ok": false}
	var fmt := p_format if not p_format.is_empty() else format
	var points := stake
	var awarded := GauderioSeats.team_of(pending_from_seat, fmt)
	pending_stake = 0
	pending_from_seat = -1
	truco_resolved.emit(false, true, awarded, points)
	return {"ok": true, "awarded_team": awarded, "points": points, "format": fmt}


func raise_in_response(from_seat: int) -> bool:
	if not has_pending():
		return false
	var responder_team := GauderioSeats.team_of(from_seat, format)
	var asker_team := GauderioSeats.team_of(pending_from_seat, format)
	if responder_team == asker_team:
		return false
	stake = pending_stake
	var nxt := next_raise_value()
	if nxt < 0:
		return accept()
	pending_stake = nxt
	pending_from_seat = from_seat
	last_raiser_team = responder_team
	stake_changed.emit(stake)
	truco_requested.emit(from_seat, pending_stake)
	return true
