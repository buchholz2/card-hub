class_name TableFelt
extends Control

## Textura sutil procedural do feltro da mesa (sem assets externos).

@export var base_color: Color = Color("0F3D2E")
@export var grain_color: Color = Color(0.05, 0.16, 0.12, 0.38)
@export var cell: float = 14.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(queue_redraw)
	visibility_changed.connect(queue_redraw)


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED or what == NOTIFICATION_VISIBILITY_CHANGED:
		queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), base_color, true)
	if size.x < 2.0 or size.y < 2.0:
		return
	var cols := int(ceili(size.x / cell)) + 1
	var rows := int(ceili(size.y / cell)) + 1
	for y in range(rows):
		for x in range(cols):
			var p := Vector2(x * cell + fmod(y * 7.0, cell), y * cell + fmod(x * 5.0, cell))
			var a := grain_color.a
			if (x + y) % 3 == 0:
				a *= 0.55
			elif (x * y) % 5 == 0:
				a *= 1.25
			draw_circle(p, 1.35, Color(grain_color.r, grain_color.g, grain_color.b, a))
	# Vinheta leve nas bordas
	var edge := Color(0, 0, 0, 0.22)
	draw_rect(Rect2(0, 0, size.x, 36), edge)
	draw_rect(Rect2(0, size.y - 36, size.x, 36), edge)
	draw_rect(Rect2(0, 0, 28, size.y), edge)
	draw_rect(Rect2(size.x - 28, 0, 28, size.y), edge)
