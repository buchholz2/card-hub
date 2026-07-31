class_name GauderioCardArt
extends RefCounted

## Arte piloto CardHub para Truco Gaudério — baralho espanhol ilustrado original.
## Não copia Jogatina; linguagem própria (moldura + ornamentação gaúcha/sutil).


static func draw_ornamental_frame(canvas: CanvasItem, rect: Rect2, accent: Color) -> void:
	var inset := rect.grow(-3.0)
	var gold := CardHubTheme.AGED_GOLD
	canvas.draw_rect(inset, Color(gold.r, gold.g, gold.b, 0.55), false, 2.0)
	var inner := inset.grow(-4.0)
	canvas.draw_rect(inner, Color(accent.r, accent.g, accent.b, 0.25), false, 1.0)
	## Cantoneiras
	var csz := 8.0
	for corner in [
		inner.position,
		Vector2(inner.end.x, inner.position.y),
		Vector2(inner.position.x, inner.end.y),
		inner.end,
	]:
		canvas.draw_circle(corner, 2.2, gold)


static func draw_rich_suit(canvas: CanvasItem, suit: String, center: Vector2, size: float, color: Color) -> void:
	## Naipe com volume (anel + preenchimento)
	canvas.draw_circle(center, size * 0.48, Color(color.r, color.g, color.b, 0.12))
	CardArt.draw_suit(canvas, suit, center, size, color)
	canvas.draw_arc(center, size * 0.52, 0.0, TAU, 24, Color(color.r, color.g, color.b, 0.35), 1.2, true)


static func draw_rich_face(
	canvas: CanvasItem,
	rank: String,
	suit: String,
	center: Vector2,
	size: float,
	color: Color
) -> void:
	## Medalhão + figura + nome curto
	canvas.draw_circle(center + Vector2(0, -size * 0.05), size * 0.42, Color(1, 1, 1, 0.55))
	canvas.draw_arc(center + Vector2(0, -size * 0.05), size * 0.42, 0.0, TAU, 28, color, 1.6, true)
	CardArt.draw_face_figure(canvas, rank, center + Vector2(0, -size * 0.08), size * 0.72, color)
	CardArt.draw_suit(canvas, suit, center + Vector2(0, size * 0.34), size * 0.26, color)


static func draw_manilha_glow(canvas: CanvasItem, rect: Rect2) -> void:
	var c := rect.get_center()
	var gold := CardHubTheme.AGED_GOLD
	canvas.draw_circle(c, minf(rect.size.x, rect.size.y) * 0.42, Color(gold.r, gold.g, gold.b, 0.08))
	canvas.draw_rect(rect.grow(-2.0), Color(gold.r, gold.g, gold.b, 0.45), false, 2.5)


static func draw_gauderio_back(canvas: CanvasItem, rect: Rect2) -> void:
	CardArt.draw_card_back(canvas, rect)
	## Faixa ornamental gaúcha sutil
	var mid := rect.get_center()
	var gold := CardHubTheme.AGED_GOLD
	canvas.draw_line(mid + Vector2(-22, 28), mid + Vector2(22, 28), Color(gold.r, gold.g, gold.b, 0.5), 1.5)
	canvas.draw_circle(mid + Vector2(0, 28), 3.0, gold)
