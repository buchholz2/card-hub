class_name CardHubTheme
extends RefCounted

## Fonte central de identidade visual do CardHub.
## Paleta, tipografia, espaçamentos, estilos de botão/painel e estados de carta.

# --- Paleta ---
const TABLE_GREEN := Color("0F3D2E")
const TABLE_GREEN_DEEP := Color("0A2E22")
const TABLE_GREEN_MID := Color("164A38")
const PAPER_CREAM := Color("F3EBD8")
const PAPER_CREAM_DARK := Color("E8DEC8")
const BORDO := Color("6B1E2A")
const BORDO_LIGHT := Color("8A2E3A")
const AGED_GOLD := Color("C4A35A")
const AGED_GOLD_DIM := Color("9A7F3E")
const LEATHER := Color("5C3A21")
const LEATHER_DARK := Color("3D2615")
const INK := Color("1A1410")
const TEXT_LIGHT := Color("F5F0E6")
const TEXT_MUTED := Color("C9BFAE")
const TEXT_ON_CREAM := Color("2A2118")
const SHADOW := Color(0.05, 0.03, 0.02, 0.35)
const OVERLAY_DIM := Color(0.02, 0.02, 0.02, 0.58)

# Naipes (alto contraste, legíveis no celular)
const SUIT_OUROS := Color("C8962A")
const SUIT_COPAS := Color("A82828")
const SUIT_ESPADAS := Color("1C2833")
const SUIT_PAUS := Color("1A6B3C")

# Estados de carta
const STATE_VALID := Color("2E8B57")
const STATE_INVALID := Color("8B2E2E")
const STATE_SELECTED := Color("C4A35A")
const STATE_BLOCKED := Color(0.55, 0.52, 0.48, 1.0)

# Tipografia
const FONT_TITLE := 56
const FONT_SUBTITLE := 20
const FONT_BODY := 16
const FONT_SMALL := 13
const FONT_BUTTON := 18
const FONT_CARD_RANK := 18
const FONT_CARD_RANK_SMALL := 14

# Espaçamentos
const SPACE_XS := 4
const SPACE_SM := 8
const SPACE_MD := 12
const SPACE_LG := 20
const SPACE_XL := 32

# Bordas / raios
const RADIUS_CARD := 10
const RADIUS_PANEL := 14
const RADIUS_BUTTON := 10
const BORDER_THIN := 1
const BORDER_MD := 2
const BORDER_THICK := 3

# Cartas
const CARD_SIZE := Vector2(76, 110)
const CARD_SIZE_COMPACT := Vector2(64, 94)

enum CardVisualState {
	NORMAL,
	HOVER,
	SELECTED,
	VALID,
	INVALID,
	BLOCKED,
}


static func suit_color(suit: String) -> Color:
	match suit:
		"ouros":
			return SUIT_OUROS
		"copas":
			return SUIT_COPAS
		"espadas":
			return SUIT_ESPADAS
		"paus":
			return SUIT_PAUS
		_:
			return INK


static func suit_color_on_dark(suit: String) -> Color:
	## Versão clara do naipe para texto sobre mesa escura.
	match suit:
		"ouros":
			return AGED_GOLD
		"copas":
			return Color("E07070")
		"espadas":
			return Color("D7DEE6")
		"paus":
			return Color("6FCF97")
		_:
			return TEXT_LIGHT


static func is_high_contrast() -> bool:
	var m := SettingsFacade.mgr()
	return false if m == null else bool(m.high_contrast)


static func reduce_fx() -> bool:
	var m := SettingsFacade.mgr()
	return false if m == null else bool(m.reduced_effects)


static func text_primary() -> Color:
	return Color.WHITE if is_high_contrast() else TEXT_LIGHT


static func text_secondary() -> Color:
	return Color("F0E6D0") if is_high_contrast() else TEXT_MUTED


static func make_panel_style(
	bg: Color = PAPER_CREAM,
	border: Color = AGED_GOLD,
	radius: int = RADIUS_PANEL,
	border_w: int = BORDER_MD,
	margin: int = SPACE_MD,
	shadow: bool = true
) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = Color.WHITE if is_high_contrast() else border
	s.set_border_width_all(border_w + (1 if is_high_contrast() else 0))
	s.set_corner_radius_all(radius)
	s.content_margin_left = margin
	s.content_margin_right = margin
	s.content_margin_top = margin
	s.content_margin_bottom = margin
	if shadow and not reduce_fx():
		s.shadow_color = SHADOW
		s.shadow_size = 6
		s.shadow_offset = Vector2(0, 3)
	return s


