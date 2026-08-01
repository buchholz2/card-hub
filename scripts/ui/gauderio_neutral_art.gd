class_name GauderioNeutralArt
extends RefCounted

## Visual temporário neutro da partida — sem sprites piloto A/B/C.
## Marfim limpo, moldura fina, tipografia clara. Sem figuras finais.


static func paper() -> Color:
	if CardHubTheme.is_high_contrast():
		return Color("FFFFFF")
	return Color("F7F1E6") ## marfim limpo


static func ink(suit: String) -> Color:
	if CardHubTheme.is_high_contrast():
		match suit:
			CardSuit.OUROS:
				return Color("B07000")
			CardSuit.COPAS:
				return Color("C00000")
			CardSuit.ESPADAS:
				return Color("101010")
			CardSuit.PAUS:
				return Color("0A5A28")
			_:
				return Color.BLACK
	return CardHubTheme.suit_color(suit)


static func draw_face(canvas: CanvasItem, data: CardData, rect: Rect2) -> void:
	if data == null:
		return
	var ink_c := ink(data.suit)
	_draw_frame(canvas, rect, ink_c, false, false)
	var center := rect.get_center()
	var size := minf(rect.size.x, rect.size.y)
	## Área de ilustração (reserva vazia) — só guia sutil
	var art := Rect2(center - Vector2(size * 0.28, size * 0.32), Vector2(size * 0.56, size * 0.5))
	canvas.draw_rect(art, Color(ink_c.r, ink_c.g, ink_c.b, 0.06), false, 1.0)
	## Símbolo / pips
	if CardArt.is_face_rank(data.rank):
		CardArt.draw_suit(canvas, data.suit, center, size * 0.28, ink_c)
		var font := ThemeDB.fallback_font
		var label := GauderioLabels.full_name(data.rank)
		var fs := 10
		var tw := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs)
		canvas.draw_string(
			font,
			center + Vector2(-tw.x * 0.5, size * 0.38),
			label,
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			fs,
			ink_c
		)
	else:
		CardArt.draw_suit(canvas, data.suit, center, size * 0.42, ink_c)


static func draw_back(canvas: CanvasItem, rect: Rect2) -> void:
	var inset := rect.grow(-4.0)
	var bordo := CardHubTheme.BORDO
	canvas.draw_rect(inset, Color(bordo.r, bordo.g, bordo.b, 0.92), true)
	canvas.draw_rect(inset.grow(-3.0), CardHubTheme.AGED_GOLD, false, 1.5)
	var c := rect.get_center()
	var diamond := PackedVector2Array([
		c + Vector2(0, -12),
		c + Vector2(10, 0),
		c + Vector2(0, 12),
		c + Vector2(-10, 0),
	])
	canvas.draw_colored_polygon(diamond, CardHubTheme.LEATHER_DARK)
	canvas.draw_polyline(diamond + PackedVector2Array([diamond[0]]), CardHubTheme.AGED_GOLD, 1.2, true)
	var font := ThemeDB.fallback_font
	var tw := font.get_string_size("CH", HORIZONTAL_ALIGNMENT_LEFT, -1, 12)
	canvas.draw_string(font, c - tw * 0.5 + Vector2(0, 4), "CH", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, CardHubTheme.PAPER_CREAM)


static func draw_template(
	canvas: CanvasItem,
	rect: Rect2,
	show_guides: bool = true,
	selected: bool = false,
	manilha: bool = false
) -> void:
	## Template vazio: moldura + zonas nomeadas. Sem personagem.
	var ink_c := Color("2A2118")
	var gold := CardHubTheme.AGED_GOLD
	canvas.draw_rect(rect, paper(), true)
	_draw_frame(canvas, rect, gold if manilha else ink_c, selected, manilha)
	var m := 8.0
	var inner := rect.grow(-m)
	## Número TL
	var font := ThemeDB.fallback_font
	canvas.draw_string(font, inner.position + Vector2(4, 16), "Nº", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(ink_c, 0.55))
	## Suit TL
	canvas.draw_rect(Rect2(inner.position + Vector2(4, 22), Vector2(16, 16)), Color(ink_c, 0.12), false, 1.0)
	## Área ilustração
	var art := Rect2(
		inner.position + Vector2(inner.size.x * 0.18, inner.size.y * 0.22),
		Vector2(inner.size.x * 0.64, inner.size.y * 0.48)
	)
	canvas.draw_rect(art, Color(ink_c.r, ink_c.g, ink_c.b, 0.08), false, 1.0)
	## Nome figura
	var name_y := inner.end.y - 18.0
	canvas.draw_string(
		font,
		Vector2(inner.get_center().x - 28, name_y),
		"FIGURA",
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		11,
		Color(ink_c, 0.45)
	)
	## Número BR (área)
	canvas.draw_string(font, inner.end - Vector2(28, 8), "Nº", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(ink_c, 0.45))
	if show_guides:
		_guide_label(canvas, art.position + Vector2(4, 14), "área ilustração", ink_c)
		_guide_label(canvas, Vector2(inner.position.x + 4, inner.position.y + 14), "nº TL", ink_c)
		_guide_label(canvas, Vector2(art.position.x + 4, art.end.y - 4), "símbolo / pips", ink_c)
		if selected:
			_guide_label(canvas, Vector2(inner.position.x + 4, inner.end.y - 32), "estado: selecionada", gold)
		if manilha:
			_guide_label(canvas, Vector2(inner.position.x + 4, inner.end.y - 48), "estado: manilha", gold)


static func _guide_label(canvas: CanvasItem, pos: Vector2, text: String, color: Color) -> void:
	var font := ThemeDB.fallback_font
	canvas.draw_string(
		font,
		pos,
		text,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		9,
		Color(color.r, color.g, color.b, 0.55)
	)


static func _draw_frame(
	canvas: CanvasItem,
	rect: Rect2,
	accent: Color,
	selected: bool,
	manilha: bool
) -> void:
	var inset := rect.grow(-3.0)
	var w := 2.0
	if selected:
		w = 3.0
	if manilha:
		accent = CardHubTheme.AGED_GOLD
		w = maxf(w, 2.5)
	canvas.draw_rect(inset, accent, false, w)
	var inner := inset.grow(-4.0)
	canvas.draw_rect(inner, Color(accent.r, accent.g, accent.b, 0.35), false, 1.0)
