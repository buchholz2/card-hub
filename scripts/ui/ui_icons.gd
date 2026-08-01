class_name UiIcons
extends RefCounted

## Ícones vetoriais simples (imagem procedural) — sem emojis.

enum Id {
	PLAY,
	SETTINGS,
	HOW_TO,
	CREDITS,
	BACK,
	SOUND,
	MUSIC,
	VIBRATION,
	PAUSE,
	RESTART,
	QUIT,
	ACCEPT,
	FLEE,
	TRUCO,
	RETRUCO,
	VALE4,
}

static var _cache: Dictionary = {}


static func texture(id: Id, size: int = 28, color: Color = Color(0.96, 0.94, 0.9)) -> Texture2D:
	var key := "%d_%d_%s" % [int(id), size, color.to_html()]
	if _cache.has(key):
		return _cache[key]
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	_draw_icon(img, id, color)
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex


static func clear_cache() -> void:
	_cache.clear()


static func _draw_icon(img: Image, id: Id, color: Color) -> void:
	var s := img.get_width()
	match id:
		Id.PLAY:
			_triangle(img, Vector2(s * 0.32, s * 0.22), Vector2(s * 0.32, s * 0.78), Vector2(s * 0.78, s * 0.5), color)
		Id.SETTINGS:
			_ring(img, s * 0.5, s * 0.5, s * 0.32, s * 0.12, color)
			_fill_rect(img, int(s * 0.42), int(s * 0.18), int(s * 0.16), int(s * 0.64), color)
		Id.HOW_TO:
			_ring(img, s * 0.5, s * 0.5, s * 0.34, s * 0.1, color)
			_fill_rect(img, int(s * 0.46), int(s * 0.28), int(s * 0.08), int(s * 0.28), color)
			_fill_rect(img, int(s * 0.46), int(s * 0.64), int(s * 0.08), int(s * 0.1), color)
		Id.CREDITS:
			_fill_rect(img, int(s * 0.28), int(s * 0.22), int(s * 0.44), int(s * 0.56), color)
			_fill_rect(img, int(s * 0.34), int(s * 0.3), int(s * 0.32), int(s * 0.06), Color(0, 0, 0, 0.35))
			_fill_rect(img, int(s * 0.34), int(s * 0.42), int(s * 0.32), int(s * 0.06), Color(0, 0, 0, 0.35))
		Id.BACK:
			_triangle(img, Vector2(s * 0.62, s * 0.22), Vector2(s * 0.62, s * 0.78), Vector2(s * 0.28, s * 0.5), color)
		Id.SOUND:
			_fill_rect(img, int(s * 0.22), int(s * 0.38), int(s * 0.22), int(s * 0.24), color)
			_triangle(img, Vector2(s * 0.4, s * 0.28), Vector2(s * 0.4, s * 0.72), Vector2(s * 0.62, s * 0.5), color)
			_ring(img, s * 0.7, s * 0.5, s * 0.16, s * 0.05, color)
		Id.MUSIC:
			_fill_rect(img, int(s * 0.3), int(s * 0.22), int(s * 0.1), int(s * 0.48), color)
			_fill_rect(img, int(s * 0.3), int(s * 0.22), int(s * 0.34), int(s * 0.08), color)
			_fill_rect(img, int(s * 0.54), int(s * 0.3), int(s * 0.1), int(s * 0.4), color)
			_ring(img, s * 0.28, s * 0.72, s * 0.12, s * 0.08, color)
			_ring(img, s * 0.52, s * 0.72, s * 0.12, s * 0.08, color)
		Id.VIBRATION:
			_fill_rect(img, int(s * 0.38), int(s * 0.22), int(s * 0.24), int(s * 0.56), color)
			_fill_rect(img, int(s * 0.22), int(s * 0.34), int(s * 0.08), int(s * 0.32), color)
			_fill_rect(img, int(s * 0.7), int(s * 0.34), int(s * 0.08), int(s * 0.32), color)
		Id.PAUSE:
			_fill_rect(img, int(s * 0.3), int(s * 0.24), int(s * 0.14), int(s * 0.52), color)
			_fill_rect(img, int(s * 0.56), int(s * 0.24), int(s * 0.14), int(s * 0.52), color)
		Id.RESTART:
			_ring(img, s * 0.5, s * 0.5, s * 0.3, s * 0.1, color)
			_triangle(img, Vector2(s * 0.62, s * 0.18), Vector2(s * 0.78, s * 0.38), Vector2(s * 0.52, s * 0.36), color)
		Id.QUIT:
			_fill_rect(img, int(s * 0.28), int(s * 0.28), int(s * 0.44), int(s * 0.44), color)
			_fill_rect(img, int(s * 0.46), int(s * 0.18), int(s * 0.08), int(s * 0.32), Color(0, 0, 0, 0.4))
		Id.ACCEPT:
			_thick_line(img, Vector2(s * 0.22, s * 0.52), Vector2(s * 0.42, s * 0.72), color)
			_thick_line(img, Vector2(s * 0.42, s * 0.72), Vector2(s * 0.78, s * 0.28), color)
		Id.FLEE:
			_thick_line(img, Vector2(s * 0.28, s * 0.28), Vector2(s * 0.72, s * 0.72), color)
			_thick_line(img, Vector2(s * 0.72, s * 0.28), Vector2(s * 0.28, s * 0.72), color)
		Id.TRUCO, Id.RETRUCO, Id.VALE4:
			_fill_rect(img, int(s * 0.22), int(s * 0.22), int(s * 0.56), int(s * 0.56), color)
			_fill_rect(img, int(s * 0.34), int(s * 0.34), int(s * 0.32), int(s * 0.32), Color(0.42, 0.12, 0.14, 1))


