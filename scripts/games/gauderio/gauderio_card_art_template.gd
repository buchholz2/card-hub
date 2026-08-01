extends Control

## Template visual vazio da carta Gaudério — sem personagens.
## Estados: normal / selecionada / manilha. Não é cena de partida.


func _ready() -> void:
	queue_redraw()


func _draw() -> void:
	var paper := Color("1A2A1A")
	draw_rect(Rect2(Vector2.ZERO, size), paper, true)
	var title := "Template visual vazio — direção de arte (sem personagens)"
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(24, 36), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("F7F1E6"))
	draw_string(
		font,
		Vector2(24, 58),
		"Não é mão de partida · partida real = 3 cartas · A/B/C não adotados",
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		14,
		Color(0.85, 0.9, 0.8, 0.85)
	)
	var card_w := 140.0
	var card_h := 210.0
	var gap := 48.0
	var start_x := (size.x - (card_w * 3.0 + gap * 2.0)) * 0.5
	var y := 100.0
	var states := [
		{"label": "Normal", "sel": false, "man": false},
		{"label": "Selecionada", "sel": true, "man": false},
		{"label": "Manilha", "sel": false, "man": true},
	]
	for i in states.size():
		var st: Dictionary = states[i]
		var r := Rect2(start_x + i * (card_w + gap), y, card_w, card_h)
		GauderioNeutralArt.draw_template(self, r, true, st["sel"], st["man"])
		var tw := font.get_string_size(st["label"], HORIZONTAL_ALIGNMENT_LEFT, -1, 14)
		draw_string(
			font,
			Vector2(r.get_center().x - tw.x * 0.5, r.end.y + 24),
			st["label"],
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			14,
			Color("F7F1E6")
		)
	## Legenda das zonas
	var legend_y := y + card_h + 56.0
	var lines := [
		"Zonas: nº TL · símbolo TL · área ilustração (vazia) · área símbolo/pips · nome figura · nº BR invertido",
		"Moldura provisória definitiva da etapa · fundo marfim · sem textura envelhecida · legível no celular",
		"Próximo: 12 figuras (4 Sotas, 4 Cavalos, 4 Reis) com o mesmo traço — ver docs/CARD_ART_DIRECTION.md",
	]
	for j in lines.size():
		draw_string(
			font,
			Vector2(24, legend_y + j * 22),
			lines[j],
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			13,
			Color(0.9, 0.92, 0.85, 0.9)
		)
