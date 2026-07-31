class_name GauderioSeats
extends RefCounted

## Quatro assentos, duas equipes. Parceiros em lados opostos (2v2).
## 0 = sul (humano), 1 = oeste, 2 = norte, 3 = leste.
## Em 1v1: sul (TIME A) vs norte (TIME B) — norte NÃO é parceiro.

const SEAT_SOUTH := 0
const SEAT_WEST := 1
const SEAT_NORTH := 2
const SEAT_EAST := 3

const TEAM_A := 0
const TEAM_B := 1

const FORMAT_1V1 := "1v1"
const FORMAT_2V2 := "2v2"


static func team_of(seat: int, format: String = FORMAT_2V2) -> int:
	if format == FORMAT_1V1:
		return TEAM_A if seat == SEAT_SOUTH else TEAM_B
	return TEAM_A if seat == SEAT_SOUTH or seat == SEAT_NORTH else TEAM_B


static func partner_of(seat: int) -> int:
	match seat:
		SEAT_SOUTH:
			return SEAT_NORTH
		SEAT_NORTH:
			return SEAT_SOUTH
		SEAT_WEST:
			return SEAT_EAST
		SEAT_EAST:
			return SEAT_WEST
		_:
			return seat


static func active_seats(format: String) -> Array[int]:
	var out: Array[int] = []
	if format == FORMAT_1V1:
		out.append(SEAT_SOUTH)
		out.append(SEAT_NORTH)
	else:
		out.append(SEAT_SOUTH)
		out.append(SEAT_WEST)
		out.append(SEAT_NORTH)
		out.append(SEAT_EAST)
	return out


static func next_seat(from: int, format: String) -> int:
	var seats := active_seats(format)
	var idx := seats.find(from)
	if idx < 0:
		return seats[0]
	return seats[(idx + 1) % seats.size()]


static func seat_label(seat: int, format: String) -> String:
	if format == FORMAT_1V1:
		return "Você" if seat == SEAT_SOUTH else "Bot"
	match seat:
		SEAT_SOUTH:
			return "Você"
		SEAT_WEST:
			return "Adversário E"
		SEAT_NORTH:
			return "Parceiro"
		SEAT_EAST:
			return "Adversário D"
		_:
			return "Assento %d" % seat
