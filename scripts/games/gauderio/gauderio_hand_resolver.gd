class_name GauderioHandResolver
extends RefCounted

## Resolve vazas (rodadas) e vencedor da mão, incluindo empates.

## trick_winners[i] = seat vencedor da rodada i, ou -1 se empatou.


static func trick_winner(plays: Array) -> int:
	## plays: Array de {seat:int, card:CardData} na ordem jogada
	if plays.is_empty():
		return -1
	var best_seat: int = int(plays[0]["seat"])
	var best_card: CardData = plays[0]["card"] as CardData
	var tie := false
	for i in range(1, plays.size()):
		var seat: int = int(plays[i]["seat"])
		var card: CardData = plays[i]["card"] as CardData
		var cmp := GauderioStrength.compare(card, best_card)
		if cmp > 0:
			best_seat = seat
			best_card = card
			tie = false
		elif cmp == 0:
			## Empate de força entre as líderes atuais
			if GauderioStrength.compare(card, best_card) == 0 and GauderioStrength.strength(card) == GauderioStrength.strength(best_card):
				## Se empatou com a melhor, marca empate (várias cartas iguais)
				if GauderioStrength.compare(best_card, card) == 0:
					tie = true
	## Recalcular empate corretamente: vencedor é único se uma carta supera as outras
	return _unique_winner(plays)


static func _unique_winner(plays: Array) -> int:
	if plays.is_empty():
		return -1
	var best_str := -1
	var winners: Array[int] = []
	for p in plays:
		var card: CardData = p["card"] as CardData
		var s := GauderioStrength.strength(card)
		var seat: int = int(p["seat"])
		if s > best_str:
			best_str = s
			winners.clear()
			winners.append(seat)
		elif s == best_str:
			winners.append(seat)
	if winners.size() == 1:
		return winners[0]
	return -1 ## empate


## Retorna team vencedor da mão, ou -1 se ainda indefinido.
## trick_winners: Array[int] com -1 para empates; hand_starter_seat para desempate final.
static func resolve_hand_winner_team(
	trick_winners: Array,
	format: String,
	hand_starter_seat: int
) -> int:
	var results: Array[int] = []
	for w in trick_winners:
		results.append(int(w))

	## Contagem de vitórias claras por equipe
	var wins_a := 0
	var wins_b := 0
	for tw in results:
		var team := _team_or_neg(tw, format)
		if team == GauderioSeats.TEAM_A:
			wins_a += 1
		elif team == GauderioSeats.TEAM_B:
			wins_b += 1

	if wins_a >= 2:
		return GauderioSeats.TEAM_A
	if wins_b >= 2:
		return GauderioSeats.TEAM_B

	## Empate 1ª: vencedor da 2ª vence a mão
	if results.size() >= 2 and results[0] < 0 and results[1] >= 0:
		return GauderioSeats.team_of(results[1], format)

	## Empate 2ª: vencedor da 1ª vence
	if results.size() >= 2 and results[1] < 0 and results[0] >= 0:
		return GauderioSeats.team_of(results[0], format)

	## Empate 1ª e 2ª: vencedor da 3ª
	if results.size() >= 3 and results[0] < 0 and results[1] < 0 and results[2] >= 0:
		return GauderioSeats.team_of(results[2], format)

	## Empate 3ª: vencedor da 1ª
	if results.size() >= 3 and results[2] < 0 and results[0] >= 0:
		return GauderioSeats.team_of(results[0], format)

	## Todas empatadas: vence quem iniciou a mão
	if results.size() >= 3 and results[0] < 0 and results[1] < 0 and results[2] < 0:
		return GauderioSeats.team_of(hand_starter_seat, format)

	if results.size() < 3:
		return -1

	if wins_a == 1 and wins_b == 1:
		if results[2] >= 0:
			return GauderioSeats.team_of(results[2], format)
		return GauderioSeats.team_of(results[0], format) if results[0] >= 0 else GauderioSeats.team_of(hand_starter_seat, format)

	if wins_a == 1 and wins_b == 0:
		return GauderioSeats.TEAM_A
	if wins_b == 1 and wins_a == 0:
		return GauderioSeats.TEAM_B

	return GauderioSeats.team_of(hand_starter_seat, format)


static func _team_or_neg(seat: int, format: String) -> int:
	if seat < 0:
		return -1
	return GauderioSeats.team_of(seat, format)


## Após N tricks, a mão já pode terminar?
static func hand_finished(trick_winners: Array, format: String, hand_starter_seat: int) -> bool:
	if trick_winners.size() >= 3:
		return true
	if trick_winners.size() >= 2:
		var team := resolve_hand_winner_team(trick_winners, format, hand_starter_seat)
		## Com 2 vazas: termina se uma equipe já tem 2 wins claras
		var wins_a := 0
		var wins_b := 0
		for tw in trick_winners:
			var t := _team_or_neg(int(tw), format)
			if t == GauderioSeats.TEAM_A:
				wins_a += 1
			elif t == GauderioSeats.TEAM_B:
				wins_b += 1
		if wins_a >= 2 or wins_b >= 2:
			return true
		## Empate 1ª + vitória 2ª → mão acabou
		if int(trick_winners[0]) < 0 and int(trick_winners[1]) >= 0:
			return true
		## Vitória 1ª + empate 2ª → mão acabou
		if int(trick_winners[0]) >= 0 and int(trick_winners[1]) < 0:
			return true
	return false
