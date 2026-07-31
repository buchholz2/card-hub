class_name GauderioCardArt
extends RefCounted

## Desenho de carta Gaudério por estilo A/B/C — arte original CardHub.


static func face_paper(style: int) -> Color:
	if CardHubTheme.is_high_contrast():
		return Color("FFFFFF")
	match style:
		GauderioArtStyle.Id.TRADITIONAL:
			return Color("F4EBDA") ## marfim
		GauderioArtStyle.Id.GAUDERIO:
			return Color("F0E2CC") ## creme
		_:
			return Color("FFFCFA") ## claro moderno


static func ink_for(suit: String, style: int) -> Color:
	var base := CardHubTheme.suit_color(suit)
	if CardHubTheme.is_high_contrast():
		match suit:
			CardSuit.OUROS:
				return Color("C47A00")
			CardSuit.COPAS:
				return Color("D00000")
			CardSuit.ESPADAS:
				return Color("101010")
			CardSuit.PAUS:
				return Color("0A6B2A")
			_:
				return Color.BLACK
	if style == GauderioArtStyle.Id.TRADITIONAL:
		## Paleta tradicional mais saturada
		return base.darkened(0.05)
	if style == GauderioArtStyle.Id.GAUDERIO:
		return base.lerp(CardHubTheme.BORDO, 0.08)
	return base


static func draw_face(
	canvas: CanvasItem,
	data: CardData,
	rect: Rect2,
	style: int
) -> void:
	if data == null:
		return
	var ink := ink_for(data.suit, style)
	_draw_frame(canvas, rect, ink, style)
	var center := rect.get_center()
	var size := minf(rect.size.x, rect.size.y)
	if GauderioStrength.is_manilha(data):
		draw_manilha_glow(canvas, rect, style)
	if CardArt.is_face_rank(data.rank):
		GauderioFigureArt.draw_figure(canvas, data.rank, data.suit, center, size * 0.82, ink, style)
		## Nome complementar pequeno
		_draw_rank_caption(canvas, data.rank, center + Vector2(0, size * 0.42), ink, style)
	else:
		_draw_pip_field(canvas, data, center, size * 0.7, ink, style)


static func draw_back(canvas: CanvasItem, rect: Rect2, style: int) -> void:
	match style:
		GauderioArtStyle.Id.TRADITIONAL:
			_back_traditional(canvas, rect)
		GauderioArtStyle.Id.GAUDERIO:
			_back_gauderio(canvas, rect)
		_:
			_back_modern(canvas, rect)


static func draw_manilha_glow(canvas: CanvasItem, rect: Rect2, style: int = GauderioArtStyle.Id.GAUDERIO) -> void:
	var gold := Color.WHITE if CardHubTheme.is_high_contrast() else CardHubTheme.AGED_GOLD
	var a := 0.14 if style == GauderioArtStyle.Id.MODERN else 0.1
	canvas.draw_rect(rect.grow(-1.0), Color(gold.r, gold.g, gold.b, a + 0.2), false, 2.5)
	canvas.draw_circle(rect.get_center(), minf(rect.size.x, rect.size.y) * 0.4, Color(gold.r, gold.g, gold.b, a))


static func draw_corner_suit(
	canvas: CanvasItem,
	suit: String,
	center: Vector2,
	size: float,
	style: int
) -> void:
	var ink := ink_for(suit, style)
	if style == GauderioArtStyle.Id.MODERN:
		CardArt.draw_suit(canvas, suit, center, size, ink)
	else:
		canvas.draw_circle(center, size * 0.48, Color(ink.r, ink.g, ink.b, 0.1))
		CardArt.draw_suit(canvas, suit, center, size, ink)


static func _draw_frame(canvas: CanvasItem, rect: Rect2, ink: Color, style: int) -> void:
	var gold := Color.BLACK if CardHubTheme.is_high_contrast() else CardHubTheme.AGED_GOLD
	match style:
		GauderioArtStyle.Id.TRADITIONAL:
			var inset := rect.grow(-2.5)
			canvas.draw_rect(inset, Color(gold.r, gold.g, gold.b, 0.75), false, 2.0)
			var inner := inset.grow(-3.0)
			canvas.draw_rect(inner, Color(ink.r, ink.g, ink.b, 0.2), false, 1.0)
			## Cantoneiras ornamentais
			for corner in [inner.position, Vector2(inner.end.x, inner.position.y), Vector2(inner.position.x, inner.end.y), inner.end]:
				canvas.draw_circle(corner, 2.5, gold)
				canvas.draw_arc(corner, 5.0, 0, TAU, 10, Color(gold.r, gold.g, gold.b, 0.45), 1.0, true)
		GauderioArtStyle.Id.GAUDERIO:
			var inset := rect.grow(-3.0)
			canvas.draw_rect(inset, Color(CardHubTheme.LEATHER.r, CardHubTheme.LEATHER.g, CardHubTheme.LEATHER.b, 0.55), false, 2.2)
			var inner := inset.grow(-4.0)
			canvas.draw_rect(inner, Color(gold.r, gold.g, gold.b, 0.55), false, 1.2)
			## Geometria regional discreta
			var mid := rect.get_center()
			for ang in [0.0, PI * 0.5, PI, PI * 1.5]:
				var p := mid + Vector2(cos(ang), sin(ang)) * minf(rect.size.x, rect.size.y) * 0.42
				canvas.draw_circle(p, 1.6, gold)
		_:
			canvas.draw_rect(rect.grow(-2.0), Color(ink.r, ink.g, ink.b, 0.55), false, 1.5)