const DANGER := Color("8B2E2E")
const DANGER_HOVER := Color("A33A3A")
const ACCEPT_GREEN := Color("2E6B4A")
const ACCEPT_HOVER := Color("3A855C")
const TOUCH_MIN := Vector2(48, 48)
const FONT_SCORE := 28
const FONT_HUD := 15
const ANIM_UI_ENTER := 0.4
const ANIM_BUTTON_PRESS := 0.08
const ANIM_MODAL_IN := 0.22


static func make_button_style(kind: String = "normal") -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.set_corner_radius_all(RADIUS_BUTTON)
	s.content_margin_left = SPACE_LG
	s.content_margin_right = SPACE_LG
	s.content_margin_top = SPACE_MD
	s.content_margin_bottom = SPACE_MD
	s.set_border_width_all(BORDER_MD + (1 if is_high_contrast() else 0))
	var border_hi := Color.WHITE if is_high_contrast() else AGED_GOLD
	var border_dim := Color("E8E8E8") if is_high_contrast() else AGED_GOLD_DIM
	match kind:
		"hover", "primary_hover":
			s.bg_color = BORDO_LIGHT
			s.border_color = border_hi
			s.shadow_color = SHADOW
			s.shadow_size = 8 if not reduce_fx() else 0
			s.shadow_offset = Vector2(0, 3)
		"pressed", "primary_pressed":
			s.bg_color = LEATHER_DARK
			s.border_color = border_dim
			s.content_margin_top = SPACE_MD + 1
			s.content_margin_bottom = SPACE_MD - 1
		"disabled":
			s.bg_color = Color(LEATHER.r, LEATHER.g, LEATHER.b, 0.45)
			s.border_color = Color(border_dim.r, border_dim.g, border_dim.b, 0.45)
		"secondary":
			s.bg_color = LEATHER
			s.border_color = border_dim
		"secondary_hover":
			s.bg_color = LEATHER.lightened(0.08)
			s.border_color = border_hi
		"danger":
			s.bg_color = DANGER
			s.border_color = border_hi
		"danger_hover":
			s.bg_color = DANGER_HOVER
			s.border_color = border_hi
		"accept":
			s.bg_color = ACCEPT_GREEN
			s.border_color = border_hi
		"accept_hover":
			s.bg_color = ACCEPT_HOVER
			s.border_color = border_hi
		"ghost":
			s.bg_color = Color(0, 0, 0, 0.15)
			s.border_color = Color(AGED_GOLD.r, AGED_GOLD.g, AGED_GOLD.b, 0.55)
		"ghost_hover":
			s.bg_color = Color(1, 1, 1, 0.08)
			s.border_color = border_hi
		"truco":
			s.bg_color = BORDO
			s.border_color = border_hi
			s.shadow_color = SHADOW
			s.shadow_size = 6 if not reduce_fx() else 0
			s.shadow_offset = Vector2(0, 2)
		"truco_hover":
			s.bg_color = BORDO_LIGHT
			s.border_color = Color.WHITE if is_high_contrast() else Color("E8C878")
			s.shadow_size = 10 if not reduce_fx() else 0
		"icon":
			s.bg_color = Color(LEATHER.r, LEATHER.g, LEATHER.b, 0.85)
			s.border_color = border_dim
			s.content_margin_left = SPACE_MD
			s.content_margin_right = SPACE_MD
			s.content_margin_top = SPACE_MD
			s.content_margin_bottom = SPACE_MD
		_:
			s.bg_color = BORDO
			s.border_color = border_hi
			s.shadow_color = SHADOW
			s.shadow_size = 4 if not reduce_fx() else 0
			s.shadow_offset = Vector2(0, 2)
	return s


static func button_variants() -> Array[String]:
	return [
		"primary", "secondary", "danger", "ghost", "icon",
		"truco", "accept", "refuse", "disabled",
	]


