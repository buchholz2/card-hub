class_name GauderioCardTextures
extends RefCounted

## Cache de texturas do baralho Gaudério (CardHub adaptado).
## Procedural permanece como fallback se o arquivo faltar.

const DIR_CARDHUB := "res://assets/cards/gauderio/cardhub/"
const DIR_TATU_OPT := "res://assets/cards/gauderio/tatu_opt/"
const DIR_BACKS := "res://assets/cards/gauderio/backs/"

## Preferência: adaptação CardHub; se ausente, tatu_opt; senão null → procedural.
static var use_sprites: bool = true
## 0 = back_a, 1 = back_b
static var back_variant: int = 0

static var _face_cache: Dictionary = {} ## key String -> Texture2D
static var _back_cache: Dictionary = {}
static var _missing: Dictionary = {}


static func clear_cache() -> void:
	_face_cache.clear()
	_back_cache.clear()
	_missing.clear()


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


static func face_path(suit: String, rank: String, adapted: bool = true) -> String:
	var name := face_filename(suit, rank)
	if adapted:
		return DIR_CARDHUB + name
	return DIR_TATU_OPT + name


static func back_path(variant: int = -1) -> String:
	var v := back_variant if variant < 0 else variant
	var name := "back_a.png" if v == 0 else "back_b.png"
	var p := DIR_CARDHUB + name
	if ResourceLoader.exists(p):
		return p
	return DIR_BACKS + name


static func has_face(suit: String, rank: String, adapted: bool = true) -> bool:
	return ResourceLoader.exists(face_path(suit, rank, adapted))


static func get_face(suit: String, rank: String, adapted: bool = true) -> Texture2D:
	if not use_sprites:
		return null
	var key := ("a:" if adapted else "o:") + face_filename(suit, rank)
	if _face_cache.has(key):
		return _face_cache[key]
	if _missing.has(key):
		return null
	var path := face_path(suit, rank, adapted)
	if not ResourceLoader.exists(path):
		## Tenta o outro conjunto antes de desistir
		if adapted:
			path = face_path(suit, rank, false)
			if not ResourceLoader.exists(path):
				_missing[key] = true
				return null
		else:
			_missing[key] = true
			return null
	var tex: Texture2D = load(path) as Texture2D
	if tex == null:
		_missing[key] = true
		return null
	_face_cache[key] = tex
	return tex


static func get_back(variant: int = -1) -> Texture2D:
	if not use_sprites:
		return null
	var v := back_variant if variant < 0 else variant
	var key := "back_%d" % v
	if _back_cache.has(key):
		return _back_cache[key]
	var path := back_path(v)
	if not ResourceLoader.exists(path):
		return null
	var tex: Texture2D = load(path) as Texture2D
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


static func validate_deck_files(adapted: bool = true) -> Dictionary:
	## Retorna {ok, missing: PackedStringArray, duplicates: bool}
	var seen: Dictionary = {}
	var missing: PackedStringArray = []
	var names := all_expected_filenames()
	for n in names:
		if seen.has(n):
			return {"ok": false, "missing": missing, "duplicates": true}
		seen[n] = true
		var path := DIR_CARDHUB + n if adapted else DIR_TATU_OPT + n
		if not FileAccess.file_exists(path):
			missing.append(n)
	return {"ok": missing.is_empty(), "missing": missing, "duplicates": false}
