extends Control

## Créditos — informações factuais do projeto.

@onready var _title: Label = $Margin/VBox/TitleLabel
@onready var _content: VBoxContainer = $Margin/VBox/Scroll/Content
@onready var _back: Button = $Margin/VBox/BackButton
@onready var _background: Control = $Background


func _ready() -> void:
	_apply_chrome()
	_build_content()
	_back.pressed.connect(func(): SceneNav.go_menu(get_tree()))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		SceneNav.go_menu(get_tree())
		accept_event()


func _apply_chrome() -> void:
	if _background is TableFelt:
		(_background as TableFelt).base_color = CardHubTheme.TABLE_GREEN_DEEP
		(_background as TableFelt).queue_redraw()
	CardHubTheme.apply_title_label(_title, 36)
	CardHubTheme.apply_primary_button(_back)
	_back.custom_minimum_size = Vector2(180, 48)


func _build_content() -> void:
	_line("CARDHUB", true)
	_line("Versão Alpha", false)
	_spacer()
	_line("Jogo independente desenvolvido com Godot.", false)
	_line("Interface e assets visuais originais ou provisórios.", false)
	_spacer()
	_line(
		"Este projeto não possui associação com UNO, Jogatina ou outros jogos comerciais.",
		false
	)


func _line(text: String, title: bool) -> void:
	var lbl := Label.new()
	lbl.text = text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if title:
		CardHubTheme.apply_title_label(lbl, 28)
	else:
		CardHubTheme.apply_body_label(lbl)
	_content.add_child(lbl)


func _spacer() -> void:
	var s := Control.new()
	s.custom_minimum_size = Vector2(0, 16)
	_content.add_child(s)
