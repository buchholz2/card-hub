extends SceneTree

## Captura screenshots de recuperação do polimento.
## Uso (COM display — sem --headless):
##   Godot --path . --script res://tools/capture_polish_recovery.gd

const OUT := "res://docs/screenshots/polish/final_recovery"

var _host: Node


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	_ensure_out_dir()
	_host = Node.new()
	root.add_child(_host)

	var landscape: Array = [
		["desktop_1920x1080", 1920, 1080],
		["desktop_1600x900", 1600, 900],
		["desktop_1366x768", 1366, 768],
		["desktop_1280x720", 1280, 720],
		["mobile_2400x1080", 2400, 1080],
		["mobile_1920x1080", 1920, 1080],
		["mobile_1600x720", 1600, 720],
		["mobile_1280x720", 1280, 720],
		["steamdeck_1280x800", 1280, 800],
	]
	var portrait: Array = [
		["portrait_720x1280", 720, 1280],
		["portrait_1080x1920", 1080, 1920],
	]

	for spec in landscape:
		await _capture_resolution(str(spec[0]), int(spec[1]), int(spec[2]), false)
	for spec in portrait:
		await _capture_resolution(str(spec[0]), int(spec[1]), int(spec[2]), true)

	print("=== POLISH RECOVERY SCREENSHOTS DONE ===")
	print("out=", ProjectSettings.globalize_path(OUT))
	quit(0)


func _ensure_out_dir() -> void:
	var abs_out := ProjectSettings.globalize_path(OUT)
	DirAccess.make_dir_recursive_absolute(abs_out)


func _clear_host() -> void:
	for c in _host.get_children():
		_host.remove_child(c)
		c.free()
	## Garante tree.paused liberado entre cenas.
	paused = false


func _set_size(w: int, h: int) -> void:
	DisplayServer.window_set_size(Vector2i(w, h))
	root.content_scale_size = Vector2i(w, h)
	get_root().size = Vector2i(w, h)
	await process_frame
	await process_frame
	await create_timer(0.15).timeout


func _shot(name: String) -> void:
	await process_frame
	await process_frame
	RenderingServer.force_draw()
	await process_frame
	var img: Image = root.get_texture().get_image()
	if img == null or img.get_width() < 2:
		push_error("empty capture: %s" % name)
		return
	var path := "%s/%s.png" % [OUT, name]
	var err := img.save_png(path)
	print("saved %s (%dx%d) err=%s" % [path, img.get_width(), img.get_height(), str(err)])


func _capture_resolution(tag: String, w: int, h: int, is_portrait: bool) -> void:
	print("resolution ", tag, " ", w, "x", h)
	await _set_size(w, h)

	## Menu
	_clear_host()
	var main_ps: PackedScene = load("res://scenes/Main.tscn") as PackedScene
	var main := main_ps.instantiate()
	_host.add_child(main)
	await process_frame
	await process_frame
	await create_timer(0.35).timeout
	await _shot("%s__01_menu" % tag)

	if is_portrait:
		## Em retrato o overlay de giro deve dominar — não forçamos mesa.
		return

	## Como jogar
	_clear_host()
	var how_ps: PackedScene = load("res://scenes/HowToPlay.tscn") as PackedScene
	_host.add_child(how_ps.instantiate())
	await process_frame
	await create_timer(0.25).timeout
	await _shot("%s__02_how_to_play" % tag)

	## Configurações
	_clear_host()
	var set_ps: PackedScene = load("res://scenes/Settings.tscn") as PackedScene
	_host.add_child(set_ps.instantiate())
	await process_frame
	await create_timer(0.25).timeout
	await _shot("%s__03_settings" % tag)

	## Mesa + estados
	_clear_host()
	var board_ps: PackedScene = load("res://scenes/games/gauderio/GauderioBoard.tscn") as PackedScene
	var board: Node = board_ps.instantiate()
	_host.add_child(board)
	await process_frame
	await process_frame
	await create_timer(0.45).timeout
	await _shot("%s__04_table" % tag)

	var truco := board.get_node_or_null("UI/TrucoModal") as CanvasItem
	if truco != null:
		truco.visible = true
		truco.modulate.a = 1.0
		await process_frame
		await _shot("%s__05_truco_modal" % tag)
		truco.visible = false

	var pause := _find_pause(board)
	if pause != null:
		pause.open_pause()
		await process_frame
		await create_timer(0.2).timeout
		await _shot("%s__06_pause" % tag)
		## Confirmação reinício
		if pause.has_method("_ask_confirm"):
			pause.call("_ask_confirm", "restart")
			await process_frame
			await create_timer(0.15).timeout
			await _shot("%s__07_pause_confirm_restart" % tag)
		pause.close_pause()
		await process_frame

	var result := board.get_node_or_null("UI/ResultPanel") as CanvasItem
	var result_label := board.get_node_or_null("UI/ResultPanel/VBox/ResultLabel") as Label
	var continue_btn := board.get_node_or_null("UI/ResultPanel/VBox/ContinueButton") as Button
	var result_vbox := board.get_node_or_null("UI/ResultPanel/VBox") as VBoxContainer
	if result != null:
		result.visible = true
		if result_label != null:
			result_label.text = "Vitória!\nPlacar final: Você 12 × Bot 7\nMãos jogadas: 5\nTruco aceitos: 2"
		if continue_btn != null:
			continue_btn.visible = false
		if result_vbox != null:
			for c in result_vbox.get_children():
				if c is Button:
					var b := c as Button
					if b == continue_btn:
						continue
					b.visible = true
					if b.text.findn("novamente") >= 0:
						CardHubTheme.apply_primary_button(b)
					elif b.text.findn("menu") >= 0:
						CardHubTheme.apply_secondary_button(b)
		await process_frame
		await _shot("%s__08_result_win" % tag)
		if result_label != null:
			result_label.text = "Derrota\nPlacar final: Você 7 × Bot 12\nMãos jogadas: 4\nTruco aceitos: 1"
		await process_frame
		await _shot("%s__09_result_lose" % tag)
		result.visible = false

	## Settings embutido via pausa (preserva partida)
	pause = _find_pause(board)
	if pause != null and board.has_method("_open_settings_from_pause"):
		pause.open_pause()
		await process_frame
		board.call("_open_settings_from_pause")
		await process_frame
		await create_timer(0.35).timeout
		await _shot("%s__10_settings_embedded" % tag)
		paused = false


func _find_pause(board: Node) -> PauseOverlay:
	for c in board.get_children():
		if c is PauseOverlay:
			return c as PauseOverlay
	return null
