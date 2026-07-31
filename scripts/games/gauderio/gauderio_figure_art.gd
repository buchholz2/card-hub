class_name GauderioFigureArt
extends RefCounted

## Figuras de corpo inteiro originais (Sota / Cavalo / Rei) por estilo.
## Desenho procedural — sem assets externos.


static func draw_figure(
	canvas: CanvasItem,
	rank: String,
	suit: String,
	center: Vector2,
	size: float,
	ink: Color,
	style: int
) -> void:
	match rank:
		CardRank.SOTA:
			_draw_sota(canvas, suit, center, size, ink, style)
		CardRank.CAVALO:
			_draw_cavalo(canvas, suit, center, size, ink, style)
		CardRank.REI:
			_draw_rei(canvas, suit, center, size, ink, style)
		_:
			CardArt.draw_suit(canvas, suit, center, size * 0.5, ink)


static func _line_w(style: int, size: float) -> float:
	if style == GauderioArtStyle.Id.MODERN:
		return maxf(1.4, size * 0.045)
	if style == GauderioArtStyle.Id.TRADITIONAL:
		return maxf(1.6, size * 0.055)
	return maxf(1.5, size * 0.05)


static func _soft(ink: Color, style: int) -> Color:
	if style == GauderioArtStyle.Id.MODERN:
		return ink
	return ink.lightened(0.22)


static func _outline(ink: Color) -> Color:
	return ink.darkened(0.35)


static func _draw_head(
	canvas: CanvasItem,
	c: Vector2,
	size: float,
	fill: Color,
	line: Color,
	lw: float,
	with_face: bool
) -> void:
	canvas.draw_circle(c, size * 0.11, fill)
	canvas.draw_arc(c, size * 0.11, 0, TAU, 18, line, lw * 0.7, true)
	if with_face:
		## Olhos e nariz simples (legíveis em miniatura)
		canvas.draw_circle(c + Vector2(-size * 0.035, -size * 0.015), size * 0.012, line)
		canvas.draw_circle(c + Vector2(size * 0.035, -size * 0.015), size * 0.012, line)
		canvas.draw_line(
			c + Vector2(0, size * 0.01),
			c + Vector2(0, size * 0.04),
			line,
			lw * 0.5
		)