static func apply_button_variant(button: Button, variant: String) -> void:
	match variant:
		"secondary":
			apply_secondary_button(button)
		"danger", "refuse":
			apply_danger_button(button)
		"ghost":
			apply_ghost_button(button)
		"icon":
			apply_icon_button(button)
		"truco":
			apply_truco_button(button)
		"accept":
			apply_accept_button(button)
		"disabled":
			apply_primary_button(button)
			button.disabled = true
		_:
			apply_primary_button(button)
	ensure_touch_min(button)


static func make_card_face_style(
	state: CardVisualState = CardVisualState.NORMAL,
	accent: Color = AGED_GOLD
) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = PAPER_CREAM if not is_high_contrast() else Color("FFF8EC")
	s.set_corner_radius_all(RADIUS_CARD)
	s.content_margin_left = 6
	s.content_margin_right = 6
	s.content_margin_top = 6
	s.content_margin_bottom = 6
	if not reduce_fx():
		s.shadow_color = SHADOW
		s.shadow_size = 5
		s.shadow_offset = Vector2(1, 3)
	match state:
		CardVisualState.HOVER:
			s.border_color = accent.lightened(0.12)
			s.set_border_width_all(BORDER_THICK)
			s.shadow_size = 8 if not reduce_fx() else 0
		CardVisualState.SELECTED:
			s.border_color = STATE_SELECTED
			s.set_border_width_all(BORDER_THICK + 1)
			s.bg_color = PAPER_CREAM.lerp(AGED_GOLD, 0.08)
		CardVisualState.VALID:
			s.border_color = Color("00C853") if is_high_contrast() else STATE_VALID
			s.set_border_width_all(BORDER_THICK + (1 if is_high_contrast() else 0))
			s.bg_color = PAPER_CREAM.lerp(STATE_VALID, 0.06)
		CardVisualState.INVALID:
			s.border_color = STATE_INVALID
			s.set_border_width_all(BORDER_THICK)
		CardVisualState.BLOCKED:
			s.border_color = STATE_BLOCKED
			s.set_border_width_all(BORDER_MD)
			s.bg_color = PAPER_CREAM_DARK
		_:
			s.border_color = Color.BLACK if is_high_contrast() else accent.darkened(0.15).lerp(LEATHER, 0.25)
			s.set_border_width_all(BORDER_MD + (1 if is_high_contrast() else 0))
	return s


static func make_card_back_style() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = BORDO
	s.border_color = Color.WHITE if is_high_contrast() else AGED_GOLD
	s.set_border_width_all(BORDER_THICK + (1 if is_high_contrast() else 0))
	s.set_corner_radius_all(RADIUS_CARD)
	if not reduce_fx():
		s.shadow_color = SHADOW
		s.shadow_size = 5
		s.shadow_offset = Vector2(1, 3)
	return s


static func make_menu_panel_style() -> StyleBoxFlat:
	return make_panel_style(
		LEATHER_DARK.lerp(Color(0.08, 0.06, 0.04), 0.35),
		AGED_GOLD,
		RADIUS_PANEL,
		BORDER_MD,
		SPACE_XL,
		true
	)


static func make_table_slot_style() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(TABLE_GREEN_DEEP.r, TABLE_GREEN_DEEP.g, TABLE_GREEN_DEEP.b, 0.55)
	s.border_color = Color(AGED_GOLD.r, AGED_GOLD.g, AGED_GOLD.b, 0.35)
	s.set_border_width_all(BORDER_THIN)
	s.set_corner_radius_all(RADIUS_CARD)
	s.set_content_margin_all(SPACE_SM)
	return s


static func apply_primary_button(button: Button) -> void:
	button.add_theme_stylebox_override("normal", make_button_style("normal"))
	button.add_theme_stylebox_override("hover", make_button_style("hover"))
	button.add_theme_stylebox_override("pressed", make_button_style("pressed"))
	button.add_theme_stylebox_override("disabled", make_button_style("disabled"))
	button.add_theme_stylebox_override("focus", make_button_style("hover"))
	button.add_theme_color_override("font_color", text_primary())
	button.add_theme_color_override("font_hover_color", text_primary())
	button.add_theme_color_override("font_pressed_color", text_secondary())
	button.add_theme_color_override(
		"font_disabled_color",
		Color(TEXT_MUTED.r, TEXT_MUTED.g, TEXT_MUTED.b, 0.5)
	)
	var fs := FONT_BUTTON
	var m := SettingsFacade.mgr()
	var scale_id := "normal" if m == null else str(m.interface_scale)
	match scale_id:
		"small":
			fs = 16
		"large":
			fs = 22
		_:
			fs = FONT_BUTTON
	button.add_theme_font_size_override("font_size", fs)
	ensure_touch_min(button)


