class_name GauderioCardTextures
extends RefCounted

## Cache de texturas do Truco Gaudério.
## Preview atual: redraw_ai (6 cartas piloto geradas com IA de imagem).
## Demais cartas: fallback procedural neutro.
## redraw_v1: rejeitado (simplificado demais).
## pilot_v2 A/B/C: arquivo rejeitado (só galeria).
## Tatú: legado — NÃO é o visual padrão.

const DIR_PILOT := "res://assets/cards/gauderio/pilot_v2/"
const DIR_REDRAW_AI := "res://assets/cards/gauderio/redraw_ai/"
const DIR_REDRAW := DIR_REDRAW_AI ## alias do pacote de preview ativo
const DIR_REDRAW_V1_REJECTED := "res://assets/cards/gauderio/redraw_v1/"
const DIR_REF_CROPS := "res://assets/cards/reference_crops/"
const DIR_CARDHUB_TATU := "res://assets/cards/gauderio/cardhub/"
const DIR_TATU_OPT := "res://assets/cards/gauderio/tatu_opt/"
const DIR_BACKS_LEGACY := "res://assets/cards/gauderio/backs/"

## Compat aliases (testes / docs antigos)
const DIR_CARDHUB := DIR_CARDHUB_TATU

## Preview: sprites do pacote ativo quando existirem.
static var use_sprites: bool = false
## Pacote: "none" | "redraw_ai" | "redraw_v1" | "pilot_v2" | "tatu"
static var art_pack: String = "none"
## Estilo piloto A/B/C — só galeria legado
static var pilot_style: String = "a"
static var back_variant: int = 0

static var _face_cache: Dictionary = {}
static var _back_cache: Dictionary = {}
static var _missing: Dictionary = {}


static func clear_cache() -> void:
	_face_cache.clear()
	_back_cache.clear()
	_missing.clear()


static func is_match_neutral() -> bool:
	return not use_sprites or art_pack == "none" or art_pack == "neutral"


static func prefers_neutral_procedural() -> bool:
	## Visual de fallback limpo quando não há sprite do pacote parcial.
	return is_match_neutral() or art_pack == "redraw_ai" or art_pack == "redraw_v1"


static func apply_match_neutral() -> void:
	use_sprites = false
	art_pack = "none"
	clear_cache()


static func apply_match_redraw_preview() -> void:
	## Preview temporário: 6 cartas IA + fallback neutro no resto.
	use_sprites = true
	art_pack = "redraw_ai"
	clear_cache()


static func apply_gallery_pilot() -> void:
	use_sprites = true
	art_pack = "pilot_v2"
	if pilot_style not in ["a", "b", "c"]:
		pilot_style = "a"
	clear_cache()


static func set_pilot_style(style: String) -> void:
	if style in ["a", "b", "c"]:
		pilot_style = style
		clear_cache()


static func rank_file_token(rank: String) -> String:
	match rank:
		CardRank.SOTA:
			return "10"
		CardRank.CAVALO:
			return "11"
		CardRank.REI:
			return "12"
		_:
			return rank


static func suit_file_token(suit: String) -> String:
	## Recortes/piloto usam bastos; o jogo usa paus.
	if suit == CardSuit.PAUS:
		return "bastos"
	return suit


static func face_filename(suit: String, rank: String) -> String:
	return "%s_%s.png" % [suit, rank_file_token(rank)]


static func redraw_face_filename(suit: String, rank: String) -> String:
	return "%s_%s.png" % [suit_file_token(suit), rank_file_token(rank)]


static func pilot_face_path(suit: String, rank: String, style: String = "") -> String:
	var st := style if style != "" else pilot_style
	return "%s%s/%s" % [DIR_PILOT, st, face_filename(suit, rank)]


static func _redraw_dir_for_pack() -> String:
	if art_pack == "redraw_v1":
		return DIR_REDRAW_V1_REJECTED
	return DIR_REDRAW_AI


static func face_path(suit: String, rank: String, adapted: bool = true) -> String:
	if art_pack == "redraw_ai" or art_pack == "redraw_v1":
		var base := _redraw_dir_for_pack()
		var redraw_name := redraw_face_filename(suit, rank)
		var p := base + redraw_name
		if FileAccess.file_exists(p):
			return p
		var alt := base + face_filename(suit, rank)
		if FileAccess.file_exists(alt):
			return alt
		return p
	if art_pack == "pilot_v2" and adapted:
		return pilot_face_path(suit, rank)
	var name := face_filename(suit, rank)
	if adapted:
		return DIR_CARDHUB_TATU + name
	return DIR_TATU_OPT + name