static func _draw_sota(
	canvas: CanvasItem,
	suit: String,
	c: Vector2,
	size: float,
	ink: Color,
	style: int
) -> void:
	var fill := ink
	var soft := _soft(ink, style)
	var line := _outline(ink)
	var lw := _line_w(style, size)
	var head := c + Vector2(0, -size * 0.3)
	## Chapéu / cabelo por estilo
	if style == GauderioArtStyle.Id.TRADITIONAL:
		var hat := PackedVector2Array([
			head + Vector2(-size * 0.18, -size * 0.02),
			head + Vector2(size * 0.18, -size * 0.02),
			head + Vector2(size * 0.12, -size * 0.18),
			head + Vector2(-size * 0.12, -size * 0.18),
		])
		canvas.draw_colored_polygon(hat, fill)
		canvas.draw_polyline(hat + PackedVector2Array([hat[0]]), line, lw * 0.8, true)
		canvas.draw_line(
			head + Vector2(-size * 0.22, -size * 0.02),
			head + Vector2(size * 0.22, -size * 0.02),
			line,
			lw
		)
	elif style == GauderioArtStyle.Id.GAUDERIO:
		## Chapéu de aba larga (sugestão cultural, sem caricatura)
		canvas.draw_line(
			head + Vector2(-size * 0.22, -size * 0.04),
			head + Vector2(size * 0.22, -size * 0.04),
			fill,
			size * 0.055
		)
		canvas.draw_circle(head + Vector2(0, -size * 0.1), size * 0.075, fill)
		canvas.draw_arc(head + Vector2(0, -size * 0.1), size * 0.075, 0, TAU, 14, line, lw * 0.6, true)
	else:
		canvas.draw_arc(head, size * 0.13, PI * 1.05, PI * 1.95, 14, fill, lw, true)

	_draw_head(canvas, head, size, soft, line, lw, style != GauderioArtStyle.Id.MODERN)

	## Torso + ombros
	var torso := PackedVector2Array([
		c + Vector2(-size * 0.14, -size * 0.16),
		c + Vector2(size * 0.14, -size * 0.16),
		c + Vector2(size * 0.2, size * 0.18),
		c + Vector2(-size * 0.2, size * 0.18),
	])
	canvas.draw_colored_polygon(torso, soft)
	canvas.draw_polyline(torso + PackedVector2Array([torso[0]]), line, lw * 0.7, true)
	if style == GauderioArtStyle.Id.TRADITIONAL:
		## Pregas da túnica
		canvas.draw_line(c + Vector2(-size * 0.05, -size * 0.12), c + Vector2(-size * 0.08, size * 0.16), line, lw * 0.45)
		canvas.draw_line(c + Vector2(size * 0.05, -size * 0.12), c + Vector2(size * 0.08, size * 0.16), line, lw * 0.45)
	elif style == GauderioArtStyle.Id.GAUDERIO:
		## Faixa / bombacha sugerida
		canvas.draw_line(c + Vector2(-size * 0.16, size * 0.02), c + Vector2(size * 0.16, size * 0.02), fill, size * 0.035)

	## Braço + naipe na mão
	canvas.draw_line(c + Vector2(size * 0.12, -size * 0.08), c + Vector2(size * 0.3, size * 0.02), fill, size * 0.05)
	canvas.draw_circle(c + Vector2(size * 0.32, size * 0.04), size * 0.04, soft)
	CardArt.draw_suit(canvas, suit, c + Vector2(size * 0.34, size * 0.1), size * 0.2, fill)

	## Pernas
	canvas.draw_line(c + Vector2(-size * 0.08, size * 0.18), c + Vector2(-size * 0.12, size * 0.42), fill, size * 0.05)
	canvas.draw_line(c + Vector2(size * 0.08, size * 0.18), c + Vector2(size * 0.12, size * 0.42), fill, size * 0.05)
	canvas.draw_line(c + Vector2(-size * 0.16, size * 0.42), c + Vector2(-size * 0.06, size * 0.42), line, lw)
	canvas.draw_line(c + Vector2(size * 0.06, size * 0.42), c + Vector2(size * 0.16, size * 0.42), line, lw)

	if style == GauderioArtStyle.Id.TRADITIONAL:
		canvas.draw_arc(c, size * 0.48, 0, TAU, 28, Color(ink.r, ink.g, ink.b, 0.22), 1.0, true)


static func _draw_cavalo(
	canvas: CanvasItem,
	suit: String,
	c: Vector2,
	size: float,
	ink: Color,
	style: int
) -> void:
	var fill := ink
	var soft := _soft(ink, style)
	var line := _outline(ink)
	var lw := _line_w(style, size)

	## Corpo do cavalo (composição vertical)
	var body := PackedVector2Array([
		c + Vector2(-size * 0.3, size * 0.06),
		c + Vector2(size * 0.2, 0),
		c + Vector2(size * 0.16, size * 0.26),
		c + Vector2(-size * 0.34, size * 0.3),
	])
	canvas.draw_colored_polygon(body, soft)
	canvas.draw_polyline(body + PackedVector2Array([body[0]]), line, lw * 0.7, true)

	## Pescoço / cabeça
	var neck := PackedVector2Array([
		c + Vector2(size * 0.02, size * 0.02),
		c + Vector2(size * 0.26, -size * 0.24),
		c + Vector2(size * 0.38, -size * 0.14),
		c + Vector2(size * 0.16, size * 0.08),
	])
	canvas.draw_colored_polygon(neck, fill)
	canvas.draw_polyline(neck + PackedVector2Array([neck[0]]), line, lw * 0.6, true)
	canvas.draw_circle(c + Vector2(size * 0.3, -size * 0.18), size * 0.03, line)
	## Crina
	if style != GauderioArtStyle.Id.MODERN:
		canvas.draw_line(
			c + Vector2(size * 0.08, -size * 0.02),
			c + Vector2(size * 0.2, -size * 0.28),
			line,
			lw * 0.7
		)

	## Pernas
	for xoff in [-0.24, -0.1, 0.04, 0.14]:
		canvas.draw_line(
			c + Vector2(size * xoff, size * 0.26),
			c + Vector2(size * (xoff - 0.02), size * 0.44),
			fill,
			size * 0.032
		)

	## Cavaleiro
	var rider_head := c + Vector2(-size * 0.06, -size * 0.14)
	_draw_head(canvas, rider_head, size * 0.9, soft, line, lw, style == GauderioArtStyle.Id.TRADITIONAL)
	var rider := PackedVector2Array([
		c + Vector2(-size * 0.16, -size * 0.04),
		c + Vector2(size * 0.08, -size * 0.04),
		c + Vector2(size * 0.06, size * 0.14),
		c + Vector2(-size * 0.18, size * 0.14),
	])
	canvas.draw_colored_polygon(rider, fill)
	if style == GauderioArtStyle.Id.GAUDERIO:
		canvas.draw_line(
			rider_head + Vector2(-size * 0.14, -size * 0.02),
			rider_head + Vector2(size * 0.1, -size * 0.02),
			fill,
			size * 0.04
		)
	elif style == GauderioArtStyle.Id.TRADITIONAL:
		## Capa
		canvas.draw_line(c + Vector2(-size * 0.14, 0), c + Vector2(-size * 0.26, size * 0.18), line, lw * 0.8)

	CardArt.draw_suit(canvas, suit, c + Vector2(-size * 0.28, -size * 0.28), size * 0.15, fill)