static func apply_secondary_button(button: Button) -> void:
	apply_primary_button(button)
	button.add_theme_stylebox_override("normal", make_button_style("secondary"))
	button.add_theme_stylebox_override("hover", make_button_style("secondary_hover"))
	button.add_theme_stylebox_override("focus", make_button_style("secondary_hover"))
	ensure_touch_min(button)


static func apply_danger_button(button: Button) -> void:
	apply_primary_button(button)
	button.add_theme_stylebox_override("normal", make_button_style("danger"))
	button.add_theme_stylebox_override("hover", make_button_style("danger_hover"))
	button.add_theme_stylebox_override("focus", make_button_style("danger_hover"))
	ensure_touch_min(button)


static func apply_accept_button(button: Button) -> void:
	apply_primary_button(button)
	button.add_theme_stylebox_override("normal", make_button_style("accept"))
	button.add_theme_stylebox_override("hover", make_button_style("accept_hover"))
	button.add_theme_stylebox_override("focus", make_button_style("accept_hover"))
	ensure_touch_min(button)


static func apply_ghost_button(button: Button) -> void:
	apply_primary_button(button)
	button.add_theme_stylebox_override("normal", make_button_style("ghost"))
	button.add_theme_stylebox_override("hover", make_button_style("ghost_hover"))
	button.add_theme_stylebox_override("focus", make_button_style("ghost_hover"))
	ensure_touch_min(button)


static func apply_truco_button(button: Button) -> void:
	apply_primary_button(button)
	button.add_theme_stylebox_override("normal", make_button_style("truco"))
	button.add_theme_stylebox_override("hover", make_button_style("truco_hover"))
	button.add_theme_stylebox_override("focus", make_button_style("truco_hover"))
	ensure_touch_min(button)


static func apply_icon_button(button: Button) -> void:
	apply_primary_button(button)
	button.add_theme_stylebox_override("normal", make_button_style("icon"))
	button.add_theme_stylebox_override("hover", make_button_style("secondary_hover"))
	button.add_theme_stylebox_override("focus", make_button_style("secondary_hover"))
	button.custom_minimum_size = TOUCH_MIN
	ensure_touch_min(button)


static func ensure_touch_min(control: Control) -> void:
	if control == null:
		return
	var m := control.custom_minimum_size
	control.custom_minimum_size = Vector2(maxf(m.x, TOUCH_MIN.x), maxf(m.y, TOUCH_MIN.y))


static func apply_title_label(label: Label, size: int = FONT_TITLE) -> void:
	var factor := 1.0
	var m := SettingsFacade.mgr()
	if m != null:
		factor = float(m.get_interface_scale_factor())
	var scaled := int(round(float(size) * factor))
	label.add_theme_font_size_override("font_size", scaled)
	label.add_theme_color_override("font_color", Color.WHITE if is_high_contrast() else AGED_GOLD)


static func apply_body_label(label: Label, muted: bool = false) -> void:
	var factor := 1.0
	var m := SettingsFacade.mgr()
	if m != null:
		factor = float(m.get_interface_scale_factor())
	var scaled := int(round(float(FONT_BODY) * factor))
	label.add_theme_font_size_override("font_size", scaled)
	if muted:
		label.add_theme_color_override("font_color", text_secondary())
	else:
		label.add_theme_color_override("font_color", text_primary())


static func apply_panel(panel: Panel) -> void:
	panel.add_theme_stylebox_override("panel", make_menu_panel_style())


static func apply_panel_container(panel: PanelContainer) -> void:
	panel.add_theme_stylebox_override(
		"panel",
		make_panel_style(LEATHER_DARK, AGED_GOLD, RADIUS_PANEL, BORDER_MD, SPACE_LG, true)
	)
