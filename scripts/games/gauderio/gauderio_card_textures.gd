class_name GauderioCardTextures
extends RefCounted

## Cache de texturas do Truco Gaudério.
## Pacote principal: pilot_v2 (arte original CardHub).
## Tatú permanece só como fallback/comparação — NÃO é o visual padrão.

const DIR_PILOT := "res://assets/cards/gauderio/pilot_v2/"
const DIR_CARDHUB_TATU := "res://assets/cards/gauderio/cardhub/"
const DIR_TATU_OPT := "res://assets/cards/gauderio/tatu_opt/"
const DIR_BACKS_LEGACY := "res://assets/cards/gauderio/backs/"

## Compat aliases (testes / docs antigos)
const DIR_CARDHUB := DIR_CARDHUB_TATU

## Usar sprites quando existirem (senão procedural).
static var use_sprites: bool = true
## Pacote ativo: "pilot_v2" | "tatu" (legado)
static var art_pack: String = "pilot_v2"
## Estilo piloto A/B/C — padrão B (Gaudério premium)
static var pilot_style: String = "b"
## Verso: 0=estilo atual, 1=alternativo (só legado tatu)
static var back_variant: int = 0

static var _face_cache: Dictionary = {}
static var _back_cache: Dictionary = {}
static var _missing: Dictionary = {}


static func clear_cache() -> void:
	_face_cache.clear()
	_back_cache.clear()
	_missing.clear()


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


static func face_filename(suit: String, rank: String) -> String:
	return "%s_%s.png" % [suit, rank_file_token(rank)]


static func pilot_face_path(suit: String, rank: String, style: String = "") -> String:
	var st := style if style != "" else pilot_style
	return "%s%s/%s" % [DIR_PILOT, st, face_filename(suit, rank)]


static func face_path(suit: String, rank: String, adapted: bool = true) -> String:
	## adapted=true → CardHub (piloto ou tatu adaptado); false → tatu_opt original
	if art_pack == "pilot_v2" and adapted:
		return pilot_face_path(suit, rank)
	var name := face_filename(suit, rank)
	if adapted:
		return DIR_CARDHUB_TATU + name
	return DIR_TATU_OPT + name


static func back_path(variant: int = -1) -> String:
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
	var key := "%s:%s:%s" % [art_pack, pilot_style if art_pack == "pilot_v2" else ("a" if adapted else "o"), face_filename(suit, rank)]
	if _face_cache.has(key):
		return _face_cache[key]
	if _missing.has(key):
		return null
	var path := face_path(suit, rank, adapted)
	if not FileAccess.file_exists(path):
		## Piloto incompleto (só 5 faces): fallback procedural
		_missing[key] = true
		return null
	## Prefer load via ResourceLoader após import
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
	## Valida pacote Tatú legado (40 cartas) — usado por testes de assets Tatú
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


static func validate_pilot_pack(style: String = "") -> Dictionary:
	var st := style if style != "" else pilot_style
	var missing: PackedStringArray = []
	for n in pilot_expected_filenames():
		var path := "%s%s/%s" % [DIR_PILOT, st, n]
		if not FileAccess.file_exists(path):
			missing.append("%s/%s" % [st, n])
	return {"ok": missing.is_empty(), "missing": missing}
