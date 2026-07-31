class_name GauderioBot
extends RefCounted

## Bot 1v1 do Truco Gaudério. Nunca acessa a mão humana.

var difficulty: String = "normal"
var seat: int = GauderioSeats.SEAT_NORTH
var rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _init() -> void:
	rng.randomize()


func sync_difficulty_from_settings() -> void:
	difficulty = SettingsFacade.S().bot_difficulty


## Decide carta a jogar. Retorna CardData da própria mão ou null.
func choose_card(match: GauderioMatch) -> CardData:
	var hand := match.get_hand(seat)
	if hand.is_empty():
		return null
	var trick: Array = match.current_trick
	match difficulty:
		"easy":
			return _choose_easy(hand, trick)
		"hard":
			return _choose_hard(hand, trick, match)
		_:
			return _choose_normal(hand, trick, match)


## Resposta a truco: "accept" | "flee" | "raise"
func choose_truco_response(match: GauderioMatch) -> String:
	var hand := match.get_hand(seat)
	var power := _hand_power(hand)
	var pending := match.truco.pending_stake
	match difficulty:
		"easy":
			if power < 8 and rng.randf() < 0.35:
				return "flee"
			if pending < 4 and power > 18 and rng.randf() < 0.15:
				return "raise"
			return "accept"
		"hard":
			if power < 6:
				return "flee"
			if power >= 20 and pending < 4:
				return "raise"
			if power < 12 and pending >= 3:
				return "flee"
			return "accept"
		_:
			if power < 7 and pending >= 3:
				return "flee"
			if power >= 22 and pending < 4 and rng.randf() < 0.4:
				return "raise"
			if power < 10 and rng.randf() < 0.25:
				return "flee"
			return "accept"


## Pedir truco no próprio turno?
func wants_to_request_truco(match: GauderioMatch) -> bool:
	if match.plays_blocked():
		return false
	if not match.truco.can_team_request(GauderioSeats.team_of(seat, match.format)):
		return false
	if match.truco.next_raise_value() < 0:
		return false
	var hand := match.get_hand(seat)
	var power := _hand_power(hand)
	var score_self := match.team_score(GauderioSeats.team_of(seat, match.format))
	var score_opp := match.team_score(1 - GauderioSeats.team_of(seat, match.format))
	match difficulty:
		"easy":
			return power >= 18 and rng.randf() < 0.2
		"hard":
			if power >= 16:
				return true
			if score_opp >= match.target_points - 3 and power >= 12:
				return true
			return power >= 14 and match.trick_index == 0 and rng.randf() < 0.5
		_:
			return power >= 15 and rng.randf() < 0.35


func _hand_power(hand: Array[CardData]) -> int:
	var t := 0
	for c in hand:
		t += GauderioStrength.strength(c)
	return t


func _sorted_by_strength(hand: Array[CardData], ascending: bool) -> Array[CardData]:
	var out: Array[CardData] = hand.duplicate()
	out.sort_custom(func(a: CardData, b: CardData) -> bool:
		var cmp := GauderioStrength.compare(a, b)
		return cmp < 0 if ascending else cmp > 0
	)
	return out


func _choose_easy(hand: Array[CardData], trick: Array) -> CardData:
	## Joga aleatória válida; ocasionalmente a mais fraca
	if trick.is_empty():
		var sorted := _sorted_by_strength(hand, true)
		return sorted[0] if rng.randf() < 0.6 else hand[rng.randi_range(0, hand.size() - 1)]
	return hand[rng.randi_range(0, hand.size() - 1)]


func _choose_normal(hand: Array[CardData], trick: Array, match: GauderioMatch) -> CardData:
	var sorted_asc := _sorted_by_strength(hand, true)
	var sorted_desc := _sorted_by_strength(hand, false)
	if trick.is_empty():
		## Abre com carta média, preserva manilha
		for c in sorted_asc:
			if not GauderioStrength.is_manilha(c):
				return c
		return sorted_asc[0]
	## Seguir: tenta ganhar com a mais fraca que bate
	var best_opp := _best_in_trick(trick)
	for c in sorted_asc:
		if GauderioStrength.beats(c, best_opp):
			return c
	## Não ganha: descarta a mais fraca
	return sorted_asc[0]


func _choose_hard(hand: Array[CardData], trick: Array, match: GauderioMatch) -> CardData:
	var sorted_asc := _sorted_by_strength(hand, true)
	var sorted_desc := _sorted_by_strength(hand, false)
	var tricks_won_self := 0
	var tricks_won_opp := 0
	for w in match.trick_winners:
		if int(w) < 0:
			continue
		if GauderioSeats.team_of(int(w), match.format) == GauderioSeats.team_of(seat, match.format):
			tricks_won_self += 1
		else:
			tricks_won_opp += 1

	if trick.is_empty():
		if tricks_won_self == 1:
			## Já ganhou uma: pode economizar
			for c in sorted_asc:
				if not GauderioStrength.is_manilha(c):
					return c
		return sorted_desc[mini(1, sorted_desc.size() - 1)]

	var best_opp := _best_in_trick(trick)
	## Vitória imediata da mão se ganhar esta vaza
	if tricks_won_self == 1:
		for c in sorted_asc:
			if GauderioStrength.beats(c, best_opp):
				return c
	for c in sorted_asc:
		if GauderioStrength.beats(c, best_opp):
			return c
	return sorted_asc[0]


func _best_in_trick(trick: Array) -> CardData:
	var best: CardData = trick[0]["card"] as CardData
	for p in trick:
		var c: CardData = p["card"] as CardData
		if GauderioStrength.beats(c, best):
			best = c
	return best