static func _draw_rei(
	canvas: CanvasItem,
	suit: String,
	c: Vector2,
	size: float,
	ink: Color,
	style: int
) -> void:
	var fill := ink
	var soft := _soft(ink, style)
	var line := _outline(ink)
	var lw := _line_w(style, size)

	## Coroa
	var crown := PackedVector2Array([
		c + Vector2(-size * 0.18, -size * 0.26),
		c + Vector2(-size * 0.18, -size * 0.36),
		c + Vector2(-size * 0.08, -size * 0.3),
		c + Vector2(0, -size * 0.46),
		c + Vector2(size * 0.08, -size * 0.3),
		c + Vector2(size * 0.18, -size * 0.36),
		c + Vector2(size * 0.18, -size * 0.26),
	])
	canvas.draw_colored_polygon(crown, fill)
	canvas.draw_polyline(crown + PackedVector2Array([crown[0]]), line, lw * 0.7, true)
	if style == GauderioArtStyle.Id.TRADITIONAL:
		canvas.draw_circle(c + Vector2(0, -size * 0.42), size * 0.025, soft)

	_draw_head(canvas, c + Vector2(0, -size * 0.16), size, soft, line, lw, style != GauderioArtStyle.Id.MODERN)

	## Manto frontal
	var robe := PackedVector2Array([
		c + Vector2(-size * 0.2, -size * 0.02),
		c + Vector2(size * 0.2, -size * 0.02),
		c + Vector2(size * 0.28, size * 0.4),
		c + Vector2(-size * 0.28, size * 0.4),
	])
	canvas.draw_colored_polygon(robe, soft)
	canvas.draw_polyline(robe + PackedVector2Array([robe[0]]), line, lw * 0.7, true)
	if style == GauderioArtStyle.Id.TRADITIONAL:
		canvas.draw_line(c + Vector2(0, 0), c + Vector2(0, size * 0.38), line, lw * 0.5)
		canvas.draw_line(c + Vector2(-size * 0.1, size * 0.08), c + Vector2(-size * 0.14, size * 0.36), line, lw * 0.4)
		canvas.draw_line(c + Vector2(size * 0.1, size * 0.08), c + Vector2(size * 0.14, size * 0.36), line, lw * 0.4)
	if style != GauderioArtStyle.Id.MODERN:
		canvas.draw_line(
			c + Vector2(-size * 0.18, size * 0.1),
			c + Vector2(size * 0.18, size * 0.1),
			fill,
			size * 0.04
		)
	if style == GauderioArtStyle.Id.GAUDERIO:
		## Ornamento geométrico no peito
		var mid := c + Vector2(0, size * 0.18)
		canvas.draw_line(mid + Vector2(-size * 0.08, 0), mid + Vector2(size * 0.08, 0), line, lw * 0.6)
		canvas.draw_line(mid + Vector2(0, -size * 0.08), mid + Vector2(0, size * 0.08), line, lw * 0.6)

	## Cetro + naipe
	canvas.draw_line(c + Vector2(size * 0.16, 0), c + Vector2(size * 0.28, -size * 0.28), fill, size * 0.04)
	CardArt.draw_suit(canvas, suit, c + Vector2(size * 0.3, -size * 0.34), size * 0.15, fill)
