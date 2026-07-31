class_name GauderioFx
extends RefCounted

## Efeitos visuais leves e originais (tweens). Sem shaders pesados.


static func deal_to(node: Control, target_pos: Vector2, duration: float = 0.28) -> void:
	if node == null:
		return
	var dur: float = SettingsFacade.get_tween_duration(duration)
	if dur <= 0.0:
		node.position = target_pos
		node.modulate.a = 1.0
		return
	node.modulate.a = 0.0
	node.position = target_pos + Vector2(0, -40)
	var tw: Tween = node.create_tween()
	tw.set_parallel(true)
	tw.tween_property(node, "position", target_pos, dur).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(node, "modulate:a", 1.0, dur * 0.8)


static func travel_to_center(node: Control, center_global: Vector2, duration: float = 0.22) -> void:
	if node == null:
		return
	var dur: float = SettingsFacade.get_tween_duration(duration)
	var parent_ci: CanvasItem = node.get_parent() as CanvasItem
	if parent_ci == null:
		return
	var parent_xf: Transform2D = parent_ci.get_global_transform_with_canvas()
	var local_target: Vector2 = parent_xf.affine_inverse() * center_global
	if dur <= 0.0:
		node.position = local_target
		return
	var tw: Tween = node.create_tween()
	tw.tween_property(node, "position", local_target, dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)


static func table_impact(node: Control) -> void:
	if node == null:
		return
	var dur: float = SettingsFacade.get_tween_duration(0.12)
	if dur <= 0.0:
		return
	var base: Vector2 = node.scale
	node.scale = base * 1.06
	var tw: Tween = node.create_tween()
	tw.tween_property(node, "scale", base, dur).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


static func winner_pulse(node: Control) -> void:
	if node == null:
		return
	var dur: float = SettingsFacade.get_tween_duration(0.35)
	if dur <= 0.0:
		return
	var tw: Tween = node.create_tween()
	tw.tween_property(node, "modulate", Color(1.15, 1.1, 0.85), dur * 0.5)
	tw.tween_property(node, "modulate", Color.WHITE, dur * 0.5)


static func cover_card(node: Control) -> void:
	## Animação de carta coberta (esconder)
	if node == null:
		return
	var dur: float = SettingsFacade.get_tween_duration(0.18)
	if dur <= 0.0:
		node.modulate.a = 0.35
		return
	var tw: Tween = node.create_tween()
	tw.tween_property(node, "modulate:a", 0.35, dur)


static func stamp_label(parent: Control, text: String, color: Color, duration: float = 0.9) -> void:
	if parent == null:
		return
	var panel: Panel = Panel.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -150.0
	panel.offset_top = -42.0
	panel.offset_right = 150.0
	panel.offset_bottom = 42.0
	panel.custom_minimum_size = Vector2(300, 84)
	panel.pivot_offset = Vector2(150, 42)
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = Color(0.45, 0.08, 0.06, 0.88)
	sb.set_border_width_all(3)
	sb.border_color = color
	sb.set_corner_radius_all(6)
	panel.add_theme_stylebox_override("panel", sb)
	panel.modulate.a = 0.0
	panel.rotation = -0.12
	var lbl: Label = Label.new()
	lbl.text = text
	lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 44)
	lbl.add_theme_color_override("font_color", Color(1, 0.95, 0.82, 1))
	lbl.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.02, 1))
	lbl.add_theme_constant_override("outline_size", 4)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(lbl)
	parent.add_child(panel)
	var dur: float = SettingsFacade.get_tween_duration(duration)
	if dur <= 0.0:
		panel.queue_free()
		return
	var tw: Tween = parent.create_tween()
	tw.tween_property(panel, "modulate:a", 1.0, dur * 0.18)
	tw.parallel().tween_property(panel, "scale", Vector2(1.06, 1.06), dur * 0.22)
	tw.tween_interval(dur * 0.4)
	tw.tween_property(panel, "modulate:a", 0.0, dur * 0.28)
	tw.tween_callback(panel.queue_free)


static func stamp_truco(parent: Control) -> void:
	stamp_label(parent, "TRUCO!", Color(1.0, 0.82, 0.35, 1.0))


static func stamp_retruco(parent: Control) -> void:
	stamp_label(parent, "RETRUCO!", Color(1.0, 0.7, 0.25, 1.0), 1.0)


static func stamp_vale4(parent: Control) -> void:
	stamp_label(parent, "VALE 4!", Color(0.95, 0.88, 0.55, 1.0), 1.1)