static func back_path(variant: int = -1) -> String:
	if art_pack == "redraw_ai" or art_pack == "redraw_v1":
		return _redraw_dir_for_pack() + "back.png"
	if art_pack == "pilot_v2":
		return "%s%s/back.png" % [DIR_PILOT, pilot_style]
	var v := back_variant if variant < 0 else variant
	var name := "back_a.png" if v == 0 else "back_b.png"
	var p := DIR_CARDHUB_TATU + name
	if ResourceLoader.exists(p) or FileAccess.file_exists(p):
		return p
	return DIR_BACKS_LEGACY + name


static func has_face(suit: String, rank: String, adapted: bool = true) -> bool:
	return FileAccess.file_exists(face_path(suit, rank, adapted))


static func get_face(suit: String, rank: String, adapted: bool = true) -> Texture2D:
	if not use_sprites:
		return null
	var key := "%s:%s:%s" % [
		art_pack,
		pilot_style if art_pack == "pilot_v2" else ("a" if adapted else "o"),
		face_filename(suit, rank),
	]
	if _face_cache.has(key):
		return _face_cache[key]
	if _missing.has(key):
		return null
	var path := face_path(suit, rank, adapted)
	if not FileAccess.file_exists(path):
		_missing[key] = true
		return null
	var tex: Texture2D = null
	if ResourceLoader.exists(path):
		tex = load(path) as Texture2D
	else:
		var img := Image.load_from_file(path)
		if img != null:
			tex = ImageTexture.create_from_image(img)
	if tex == null:
		_missing[key] = true
		return null
	_face_cache[key] = tex
	return tex


static func get_back(variant: int = -1) -> Texture2D:
	if not use_sprites:
		return null
	var key := "back:%s:%s:%d" % [art_pack, pilot_style, variant]
	if _back_cache.has(key):
		return _back_cache[key]
	var path := back_path(variant)
	if not FileAccess.file_exists(path):
		return null
	var tex: Texture2D = null
	if ResourceLoader.exists(path):
		tex = load(path) as Texture2D
	else:
		var img := Image.load_from_file(path)
		if img != null:
			tex = ImageTexture.create_from_image(img)
	if tex == null:
		return null
	_back_cache[key] = tex
	return tex


static func cache_size() -> int:
	return _face_cache.size() + _back_cache.size()


static func all_expected_filenames() -> Array[String]:
	var out: Array[String] = []
	for suit in CardSuit.ALL:
		for rank in CardRank.ALL:
			out.append(face_filename(suit, rank))
	return out


static func reference_crop_filenames() -> Array[String]:
	var out: Array[String] = []
	var suits := ["ouros", "bastos", "espadas", "copas"]
	var ranks := ["1", "2", "3", "4", "5", "6", "7", "10", "11", "12"]
	for suit in suits:
		for rank in ranks:
			out.append("%s_%s.png" % [suit, rank])
	return out


static func redraw_pilot_filenames() -> Array[String]:
	return [
		"espadas_1.png",
		"ouros_7.png",
		"copas_1.png",
		"copas_10.png",
		"espadas_11.png",
		"bastos_12.png",
		"back.png",
	]


static func pilot_expected_filenames() -> Array[String]:
	return [
		"espadas_1.png",
		"ouros_7.png",
		"copas_10.png",
		"paus_11.png",
		"espadas_12.png",
		"back.png",
	]


static func validate_deck_files(adapted: bool = true) -> Dictionary:
	var seen: Dictionary = {}
	var missing: PackedStringArray = []
	var names := all_expected_filenames()
	for n in names:
		if seen.has(n):
			return {"ok": false, "missing": missing, "duplicates": true}
		seen[n] = true
		var path := DIR_CARDHUB_TATU + n if adapted else DIR_TATU_OPT + n
		if not FileAccess.file_exists(path):
			missing.append(n)
	return {"ok": missing.is_empty(), "missing": missing, "duplicates": false}


static func validate_reference_crops() -> Dictionary:
	var missing: PackedStringArray = []
	var names := reference_crop_filenames()
	for n in names:
		if not FileAccess.file_exists(DIR_REF_CROPS + n):
			missing.append(n)
	return {"ok": missing.is_empty() and names.size() == 40, "missing": missing, "count": names.size()}


static func validate_redraw_pilots() -> Dictionary:
	var missing: PackedStringArray = []
	for n in redraw_pilot_filenames():
		if not FileAccess.file_exists(DIR_REDRAW_AI + n):
			missing.append(n)
	return {"ok": missing.is_empty(), "missing": missing}


static func validate_pilot_pack(style: String = "") -> Dictionary:
	var st := style if style != "" else pilot_style
	var missing: PackedStringArray = []
	for n in pilot_expected_filenames():
		var path := "%s%s/%s" % [DIR_PILOT, st, n]
		if not FileAccess.file_exists(path):
			missing.append("%s/%s" % [st, n])
	return {"ok": missing.is_empty(), "missing": missing}
