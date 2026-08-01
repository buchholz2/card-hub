class_name SettingsOverlay
extends CanvasLayer

## Configurações embutidas (não troca de cena) — preserva a partida.

signal closed

var _host: Control


func _ready() -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS


func open_embedded() -> void:
	visible = true
	for c in get_children():
		c.queue_free()
	var packed: PackedScene = load("res://scenes/Settings.tscn") as PackedScene
	if packed == null:
		closed.emit()
		return
	_host = packed.instantiate() as Control
	add_child(_host)
	## Remapeia voltar para fechar overlay
	await get_tree().process_frame
	var back := _host.find_child("BackButton", true, false)
	if back is Button:
		var b := back as Button
		for c in b.pressed.get_connections():
			b.pressed.disconnect(c.callable)
		b.pressed.connect(_on_back)


func _on_back() -> void:
	if _host != null:
		_host.queue_free()
		_host = null
	visible = false
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		_on_back()
		get_viewport().set_input_as_handled()