static func _fill_rect(img: Image, x: int, y: int, w: int, h: int, color: Color) -> void:
	for yy in range(maxi(0, y), mini(img.get_height(), y + h)):
		for xx in range(maxi(0, x), mini(img.get_width(), x + w)):
			img.set_pixel(xx, yy, color)


static func _ring(img: Image, cx: float, cy: float, radius: float, thickness: float, color: Color) -> void:
	var r2 := radius * radius
	var ri := maxf(0.0, radius - thickness)
	var ri2 := ri * ri
	for y in img.get_height():
		for x in img.get_width():
			var dx := float(x) + 0.5 - cx
			var dy := float(y) + 0.5 - cy
			var d2 := dx * dx + dy * dy
			if d2 <= r2 and d2 >= ri2:
				img.set_pixel(x, y, color)


static func _triangle(img: Image, a: Vector2, b: Vector2, c: Vector2, color: Color) -> void:
	var min_x := int(floor(minf(a.x, minf(b.x, c.x))))
	var max_x := int(ceil(maxf(a.x, maxf(b.x, c.x))))
	var min_y := int(floor(minf(a.y, minf(b.y, c.y))))
	var max_y := int(ceil(maxf(a.y, maxf(b.y, c.y))))
	for y in range(maxi(0, min_y), mini(img.get_height(), max_y + 1)):
		for x in range(maxi(0, min_x), mini(img.get_width(), max_x + 1)):
			var p := Vector2(x + 0.5, y + 0.5)
			if _point_in_tri(p, a, b, c):
				img.set_pixel(x, y, color)


static func _point_in_tri(p: Vector2, a: Vector2, b: Vector2, c: Vector2) -> bool:
	var v0 := c - a
	var v1 := b - a
	var v2 := p - a
	var dot00 := v0.dot(v0)
	var dot01 := v0.dot(v1)
	var dot02 := v0.dot(v2)
	var dot11 := v1.dot(v1)
	var dot12 := v1.dot(v2)
	var inv := 1.0 / (dot00 * dot11 - dot01 * dot01)
	var u := (dot11 * dot02 - dot01 * dot12) * inv
	var v := (dot00 * dot12 - dot01 * dot02) * inv
	return u >= 0.0 and v >= 0.0 and (u + v) < 1.0


static func _thick_line(img: Image, a: Vector2, b: Vector2, color: Color) -> void:
	var steps := int(a.distance_to(b)) + 2
	for i in steps + 1:
		var t := float(i) / float(steps)
		var p := a.lerp(b, t)
		for oy in range(-1, 2):
			for ox in range(-1, 2):
				var x := int(p.x) + ox
				var y := int(p.y) + oy
				if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
					img.set_pixel(x, y, color)