static func _draw_pip_field(
	canvas: CanvasItem,
	data: CardData,
	center: Vector2,
	size: float,
	ink: Color,
	style: int
) -> void:
	if style == GauderioArtStyle.Id.MODERN:
		CardArt.draw_suit(canvas, data.suit, center, size * 0.75, ink)
		return
	## Naipe central detalhado + anel
	canvas.draw_circle(center, size * 0.42, Color(ink.r, ink.g, ink.b, 0.08))
	CardArt.draw_suit(canvas, data.suit, center, size * 0.7, ink)
	if style == GauderioArtStyle.Id.TRADITIONAL:
		canvas.draw_arc(center, size * 0.48, 0, TAU, 28, Color(ink.r, ink.g, ink.b, 0.35), 1.2, true)


static func _draw_rank_caption(
	canvas: CanvasItem,
	rank: String,
	pos: Vector2,
	ink: Color,
	style: int
) -> void:
	if style == GauderioArtStyle.Id.MODERN and not CardHubTheme.is_high_contrast():
		return ## moderno prioriza número nos cantos
	var font := ThemeDB.fallback_font
	var label := GauderioLabels.full_name(rank)
	var fs := 9 if style == GauderioArtStyle.Id.MODERN else 10
	var tw := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
	canvas.draw_string(font, pos - tw * 0.5 + Vector2(0, fs * 0.35), label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ink)


static func _back_traditional(canvas: CanvasItem, rect: Rect2) -> void:
	var inset := rect.grow(-5.0)
	var gold := CardHubTheme.AGED_GOLD
	canvas.draw_rect(inset, Color(gold.r, gold.g, gold.b, 0.3), false, 1.5)
	## Padrão losango simétrico (sem orientação)
	var step := 11.0
	var line := Color(gold.r, gold.g, gold.b, 0.22)
	var x0 := inset.position.x
	var y0 := inset.position.y
	var d := -inset.size.y
	while d < inset.size.x + inset.size.y:
		canvas.draw_line(Vector2(x0 + d, y0), Vector2(x0 + d + inset.size.y, inset.end.y), line, 1.0)
		d += step
	d = -inset.size.y
	while d < inset.size.x + inset.size.y:
		canvas.draw_line(Vector2(x0 + d, inset.end.y), Vector2(x0 + d + inset.size.y, y0), line, 1.0)
		d += step
	_back_center_mark(canvas, rect, gold)


static func _back_gauderio(canvas: CanvasItem, rect: Rect2) -> void:
	CardArt.draw_card_back(canvas, rect)
	var mid := rect.get_center()
	var gold := CardHubTheme.AGED_GOLD
	canvas.draw_line(mid + Vector2(-20, 26), mid + Vector2(20, 26), Color(gold.r, gold.g, gold.b, 0.55), 1.5)
	canvas.draw_circle(mid + Vector2(0, 26), 2.8, gold)


static func _back_modern(canvas: CanvasItem, rect: Rect2) -> void:
	var inset := rect.grow(-6.0)
	var accent := CardHubTheme.BORDO
	canvas.draw_rect(inset, Color(accent.r, accent.g, accent.b, 0.15), false, 2.0)
	var mid := rect.get_center()
	## Cruz geométrica simétrica
	canvas.draw_line(mid + Vector2(-18, 0), mid + Vector2(18, 0), Color(1, 1, 1, 0.25), 1.5)
	canvas.draw_line(mid + Vector2(0, -18), mid + Vector2(0, 18), Color(1, 1, 1, 0.25), 1.5)
	_back_center_mark(canvas, rect, Color.WHITE)


static func _back_center_mark(canvas: CanvasItem, rect: Rect2, color: Color) -> void:
	var c := rect.get_center()
	var diamond := PackedVector2Array([
		c + Vector2(0, -14),
		c + Vector2(11, 0),
		c + Vector2(0, 14),
		c + Vector2(-11, 0),
	])
	canvas.draw_colored_polygon(diamond, Color(CardHubTheme.LEATHER_DARK.r, CardHubTheme.LEATHER_DARK.g, CardHubTheme.LEATHER_DARK.b, 0.85))
	canvas.draw_polyline(diamond + PackedVector2Array([diamond[0]]), color, 1.4, true)
	var font := ThemeDB.fallback_font
	var fs := 14
	var tw := font.get_string_size("CH", HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
	canvas.draw_string(font, c - tw * 0.5 + Vector2(0, fs * 0.35), "CH", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, CardHubTheme.PAPER_CREAM)
