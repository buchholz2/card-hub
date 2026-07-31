class_name CardArt
extends RefCounted

## Desenho geométrico original dos naipes e figuras (Sota/Cavalo/Rei).
## Minimalista, alto contraste — não depende de assets externos.


static func draw_suit(canvas: CanvasItem, suit: String, center: Vector2, size: float, color: Color) -> void:
	match suit:
		CardSuit.OUROS:
			_draw_ouros(canvas, center, size, color)
		CardSuit.COPAS:
			_draw_copas(canvas, center, size, color)
		CardSuit.ESPADAS:
			_draw_espadas(canvas, center, size, color)
		CardSuit.PAUS:
			_draw_paus(canvas, center, size, color)
		_:
			canvas.draw_circle(center, size * 0.35, color)


static func draw_face_figure(
	canvas: CanvasItem,
	rank: String,
	center: Vector2,
	size: float,
	color: Color
) -> void:
	match rank:
		CardRank.SOTA:
			_draw_sota(canvas, center, size, color)
		CardRank.CAVALO:
			_draw_cavalo(canvas, center, size, color)
		CardRank.REI:
			_draw_rei(canvas, center, size, color)
		_:
			draw_suit(canvas, CardSuit.OUROS, center, size, color)


static func is_face_rank(rank: String) -> bool:
	return rank == CardRank.SOTA or rank == CardRank.CAVALO or rank == CardRank.REI


static func draw_card_back(canvas: CanvasItem, rect: Rect2) -> void:
	var inset := rect.grow(-6.0)
	var gold := CardHubTheme.AGED_GOLD
	var gold_dim := CardHubTheme.AGED_GOLD_DIM
	var cream := CardHubTheme.PAPER_CREAM

	# Moldura interna
	canvas.draw_rect(inset, Color(gold.r, gold.g, gold.b, 0.22), false, 1.5)
	var inner := inset.grow(-5.0)
	canvas.draw_rect(inner, Color(gold_dim.r, gold_dim.g, gold_dim.b, 0.35), false, 1.0)

	# Grade geométrica diagonal
	var step := 10.0
	var x0 := inner.position.x
	var y0 := inner.position.y
	var y1 := inner.end.y
	var line_col := Color(gold.r, gold.g, gold.b, 0.18)
	var d := -inner.size.y
	while d < inner.size.x + inner.size.y:
		var a := Vector2(x0 + d, y0)
		var b := Vector2(x0 + d + inner.size.y, y1)
		_clip_line_draw(canvas, a, b, inner, line_col)
		d += step

	# Losango central
	var c := rect.get_center()
	var diamond := PackedVector2Array([
		c + Vector2(0, -18),
		c + Vector2(14, 0),
		c + Vector2(0, 18),
		c + Vector2(-14, 0),
	])
	canvas.draw_colored_polygon(diamond, Color(CardHubTheme.LEATHER_DARK.r, CardHubTheme.LEATHER_DARK.g, CardHubTheme.LEATHER_DARK.b, 0.85))
	canvas.draw_polyline(diamond + PackedVector2Array([diamond[0]]), gold, 1.5, true)

	# Marca CH
	var font := ThemeDB.fallback_font
	var fs := 16
	var tw := font.get_string_size("CH", HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
	canvas.draw_string(font, c - tw * 0.5 + Vector2(0, fs * 0.35), "CH", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, cream)


static func _draw_ouros(canvas: CanvasItem, c: Vector2, size: float, color: Color) -> void:
	# Losango / ouro geométrico
	var h := size * 0.55
	var w := size * 0.42
	var pts := PackedVector2Array([
		c + Vector2(0, -h),
		c + Vector2(w, 0),
		c + Vector2(0, h),
		c + Vector2(-w, 0),
	])
	canvas.draw_colored_polygon(pts, color)
	var inner := PackedVector2Array([
		c + Vector2(0, -h * 0.45),
		c + Vector2(w * 0.4, 0),
		c + Vector2(0, h * 0.45),
		c + Vector2(-w * 0.4, 0),
	])
	canvas.draw_colored_polygon(inner, color.lightened(0.25))


static func _draw_copas(canvas: CanvasItem, c: Vector2, size: float, color: Color) -> void:
	# Coração geométrico (dois círculos + triângulo)
	var r := size * 0.22
	var top := c + Vector2(0, -size * 0.08)
	canvas.draw_circle(top + Vector2(-r * 0.85, -r * 0.2), r, color)
	canvas.draw_circle(top + Vector2(r * 0.85, -r * 0.2), r, color)
	var tip := PackedVector2Array([
		top + Vector2(-r * 1.7, r * 0.15),
		top + Vector2(r * 1.7, r * 0.15),
		c + Vector2(0, size * 0.48),
	])
	canvas.draw_colored_polygon(tip, color)


static func _draw_espadas(canvas: CanvasItem, c: Vector2, size: float, color: Color) -> void:
	# Lança / espada: folha + haste
	var blade := PackedVector2Array([
		c + Vector2(0, -size * 0.5),
		c + Vector2(size * 0.28, size * 0.05),
		c + Vector2(0, size * 0.18),
		c + Vector2(-size * 0.28, size * 0.05),
	])
	canvas.draw_colored_polygon(blade, color)
	canvas.draw_line(c + Vector2(0, size * 0.12), c + Vector2(0, size * 0.48), color, size * 0.08)
	canvas.draw_line(c + Vector2(-size * 0.18, size * 0.28), c + Vector2(size * 0.18, size * 0.28), color, size * 0.07)


static func _draw_paus(canvas: CanvasItem, c: Vector2, size: float, color: Color) -> void:
	# Três clubes + haste
	var r := size * 0.18
	canvas.draw_circle(c + Vector2(0, -r * 1.1), r, color)
	canvas.draw_circle(c + Vector2(-r * 1.05, r * 0.2), r, color)
	canvas.draw_circle(c + Vector2(r * 1.05, r * 0.2), r, color)
	canvas.draw_circle(c, r * 0.55, color)
	canvas.draw_line(c + Vector2(0, r * 0.4), c + Vector2(0, size * 0.48), color, size * 0.09)


static func _draw_sota(canvas: CanvasItem, c: Vector2, size: float, color: Color) -> void:
	# Cabeça + ombros geométricos (pajem)
	var head_r := size * 0.18
	canvas.draw_circle(c + Vector2(0, -size * 0.22), head_r, color)
	# Chapéu trapezoidal
	var hat := PackedVector2Array([
		c + Vector2(-head_r * 1.2, -size * 0.28),
		c + Vector2(head_r * 1.2, -size * 0.28),
		c + Vector2(head_r * 0.7, -size * 0.48),
		c + Vector2(-head_r * 0.7, -size * 0.48),
	])
	canvas.draw_colored_polygon(hat, color)
	# Ombros
	var body := PackedVector2Array([
		c + Vector2(-size * 0.38, size * 0.42),
		c + Vector2(size * 0.38, size * 0.42),
		c + Vector2(size * 0.22, -size * 0.02),
		c + Vector2(-size * 0.22, -size * 0.02),
	])
	canvas.draw_colored_polygon(body, color)


static func _draw_cavalo(canvas: CanvasItem, c: Vector2, size: float, color: Color) -> void:
	# Perfil geométrico de cavalo
	var neck := PackedVector2Array([
		c + Vector2(-size * 0.05, size * 0.4),
		c + Vector2(size * 0.12, size * 0.4),
		c + Vector2(size * 0.08, -size * 0.05),
		c + Vector2(-size * 0.12, size * 0.05),
	])
	canvas.draw_colored_polygon(neck, color)
	var head := PackedVector2Array([
		c + Vector2(-size * 0.12, size * 0.05),
		c + Vector2(size * 0.08, -size * 0.05),
		c + Vector2(size * 0.42, -size * 0.18),
		c + Vector2(size * 0.48, -size * 0.02),
		c + Vector2(size * 0.18, size * 0.12),
	])
	canvas.draw_colored_polygon(head, color)
	# Orelha
	var ear := PackedVector2Array([
		c + Vector2(size * 0.02, -size * 0.08),
		c + Vector2(size * 0.12, -size * 0.38),
		c + Vector2(size * 0.18, -size * 0.12),
	])
	canvas.draw_colored_polygon(ear, color)
	# Olho
	canvas.draw_circle(c + Vector2(size * 0.28, -size * 0.08), size * 0.04, color.darkened(0.35))


static func _draw_rei(canvas: CanvasItem, c: Vector2, size: float, color: Color) -> void:
	# Coroa + busto
	var crown := PackedVector2Array([
		c + Vector2(-size * 0.32, -size * 0.12),
		c + Vector2(-size * 0.32, -size * 0.28),
		c + Vector2(-size * 0.16, -size * 0.18),
		c + Vector2(0, -size * 0.42),
		c + Vector2(size * 0.16, -size * 0.18),
		c + Vector2(size * 0.32, -size * 0.28),
		c + Vector2(size * 0.32, -size * 0.12),
	])
	canvas.draw_colored_polygon(crown, color)
	canvas.draw_circle(c + Vector2(0, -size * 0.02), size * 0.16, color)
	var body := PackedVector2Array([
		c + Vector2(-size * 0.4, size * 0.45),
		c + Vector2(size * 0.4, size * 0.45),
		c + Vector2(size * 0.24, size * 0.12),
		c + Vector2(-size * 0.24, size * 0.12),
	])
	canvas.draw_colored_polygon(body, color)


static func _clip_line_draw(
	canvas: CanvasItem,
	a: Vector2,
	b: Vector2,
	bounds: Rect2,
	color: Color
) -> void:
	# Desenha apenas o segmento visível aproximado dentro do retângulo
	var pts: Array[Vector2] = []
	var steps := 8
	for i in range(steps + 1):
		var p: Vector2 = a.lerp(b, float(i) / float(steps))
		if bounds.has_point(p):
			pts.append(p)
	if pts.size() >= 2:
		canvas.draw_line(pts[0], pts[pts.size() - 1], color, 1.0)
