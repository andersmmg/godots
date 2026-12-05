# GDScript port of Godot's Modern editor theme.
# https://github.com/godotengine/godot/blob/4.7/editor/themes/theme_modern.cpp
@warning_ignore_start("narrowing_conversion")
@warning_ignore_start("integer_division")
extends RefCounted

const ThemeG = preload("res://theme/theme.gd")

const RELATIONSHIP_SELECTED_ONLY := 1
const RELATIONSHIP_ALL := 2


class Cfg:
	var dark_theme := false
	var dark_icon_and_font := false

	var base_color: Color
	var accent_color: Color
	var contrast := 0.3
	var icon_saturation := 1.0

	var base_spacing := 4
	var extra_spacing := 0
	var dialogs_buttons_min_size := Vector2i(105, 34)
	var border_width := 0
	var corner_radius := 4
	var draw_extra_borders := false
	var draw_relationship_lines := 1
	var default_relationship_lines := 1
	var relationship_line_opacity := 0.1
	var thumb_size := 16
	var class_icon_size := 16
	var enable_touch_optimizations := false
	var dragging_hover_wait_msec := 0.0

	var default_contrast := 0.3
	var default_corner_radius := 4

	var base_margin := 4
	var increased_margin := 4
	var separation_margin := 4
	var popup_margin := 12
	var window_border_margin := 8
	var top_bar_separation := 8

	var mono_color: Color
	var mono_color_font: Color
	var mono_color_inv: Color
	var dark_color_1: Color
	var dark_color_2: Color
	var dark_color_3: Color
	var contrast_color_1: Color
	var contrast_color_2: Color
	var highlight_color: Color
	var highlight_disabled_color: Color
	var success_color: Color
	var warning_color: Color
	var error_color: Color
	var extra_border_color_1: Color
	var extra_border_color_2: Color

	var font_color: Color
	var font_secondary_color: Color
	var font_focus_color: Color
	var font_hover_color: Color
	var font_pressed_color: Color
	var font_hover_pressed_color: Color
	var font_disabled_color: Color
	var font_readonly_color: Color
	var font_placeholder_color: Color
	var font_outline_color: Color
	var font_dark_background_color: Color
	var font_dark_background_focus_color: Color
	var font_dark_background_hover_color: Color
	var font_dark_background_pressed_color: Color
	var font_dark_background_hover_pressed_color: Color

	var icon_normal_color: Color
	var icon_secondary_color: Color
	var icon_focus_color: Color
	var icon_hover_color: Color
	var icon_pressed_color: Color
	var icon_disabled_color: Color

	var surface_popup_color: Color
	var surface_lowest_color: Color
	var surface_lower_color: Color
	var surface_low_color: Color
	var surface_base_color: Color
	var surface_high_color: Color
	var surface_higher_color: Color
	var surface_highest_color: Color

	var button_normal_color: Color
	var button_hover_color: Color
	var button_pressed_color: Color
	var button_disabled_color: Color
	var button_border_normal_color: Color
	var button_border_hover_color: Color
	var button_border_pressed_color: Color
	var flat_button_hover_color: Color
	var flat_button_pressed_color: Color
	var flat_button_hover_pressed_color: Color
	var shadow_color: Color
	var selection_color: Color
	var disabled_border_color: Color
	var disabled_bg_color: Color
	var separator_color: Color

	var base_style: StyleBoxFlat
	var focus_style: StyleBoxFlat
	var base_empty_style: StyleBoxEmpty
	var base_empty_wide_style: StyleBoxEmpty

	var button_style: StyleBoxFlat
	var button_style_disabled: StyleBoxFlat
	var button_style_pressed: StyleBoxFlat
	var button_style_hover: StyleBoxFlat

	var flat_button: StyleBoxFlat
	var flat_button_pressed: StyleBoxFlat
	var flat_button_hover_pressed: StyleBoxFlat
	var flat_button_hover: StyleBoxFlat

	var popup_panel_style: StyleBoxFlat
	var window_style: StyleBoxFlat
	var window_complex_style: StyleBoxFlat
	var dialog_style: StyleBoxFlat
	var panel_container_style: StyleBoxFlat
	var content_panel_style: StyleBoxFlat
	var tree_panel_style: StyleBoxFlat
	var tab_container_style: StyleBoxFlat
	var foreground_panel: StyleBoxFlat

	var widget_margin := Vector2.ZERO


static func create() -> Theme:
	var theme := Theme.new()
	theme.set_default_base_scale(ThemeG.EDSCALE)

	var cfg := _make_cfg()
	_populate_shared_styles(theme, cfg)
	ThemeG.editor_register_and_generate_icons(theme, cfg.dark_theme, cfg.icon_saturation, cfg.thumb_size)
	ThemeG.editor_register_fonts(theme)
	_populate_standard_styles(theme, cfg)
	_populate_editor_styles(theme, cfg)
	return theme


static func _make_cfg() -> Cfg:
	var cfg := Cfg.new()

	var preset := ThemeG.EDITOR_GET("interface/theme/preset", "Default") as String
	if preset == "Custom":
		cfg.base_color = ThemeG.EDITOR_GET("interface/theme/base_color", Color(0.212, 0.239, 0.29)) as Color
		cfg.accent_color = ThemeG.EDITOR_GET("interface/theme/accent_color", Color(0.439, 0.729, 0.98)) as Color
		cfg.contrast = ThemeG.EDITOR_GET("interface/theme/contrast", 0.3) as float
		cfg.draw_extra_borders = ThemeG.EDITOR_GET("interface/theme/draw_extra_borders", false) as bool
	else:
		var preset_data := ThemeG.resolve_preset(preset)
		cfg.base_color = preset_data["base"]
		cfg.accent_color = preset_data["accent"]
		cfg.contrast = preset_data["contrast"]
		cfg.draw_extra_borders = preset_data["draw_extra_borders"]

	cfg.icon_saturation = ThemeG.EDITOR_GET("interface/theme/icon_saturation", 1.0) as float
	cfg.corner_radius = ThemeG.EDITOR_GET("interface/theme/corner_radius", cfg.default_corner_radius) as int
	cfg.base_spacing = ThemeG.EDITOR_GET("interface/theme/base_spacing", 4) as int
	cfg.extra_spacing = ThemeG.EDITOR_GET("interface/theme/additional_spacing", 0) as int
	cfg.border_width = clampi(ThemeG.EDITOR_GET("interface/theme/border_size", 0) as int, 0, 2) * int(maxf(1.0, ThemeG.EDSCALE))
	cfg.relationship_line_opacity = ThemeG.EDITOR_GET("interface/theme/relationship_line_opacity", 0.1) as float
	cfg.thumb_size = ThemeG.EDITOR_GET("filesystem/file_dialog/thumbnail_size", 16) as int
	cfg.enable_touch_optimizations = ThemeG.EDITOR_GET("interface/touchscreen/enable_touch_optimizations", false) as bool
	cfg.dragging_hover_wait_msec = (ThemeG.EDITOR_GET("interface/editor/timers/dragging_hover_wait_seconds", 0.0) as float) * 1000.0

	if preset != "Custom":
		cfg.draw_relationship_lines = cfg.default_relationship_lines
		cfg.corner_radius = cfg.default_corner_radius

	cfg.base_margin = cfg.base_spacing
	cfg.increased_margin = int(cfg.base_spacing + cfg.extra_spacing * 0.75)
	cfg.separation_margin = int((cfg.base_spacing + cfg.extra_spacing / 2.0) * ThemeG.EDSCALE)
	cfg.popup_margin = int(cfg.base_margin * 2.4 * ThemeG.EDSCALE)
	cfg.window_border_margin = int(maxf(1.0, cfg.base_margin * ThemeG.EDSCALE))
	cfg.top_bar_separation = int(maxf(1.0, cfg.base_margin * ThemeG.EDSCALE))

	Config.editor_settings_proxy_set("interface/theme/preset", preset)
	Config.editor_settings_proxy_set("interface/theme/accent_color", cfg.accent_color)
	Config.editor_settings_proxy_set("interface/theme/base_color", cfg.base_color)
	Config.editor_settings_proxy_set("interface/theme/contrast", cfg.contrast)
	Config.editor_settings_proxy_set("interface/theme/draw_extra_borders", cfg.draw_extra_borders)
	Config.save()

	cfg.dark_theme = ThemeG.is_dark_theme()
	cfg.dark_icon_and_font = cfg.dark_theme
	return cfg


static func _get_base_color(cfg: Cfg, dimness_ofs := 0.0, saturation_mult := 1.0) -> Color:
	var color := cfg.base_color
	var final_contrast := clampf(cfg.contrast, -0.1, 0.5) if dimness_ofs < 0 else cfg.contrast
	color.v = clampf(lerpf(color.v, 0, final_contrast * dimness_ofs), 0, 1)
	color.s = color.s * saturation_mult
	return color


static func _populate_shared_styles(theme: Theme, cfg: Cfg) -> void:
	theme.set_color("base_color", "Editor", cfg.base_color)
	theme.set_color("accent_color", "Editor", cfg.accent_color)

	cfg.mono_color = Color(1, 1, 1) if cfg.dark_theme else Color(0, 0, 0)
	cfg.mono_color_font = Color(1, 1, 1) if cfg.dark_icon_and_font else Color(0, 0, 0)
	cfg.mono_color_inv = Color(0, 0, 0) if cfg.dark_theme else Color(1, 1, 1)

	cfg.dark_color_1 = cfg.base_color.lerp(Color(0, 0, 0, 1), cfg.contrast * 1.15).clamp()
	cfg.dark_color_2 = Color(0, 0, 0, 0.3) if cfg.dark_theme else Color(1, 1, 1, 0.3)
	cfg.dark_color_3 = _get_base_color(cfg, 0.8, 0.9)

	cfg.contrast_color_1 = cfg.base_color.lerp(cfg.mono_color, maxf(cfg.contrast * 1.15, cfg.default_contrast * 1.15))
	cfg.contrast_color_2 = cfg.base_color.lerp(cfg.mono_color, maxf(cfg.contrast * 1.725, cfg.default_contrast * 1.725))

	cfg.highlight_color = Color(cfg.accent_color.r, cfg.accent_color.g, cfg.accent_color.b, 0.275)
	cfg.highlight_disabled_color = cfg.highlight_color.lerp(Color(0, 0, 0) if cfg.dark_theme else Color(1, 1, 1), 0.5)

	cfg.success_color = Color(0.45, 0.95, 0.5)
	cfg.warning_color = Color(0.83, 0.78, 0.62)
	cfg.error_color = Color(1, 0.47, 0.42)

	theme.set_color("success_color_dark_background", "Editor", cfg.success_color)
	theme.set_color("warning_color_dark_background", "Editor", cfg.warning_color)
	theme.set_color("error_color_dark_background", "Editor", cfg.error_color)

	if not cfg.dark_icon_and_font:
		cfg.success_color = cfg.success_color.lerp(cfg.mono_color_font, 0.35)
		cfg.warning_color = Color(0.83, 0.49, 0.01)
		cfg.error_color = Color(0.8, 0.22, 0.22)

	theme.set_color("mono_color", "Editor", cfg.mono_color)
	theme.set_color("dark_color_1", "Editor", cfg.dark_color_1)
	theme.set_color("dark_color_2", "Editor", cfg.dark_color_2)
	theme.set_color("dark_color_3", "Editor", cfg.dark_color_3)
	theme.set_color("contrast_color_1", "Editor", cfg.contrast_color_1)
	theme.set_color("contrast_color_2", "Editor", cfg.contrast_color_2)
	theme.set_color("highlight_color", "Editor", cfg.highlight_color)
	theme.set_color("highlight_disabled_color", "Editor", cfg.highlight_disabled_color)
	theme.set_color("success_color", "Editor", cfg.success_color)
	theme.set_color("warning_color", "Editor", cfg.warning_color)
	theme.set_color("error_color", "Editor", cfg.error_color)
	theme.set_color("ruler_color", "Editor", cfg.base_color.lerp(cfg.mono_color_inv, 0.3) * Color(1, 1, 1, 0.8))
	theme.set_color("disabled_highlight_color", "Editor", cfg.highlight_disabled_color)

	cfg.extra_border_color_1 = Color(1, 1, 1, 0.4) if cfg.dark_theme else Color(0, 0, 0, 0.4)
	cfg.extra_border_color_2 = Color(1, 1, 1, 0.2) if cfg.dark_theme else Color(0, 0, 0, 0.2)

	theme.set_color("extra_border_color_1", "Editor", cfg.extra_border_color_1)
	theme.set_color("extra_border_color_2", "Editor", cfg.extra_border_color_2)

	cfg.font_color = cfg.mono_color_font * Color(1, 1, 1, 0.75)
	cfg.font_secondary_color = cfg.mono_color_font * Color(1, 1, 1, 0.55)
	cfg.font_focus_color = cfg.mono_color_font
	cfg.font_hover_color = cfg.mono_color_font * Color(1, 1, 1, 0.85)
	cfg.font_pressed_color = cfg.mono_color_font * Color(1, 1, 1, 0.85)
	cfg.font_hover_pressed_color = cfg.mono_color_font
	cfg.font_disabled_color = cfg.mono_color_font * Color(1, 1, 1, 0.35 if cfg.dark_icon_and_font else 0.5)
	cfg.font_readonly_color = Color(cfg.mono_color_font.r, cfg.mono_color_font.g, cfg.mono_color_font.b, 0.65)
	cfg.font_placeholder_color = cfg.font_disabled_color
	cfg.font_outline_color = Color(1, 1, 1, 0)

	if cfg.dark_theme:
		cfg.font_dark_background_color = cfg.font_color
		cfg.font_dark_background_focus_color = cfg.font_focus_color
		cfg.font_dark_background_hover_color = cfg.font_hover_color
		cfg.font_dark_background_pressed_color = cfg.font_pressed_color
		cfg.font_dark_background_hover_pressed_color = cfg.font_hover_pressed_color
	else:
		cfg.font_dark_background_color = cfg.mono_color.inverted().lerp(cfg.base_color, 0.75)
		cfg.font_dark_background_focus_color = cfg.mono_color.inverted().lerp(cfg.base_color, 0.25)
		cfg.font_dark_background_hover_color = cfg.mono_color.inverted().lerp(cfg.base_color, 0.25)
		cfg.font_dark_background_pressed_color = cfg.font_dark_background_color.lerp(cfg.accent_color, 0.74)
		cfg.font_dark_background_hover_pressed_color = cfg.font_dark_background_color.lerp(cfg.accent_color, 0.5)

	theme.set_color("font_color", "Editor", cfg.font_color)
	theme.set_color("font_focus_color", "Editor", cfg.font_focus_color)
	theme.set_color("font_hover_color", "Editor", cfg.font_hover_color)
	theme.set_color("font_pressed_color", "Editor", cfg.font_pressed_color)
	theme.set_color("font_hover_pressed_color", "Editor", cfg.font_hover_pressed_color)
	theme.set_color("font_disabled_color", "Editor", cfg.font_disabled_color)
	theme.set_color("font_readonly_color", "Editor", cfg.font_readonly_color)
	theme.set_color("font_placeholder_color", "Editor", cfg.font_placeholder_color)
	theme.set_color("font_outline_color", "Editor", cfg.font_outline_color)

	theme.set_color("font_dark_background_color", "Editor", cfg.font_dark_background_color)
	theme.set_color("font_dark_background_focus_color", "Editor", cfg.font_dark_background_focus_color)
	theme.set_color("font_dark_background_hover_color", "Editor", cfg.font_dark_background_hover_color)
	theme.set_color("font_dark_background_pressed_color", "Editor", cfg.font_dark_background_pressed_color)
	theme.set_color("font_dark_background_hover_pressed_color", "Editor", cfg.font_dark_background_hover_pressed_color)

	theme.set_color("readonly_font_color", "Editor", cfg.font_readonly_color)
	theme.set_color("disabled_font_color", "Editor", cfg.font_disabled_color)
	theme.set_color("readonly_color", "Editor", cfg.font_readonly_color)
	theme.set_color("highlighted_font_color", "Editor", cfg.font_hover_color)

	cfg.icon_normal_color = Color(1, 1, 1, 0.85 if cfg.dark_icon_and_font else 0.95)
	cfg.icon_secondary_color = Color(1, 1, 1, 0.6 if cfg.dark_icon_and_font else 0.75)
	cfg.icon_focus_color = Color(1, 1, 1)
	cfg.icon_hover_color = Color(1, 1, 1)
	cfg.icon_pressed_color = cfg.accent_color * (1.15 if cfg.dark_icon_and_font else 3.5)
	cfg.icon_pressed_color.a = 1.0
	cfg.icon_disabled_color = Color(1, 1, 1, 0.35 if cfg.dark_icon_and_font else 0.5)

	theme.set_color("icon_normal_color", "Editor", cfg.icon_normal_color)
	theme.set_color("icon_focus_color", "Editor", cfg.icon_focus_color)
	theme.set_color("icon_hover_color", "Editor", cfg.icon_hover_color)
	theme.set_color("icon_pressed_color", "Editor", cfg.icon_pressed_color)
	theme.set_color("icon_disabled_color", "Editor", cfg.icon_disabled_color)

	cfg.surface_popup_color = _get_base_color(cfg, 1.9, 0.9)
	cfg.surface_lowest_color = _get_base_color(cfg, 1.7, 0.9)
	cfg.surface_lower_color = _get_base_color(cfg, 1.1, 0.9)
	cfg.surface_low_color = _get_base_color(cfg, 0.8)
	cfg.surface_base_color = _get_base_color(cfg)
	cfg.surface_high_color = _get_base_color(cfg, -1.3, 0.8)
	cfg.surface_higher_color = _get_base_color(cfg, -1.5, 0.8)
	cfg.surface_highest_color = _get_base_color(cfg, -2.2, 0.6)

	cfg.button_normal_color = _get_base_color(cfg, -2.0, 0.85)
	cfg.button_hover_color = _get_base_color(cfg, -2.9, 0.75)
	cfg.button_pressed_color = _get_base_color(cfg, -3.2, 0.75)
	cfg.button_disabled_color = _get_base_color(cfg, -1.4, 0.75)
	cfg.button_border_normal_color = _get_base_color(cfg, -2.5, 0.75)
	cfg.button_border_hover_color = _get_base_color(cfg, -3.4, 0.75)
	cfg.button_border_pressed_color = _get_base_color(cfg, -3.7, 0.75)

	cfg.flat_button_hover_color = _get_base_color(cfg, -1.2, 0.75)
	cfg.flat_button_pressed_color = _get_base_color(cfg, -2.0, 0.75)
	cfg.flat_button_hover_pressed_color = _get_base_color(cfg, -2.4, 0.75)

	cfg.shadow_color = Color(0, 0, 0, 0.3 if cfg.dark_theme else 0.1)
	cfg.selection_color = cfg.accent_color * Color(1, 1, 1, 0.4)
	cfg.disabled_border_color = cfg.mono_color.inverted().lerp(cfg.base_color, 0.7)
	cfg.disabled_bg_color = cfg.mono_color.inverted().lerp(cfg.base_color, 0.9)
	cfg.separator_color = Color(0, 0, 0, 0.4) if cfg.dark_theme else Color(0, 0, 0, 0.2)

	theme.set_color("selection_color", "Editor", cfg.selection_color)
	theme.set_color("disabled_border_color", "Editor", cfg.disabled_border_color)
	theme.set_color("disabled_bg_color", "Editor", cfg.disabled_bg_color)
	theme.set_color("separator_color", "Editor", cfg.separator_color)

	theme.set_color("box_selection_fill_color", "Editor", Color(0.65, 0.65, 0.65, 0.15))
	theme.set_color("box_selection_stroke_color", "Editor", Color(0.55, 0.55, 0.55, 0.55))
	theme.set_color("axis_x_color", "Editor", Color(0.96, 0.20, 0.32))
	theme.set_color("axis_y_color", "Editor", Color(0.53, 0.84, 0.01))
	theme.set_color("axis_z_color", "Editor", Color(0.16, 0.55, 0.96))
	theme.set_color("axis_w_color", "Editor", Color(0.55, 0.55, 0.55))
	theme.set_color("axis_view_plane_color", "Editor", Color(0.75, 0.75, 0.75, 0.33))

	theme.set_color("property_color_x", "Editor", Color(0.88, 0.38, 0.47) if cfg.dark_icon_and_font else Color(0.40, 0.04, 0.09))
	theme.set_color("property_color_y", "Editor", Color(0.76, 0.93, 0.40) if cfg.dark_icon_and_font else Color(0.27, 0.37, 0.06))
	theme.set_color("property_color_z", "Editor", Color(0.42, 0.67, 0.96) if cfg.dark_icon_and_font else Color(0.08, 0.22, 0.38))
	theme.set_color("property_color_w", "Editor", cfg.font_color)

	theme.set_color("forward_plus_color", "Editor", Color.html("5d8c3f"))
	theme.set_color("mobile_color", "Editor", Color.html("a5557d"))
	theme.set_color("gl_compatibility_color", "Editor", Color.html("5586a4"))

	theme.set_color("icon_saturation", "Editor", Color(cfg.icon_saturation, cfg.icon_saturation, cfg.icon_saturation))
	theme.set_constant("scale", "Editor", ThemeG.EDSCALE)
	theme.set_constant("thumb_size", "Editor", cfg.thumb_size)
	theme.set_constant("class_icon_size", "Editor", cfg.class_icon_size)
	theme.set_constant("base_margin", "Editor", cfg.base_margin)
	theme.set_constant("increased_margin", "Editor", cfg.increased_margin)
	theme.set_constant("window_border_margin", "Editor", cfg.window_border_margin)
	theme.set_constant("top_bar_separation", "Editor", cfg.top_bar_separation)
	theme.set_constant("dark_theme", "Editor", cfg.dark_theme)

	cfg.base_style = ThemeG.make_flat_stylebox(cfg.base_color, cfg.increased_margin * 1.5, cfg.increased_margin * 1.5, cfg.increased_margin * 1.5, cfg.increased_margin * 1.5, cfg.corner_radius)

	cfg.focus_style = cfg.base_style.duplicate() as StyleBoxFlat
	cfg.focus_style.draw_center = false
	cfg.focus_style.border_color = cfg.accent_color * Color(1, 1, 1, 0.8)
	cfg.focus_style.set_border_width_all(2)

	cfg.base_empty_style = ThemeG.make_empty_stylebox()

	cfg.base_empty_wide_style = ThemeG.make_empty_stylebox()
	var base_empty_wide_margin := maxf(cfg.base_margin, 3.0)
	_margins(cfg.base_empty_wide_style, 
		base_empty_wide_margin * 1.5 * ThemeG.EDSCALE, base_empty_wide_margin * ThemeG.EDSCALE,
		base_empty_wide_margin * 1.5 * ThemeG.EDSCALE, base_empty_wide_margin * ThemeG.EDSCALE
	)

	cfg.widget_margin = Vector2(cfg.increased_margin + 2, cfg.increased_margin + 1) * ThemeG.EDSCALE

	cfg.button_style = cfg.base_style.duplicate() as StyleBoxFlat
	_margins(cfg.button_style, 
		cfg.base_margin * 2 * ThemeG.EDSCALE, cfg.base_margin * 1.5 * ThemeG.EDSCALE,
		cfg.base_margin * 2 * ThemeG.EDSCALE, cfg.base_margin * 1.5 * ThemeG.EDSCALE
	)
	cfg.button_style.bg_color = cfg.button_normal_color
	cfg.button_style.set_border_width_all(roundi(ThemeG.EDSCALE))
	cfg.button_style.shadow_color = Color(0, 0, 0, 0.005) if cfg.dark_theme else Color(1, 1, 1, 0.005)
	cfg.button_style.shadow_size = ceili(8 * ThemeG.EDSCALE)
	cfg.button_style.shadow_offset = Vector2(0, 4) * ThemeG.EDSCALE
	cfg.button_style.border_color = cfg.extra_border_color_1 if cfg.draw_extra_borders else cfg.button_border_normal_color

	cfg.button_style_disabled = cfg.button_style.duplicate() as StyleBoxFlat
	cfg.button_style_disabled.bg_color = cfg.button_disabled_color
	if cfg.draw_extra_borders:
		cfg.button_style_disabled.border_color = cfg.extra_border_color_2 * Color(1, 1, 1, 0.5)
	else:
		cfg.button_style_disabled.set_border_width_all(0)

	cfg.button_style_pressed = cfg.button_style.duplicate() as StyleBoxFlat
	cfg.button_style_pressed.bg_color = cfg.button_pressed_color
	cfg.button_style_pressed.border_color = cfg.extra_border_color_1 if cfg.draw_extra_borders else cfg.button_border_pressed_color

	cfg.button_style_hover = cfg.button_style.duplicate() as StyleBoxFlat
	cfg.button_style_hover.bg_color = cfg.button_hover_color
	cfg.button_style_hover.border_color = cfg.extra_border_color_1 if cfg.draw_extra_borders else cfg.button_border_hover_color

	cfg.flat_button_hover = cfg.base_style.duplicate() as StyleBoxFlat
	cfg.flat_button_hover.bg_color = cfg.flat_button_hover_color
	_margins(cfg.flat_button_hover, 
		cfg.base_margin * 1.5 * ThemeG.EDSCALE, cfg.base_margin * 0.9 * ThemeG.EDSCALE,
		cfg.base_margin * 1.5 * ThemeG.EDSCALE, cfg.base_margin * 0.9 * ThemeG.EDSCALE
	)

	cfg.flat_button_pressed = cfg.flat_button_hover.duplicate() as StyleBoxFlat
	cfg.flat_button_pressed.bg_color = cfg.flat_button_pressed_color

	cfg.flat_button_hover_pressed = cfg.flat_button_hover.duplicate() as StyleBoxFlat
	cfg.flat_button_hover_pressed.bg_color = cfg.flat_button_hover_pressed_color

	cfg.flat_button = cfg.flat_button_hover.duplicate() as StyleBoxFlat
	cfg.flat_button.draw_center = false

	cfg.popup_panel_style = cfg.base_style.duplicate() as StyleBoxFlat
	cfg.popup_panel_style.bg_color = cfg.surface_popup_color
	cfg.popup_panel_style.shadow_color = Color(0, 0, 0, 0.3)
	cfg.popup_panel_style.shadow_size = int(cfg.base_margin * 0.75 * ThemeG.EDSCALE)
	cfg.popup_panel_style.set_content_margin_all(cfg.popup_margin * ThemeG.EDSCALE)
	cfg.popup_panel_style.set_corner_radius_all(0)

	cfg.window_style = cfg.base_style.duplicate() as StyleBoxFlat
	cfg.window_style.set_content_margin_all(cfg.popup_margin)
	cfg.window_style.shadow_color = cfg.shadow_color
	cfg.window_style.shadow_size = int(4 * ThemeG.EDSCALE)
	cfg.window_style.border_color = cfg.base_color
	cfg.window_style.set_border_width(SIDE_TOP, int(24 * ThemeG.EDSCALE))
	cfg.window_style.set_expand_margin(SIDE_TOP, 24 * ThemeG.EDSCALE)
	cfg.window_style.set_corner_radius_all(0)

	cfg.window_complex_style = cfg.window_style.duplicate() as StyleBoxFlat
	cfg.window_complex_style.bg_color = cfg.surface_lowest_color

	cfg.dialog_style = cfg.base_style.duplicate() as StyleBoxFlat
	cfg.dialog_style.set_content_margin_all(cfg.popup_margin)
	cfg.dialog_style.set_corner_radius_all(0)

	cfg.panel_container_style = cfg.button_style.duplicate() as StyleBoxFlat
	cfg.panel_container_style.draw_center = false
	cfg.panel_container_style.set_border_width_all(0)

	var content_panel_margin := cfg.base_margin * ThemeG.EDSCALE + cfg.border_width

	cfg.content_panel_style = cfg.base_style.duplicate() as StyleBoxFlat
	cfg.content_panel_style.border_color = cfg.dark_color_3
	cfg.content_panel_style.set_border_width_all(cfg.border_width)
	cfg.content_panel_style.set_border_width(SIDE_TOP, 0)
	cfg.content_panel_style.set_corner_radius(CORNER_TOP_LEFT, 0)
	cfg.content_panel_style.set_corner_radius(CORNER_TOP_RIGHT, 0)
	_margins(cfg.content_panel_style, 
		content_panel_margin, 2 * ThemeG.EDSCALE + content_panel_margin, content_panel_margin, content_panel_margin
	)

	cfg.tab_container_style = cfg.base_style.duplicate() as StyleBoxFlat
	cfg.tab_container_style.set_content_margin_all(cfg.increased_margin * 1.5 * ThemeG.EDSCALE)
	cfg.tab_container_style.set_corner_radius(CORNER_TOP_LEFT, 0)
	cfg.tab_container_style.set_corner_radius(CORNER_TOP_RIGHT, 0)
	cfg.tab_container_style.set_corner_radius(CORNER_BOTTOM_LEFT, cfg.corner_radius * ThemeG.EDSCALE)
	cfg.tab_container_style.set_corner_radius(CORNER_BOTTOM_RIGHT, cfg.corner_radius * ThemeG.EDSCALE)

	cfg.foreground_panel = cfg.tab_container_style.duplicate() as StyleBoxFlat
	cfg.foreground_panel.set_corner_radius(CORNER_TOP_LEFT, cfg.tab_container_style.get_corner_radius(CORNER_BOTTOM_LEFT))
	cfg.foreground_panel.set_corner_radius(CORNER_TOP_RIGHT, cfg.tab_container_style.get_corner_radius(CORNER_BOTTOM_RIGHT))

	cfg.tree_panel_style = cfg.base_style.duplicate() as StyleBoxFlat
	cfg.tree_panel_style.bg_color = cfg.dark_color_1.lerp(cfg.dark_color_2, 0.5)
	cfg.tree_panel_style.border_color = cfg.extra_border_color_2 if cfg.draw_extra_borders else cfg.dark_color_3
	if cfg.draw_extra_borders:
		cfg.tree_panel_style.set_border_width_all(roundi(ThemeG.EDSCALE))


static func _margins(sb: StyleBox, left: float, top: float, right: float, bottom: float) -> void:
	sb.content_margin_left = left
	sb.content_margin_top = top
	sb.content_margin_right = right
	sb.content_margin_bottom = bottom


static func _populate_standard_styles(theme: Theme, cfg: Cfg) -> void:
	# Panels.
	theme.set_stylebox("panel", "Panel", ThemeG.make_flat_stylebox(cfg.dark_color_1, 6, 4, 6, 4, cfg.corner_radius))
	theme.set_stylebox("panel", "PanelContainer", cfg.base_empty_wide_style)

	theme.set_color("font_color", "TooltipLabel", cfg.font_hover_color)
	theme.set_color("font_shadow_color", "TooltipLabel", Color(1, 1, 1, 0))

	var tooltip_style := cfg.base_style.duplicate() as StyleBoxFlat
	tooltip_style.bg_color = cfg.surface_popup_color
	tooltip_style.set_content_margin_all(0)
	tooltip_style.set_corner_radius_all(0)
	if cfg.draw_extra_borders:
		tooltip_style.set_border_width_all(roundi(ThemeG.EDSCALE))
		tooltip_style.border_color = cfg.extra_border_color_2
	theme.set_stylebox("panel", "TooltipPanel", tooltip_style)
	theme.set_stylebox("panel", "PopupPanel", cfg.popup_panel_style)

	# Buttons.
	theme.set_stylebox("normal", "Button", cfg.button_style)
	theme.set_stylebox("hover", "Button", cfg.button_style_hover)
	theme.set_stylebox("pressed", "Button", cfg.button_style_pressed)
	theme.set_stylebox("hover_pressed", "Button", cfg.button_style_pressed)
	theme.set_stylebox("focus", "Button", cfg.focus_style)
	theme.set_stylebox("disabled", "Button", cfg.button_style_disabled)
	theme.set_stylebox("normal_mirrored", "Button", cfg.button_style)
	theme.set_stylebox("hover_mirrored", "Button", cfg.button_style_hover)
	theme.set_stylebox("pressed_mirrored", "Button", cfg.button_style_pressed)
	theme.set_stylebox("hover_pressed_mirrored", "Button", cfg.button_style_pressed)
	theme.set_stylebox("disabled_mirrored", "Button", cfg.button_style_disabled)

	theme.set_color("font_color", "Button", cfg.font_color)
	theme.set_color("font_hover_color", "Button", cfg.font_hover_color)
	theme.set_color("font_hover_pressed_color", "Button", cfg.font_hover_pressed_color)
	theme.set_color("font_focus_color", "Button", cfg.font_focus_color)
	theme.set_color("font_pressed_color", "Button", cfg.font_pressed_color)
	theme.set_color("font_disabled_color", "Button", cfg.font_disabled_color)
	theme.set_color("font_outline_color", "Button", cfg.font_outline_color)

	theme.set_color("icon_normal_color", "Button", cfg.icon_normal_color)
	theme.set_color("icon_hover_color", "Button", cfg.icon_hover_color)
	theme.set_color("icon_focus_color", "Button", cfg.icon_focus_color)
	theme.set_color("icon_hover_pressed_color", "Button", cfg.icon_pressed_color)
	theme.set_color("icon_pressed_color", "Button", cfg.icon_pressed_color)
	theme.set_color("icon_disabled_color", "Button", cfg.icon_disabled_color)

	theme.set_constant("h_separation", "Button", 4 * ThemeG.EDSCALE)
	theme.set_constant("outline_size", "Button", 0)
	theme.set_constant("align_to_largest_stylebox", "Button", 1)

	theme.set_stylebox("normal", "MenuBar", cfg.button_style)
	theme.set_stylebox("hover", "MenuBar", cfg.button_style_hover)
	theme.set_stylebox("pressed", "MenuBar", cfg.button_style_pressed)
	theme.set_stylebox("disabled", "MenuBar", cfg.button_style_disabled)

	theme.set_color("font_color", "MenuBar", cfg.font_color)
	theme.set_color("font_hover_color", "MenuBar", cfg.font_hover_color)
	theme.set_color("font_hover_pressed_color", "MenuBar", cfg.font_hover_pressed_color)
	theme.set_color("font_focus_color", "MenuBar", cfg.font_focus_color)
	theme.set_color("font_pressed_color", "MenuBar", cfg.font_pressed_color)
	theme.set_color("font_disabled_color", "MenuBar", cfg.font_disabled_color)
	theme.set_color("font_outline_color", "MenuBar", cfg.font_outline_color)

	theme.set_constant("h_separation", "MenuBar", 4 * ThemeG.EDSCALE)
	theme.set_constant("outline_size", "MenuBar", 0)

	theme.set_icon("arrow", "OptionButton", theme.get_icon("GuiOptionArrow", "EditorIcons"))
	theme.set_constant("arrow_margin", "OptionButton", cfg.base_margin * 2 * ThemeG.EDSCALE)
	theme.set_constant("modulate_arrow", "OptionButton", 1)
	theme.set_constant("h_separation", "OptionButton", 4 * ThemeG.EDSCALE)

	theme.set_stylebox("normal", "CheckButton", cfg.panel_container_style)
	theme.set_stylebox("pressed", "CheckButton", cfg.panel_container_style)
	theme.set_stylebox("disabled", "CheckButton", cfg.panel_container_style)
	theme.set_stylebox("hover", "CheckButton", cfg.panel_container_style)
	theme.set_stylebox("hover_pressed", "CheckButton", cfg.panel_container_style)
	theme.set_stylebox("normal_mirrored", "CheckButton", cfg.panel_container_style)
	theme.set_stylebox("pressed_mirrored", "CheckButton", cfg.panel_container_style)
	theme.set_stylebox("disabled_mirrored", "CheckButton", cfg.panel_container_style)
	theme.set_stylebox("hover_mirrored", "CheckButton", cfg.panel_container_style)
	theme.set_stylebox("hover_pressed_mirrored", "CheckButton", cfg.panel_container_style)

	theme.set_icon("checked", "CheckButton", theme.get_icon("GuiToggleOn", "EditorIcons"))
	theme.set_icon("checked_disabled", "CheckButton", theme.get_icon("GuiToggleOnDisabled", "EditorIcons"))
	theme.set_icon("unchecked", "CheckButton", theme.get_icon("GuiToggleOff", "EditorIcons"))
	theme.set_icon("unchecked_disabled", "CheckButton", theme.get_icon("GuiToggleOffDisabled", "EditorIcons"))
	theme.set_icon("checked_mirrored", "CheckButton", theme.get_icon("GuiToggleOnMirrored", "EditorIcons"))
	theme.set_icon("checked_disabled_mirrored", "CheckButton", theme.get_icon("GuiToggleOnDisabledMirrored", "EditorIcons"))
	theme.set_icon("unchecked_mirrored", "CheckButton", theme.get_icon("GuiToggleOffMirrored", "EditorIcons"))
	theme.set_icon("unchecked_disabled_mirrored", "CheckButton", theme.get_icon("GuiToggleOffDisabledMirrored", "EditorIcons"))

	theme.set_constant("h_separation", "CheckButton", 8 * ThemeG.EDSCALE)
	theme.set_constant("check_v_offset", "CheckButton", 0)
	theme.set_constant("outline_size", "CheckButton", 0)

	var checkbox_style := cfg.panel_container_style.duplicate() as StyleBoxFlat
	_margins(checkbox_style, 
		cfg.base_margin * 1.5 * ThemeG.EDSCALE, cfg.base_margin * 0.75 * ThemeG.EDSCALE,
		cfg.base_margin * 1.5 * ThemeG.EDSCALE, cfg.base_margin * 0.75 * ThemeG.EDSCALE
	)
	var checkbox_style_normal := checkbox_style.duplicate() as StyleBoxFlat
	checkbox_style_normal.draw_center = false

	theme.set_stylebox("normal", "CheckBox", checkbox_style_normal)
	theme.set_stylebox("pressed", "CheckBox", checkbox_style)
	theme.set_stylebox("disabled", "CheckBox", checkbox_style)
	theme.set_stylebox("hover", "CheckBox", checkbox_style)
	theme.set_stylebox("hover_pressed", "CheckBox", checkbox_style)
	theme.set_stylebox("normal_mirrored", "CheckBox", checkbox_style_normal)
	theme.set_stylebox("pressed_mirrored", "CheckBox", checkbox_style)
	theme.set_stylebox("disabled_mirrored", "CheckBox", checkbox_style)
	theme.set_stylebox("hover_mirrored", "CheckBox", checkbox_style)
	theme.set_stylebox("hover_pressed_mirrored", "CheckBox", checkbox_style)

	theme.set_icon("checked", "CheckBox", theme.get_icon("GuiChecked", "EditorIcons"))
	theme.set_icon("unchecked", "CheckBox", theme.get_icon("GuiUnchecked", "EditorIcons"))
	theme.set_icon("radio_checked", "CheckBox", theme.get_icon("GuiRadioChecked", "EditorIcons"))
	theme.set_icon("radio_unchecked", "CheckBox", theme.get_icon("GuiRadioUnchecked", "EditorIcons"))
	theme.set_icon("checked_disabled", "CheckBox", theme.get_icon("GuiCheckedDisabled", "EditorIcons"))
	theme.set_icon("unchecked_disabled", "CheckBox", theme.get_icon("GuiUncheckedDisabled", "EditorIcons"))
	theme.set_icon("radio_checked_disabled", "CheckBox", theme.get_icon("GuiRadioCheckedDisabled", "EditorIcons"))
	theme.set_icon("radio_unchecked_disabled", "CheckBox", theme.get_icon("GuiRadioUncheckedDisabled", "EditorIcons"))

	theme.set_constant("h_separation", "CheckBox", 8 * ThemeG.EDSCALE)
	theme.set_constant("check_v_offset", "CheckBox", 0)
	theme.set_constant("outline_size", "CheckBox", 0)

	theme.set_stylebox("focus", "LinkButton", cfg.base_empty_style)
	theme.set_color("font_color", "LinkButton", cfg.font_color)
	theme.set_color("font_hover_color", "LinkButton", cfg.font_hover_color)
	theme.set_color("font_hover_pressed_color", "LinkButton", cfg.font_hover_pressed_color)
	theme.set_color("font_focus_color", "LinkButton", cfg.font_focus_color)
	theme.set_color("font_pressed_color", "LinkButton", cfg.font_pressed_color)
	theme.set_color("font_disabled_color", "LinkButton", cfg.font_disabled_color)
	theme.set_color("font_outline_color", "LinkButton", cfg.font_outline_color)
	theme.set_constant("outline_size", "LinkButton", 0)

	# Tree and ItemList.
	var style_tree_panel := cfg.base_empty_style.duplicate() as StyleBoxEmpty
	_margins(style_tree_panel, 
		cfg.base_margin * 1.5 * ThemeG.EDSCALE, cfg.base_margin * 2.5 * ThemeG.EDSCALE,
		cfg.base_margin * 1.5 * ThemeG.EDSCALE, cfg.base_margin * 2.5 * ThemeG.EDSCALE
	)

	var style_button_pressed := cfg.flat_button_pressed.duplicate() as StyleBoxFlat
	_margins(style_button_pressed, cfg.base_margin, 0, cfg.base_margin, 0)

	theme.set_icon("checked", "Tree", theme.get_icon("GuiChecked", "EditorIcons"))
	theme.set_icon("checked_disabled", "Tree", theme.get_icon("GuiCheckedDisabled", "EditorIcons"))
	theme.set_icon("indeterminate", "Tree", theme.get_icon("GuiIndeterminate", "EditorIcons"))
	theme.set_icon("indeterminate_disabled", "Tree", theme.get_icon("GuiIndeterminateDisabled", "EditorIcons"))
	theme.set_icon("unchecked", "Tree", theme.get_icon("GuiUnchecked", "EditorIcons"))
	theme.set_icon("unchecked_disabled", "Tree", theme.get_icon("GuiUncheckedDisabled", "EditorIcons"))
	theme.set_icon("arrow", "Tree", theme.get_icon("GuiTreeArrowDown", "EditorIcons"))
	theme.set_icon("arrow_collapsed", "Tree", theme.get_icon("GuiTreeArrowRight", "EditorIcons"))
	theme.set_icon("arrow_collapsed_mirrored", "Tree", theme.get_icon("GuiTreeArrowLeft", "EditorIcons"))
	theme.set_icon("updown", "Tree", theme.get_icon("GuiTreeUpdown", "EditorIcons"))
	theme.set_icon("select_arrow", "Tree", theme.get_icon("GuiDropdown", "EditorIcons"))

	theme.set_stylebox("panel", "Tree", style_tree_panel)
	theme.set_stylebox("focus", "Tree", cfg.focus_style)
	theme.set_stylebox("button_pressed", "Tree", style_button_pressed)
	theme.set_stylebox("custom_button", "Tree", cfg.flat_button)
	theme.set_stylebox("custom_button_pressed", "Tree", style_button_pressed)

	theme.set_color("custom_button_font_highlight", "Tree", cfg.font_hover_color)
	theme.set_color("font_color", "Tree", cfg.font_color)
	theme.set_color("font_hovered_color", "Tree", cfg.font_hover_color)
	theme.set_color("font_hovered_dimmed_color", "Tree", cfg.font_hover_color)
	theme.set_color("font_hovered_selected_color", "Tree", cfg.mono_color_font)
	theme.set_color("font_selected_color", "Tree", cfg.mono_color_font)
	theme.set_color("font_disabled_color", "Tree", cfg.font_disabled_color)
	theme.set_color("font_outline_color", "Tree", cfg.font_outline_color)
	theme.set_color("title_button_color", "Tree", cfg.font_color)

	var tree_v_sep := (cfg.separation_margin * 0.9) if cfg.enable_touch_optimizations else pow(cfg.base_margin * 0.175 * ThemeG.EDSCALE, 3)
	theme.set_constant("v_separation", "Tree", tree_v_sep)
	theme.set_constant("h_separation", "Tree", (cfg.increased_margin + 2) * ThemeG.EDSCALE)
	theme.set_constant("guide_width", "Tree", cfg.border_width)
	theme.set_constant("item_margin", "Tree", maxf(3 * cfg.increased_margin * ThemeG.EDSCALE, 12 * ThemeG.EDSCALE))
	theme.set_constant("inner_item_margin_top", "Tree", cfg.base_margin * 0.75 * ThemeG.EDSCALE)
	theme.set_constant("inner_item_margin_bottom", "Tree", cfg.base_margin * 0.75 * ThemeG.EDSCALE)
	theme.set_constant("inner_item_margin_left", "Tree", cfg.base_margin * ThemeG.EDSCALE)
	theme.set_constant("inner_item_margin_right", "Tree", cfg.base_margin * ThemeG.EDSCALE)
	theme.set_constant("check_h_separation", "Tree", cfg.base_margin * 1.5 * ThemeG.EDSCALE)
	theme.set_constant("icon_h_separation", "Tree", cfg.base_margin * 1.5 * ThemeG.EDSCALE)
	theme.set_constant("button_margin", "Tree", cfg.base_margin * ThemeG.EDSCALE)
	theme.set_constant("dragging_unfold_wait_msec", "Tree", cfg.dragging_hover_wait_msec)
	theme.set_constant("scroll_border", "Tree", 40 * ThemeG.EDSCALE)
	theme.set_constant("scroll_speed", "Tree", 12)
	theme.set_constant("outline_size", "Tree", 0)
	theme.set_constant("scrollbar_margin_left", "Tree", 0)
	theme.set_constant("scrollbar_margin_top", "Tree", 0)
	theme.set_constant("scrollbar_margin_right", "Tree", 0)
	theme.set_constant("scrollbar_margin_bottom", "Tree", 0)
	theme.set_constant("scrollbar_h_separation", "Tree", 1 * ThemeG.EDSCALE)
	theme.set_constant("scrollbar_v_separation", "Tree", 1 * ThemeG.EDSCALE)

	var relationship_line_color := cfg.mono_color * Color(1, 1, 1, cfg.relationship_line_opacity)
	var highlight_line_color := cfg.mono_color * Color(1, 1, 1, cfg.relationship_line_opacity * 2)

	var draw_relationship_lines := 0
	var relationship_line_width := 0
	var highlighted_line_width := ceili(ThemeG.EDSCALE)
	if cfg.draw_relationship_lines == RELATIONSHIP_ALL:
		draw_relationship_lines = 1
		relationship_line_width = 1
	elif cfg.draw_relationship_lines == RELATIONSHIP_SELECTED_ONLY:
		draw_relationship_lines = 1

	theme.set_constant("draw_guides", "Tree", 0)
	theme.set_constant("draw_relationship_lines", "Tree", draw_relationship_lines == 1 and cfg.relationship_line_opacity >= 0.01)
	theme.set_constant("relationship_line_width", "Tree", relationship_line_width)
	theme.set_constant("parent_hl_line_width", "Tree", highlighted_line_width)
	theme.set_constant("children_hl_line_width", "Tree", 1)
	theme.set_constant("parent_hl_line_margin", "Tree", 3)
	theme.set_color("relationship_line_color", "Tree", relationship_line_color)
	theme.set_color("parent_hl_line_color", "Tree", highlight_line_color)
	theme.set_color("children_hl_line_color", "Tree", relationship_line_color)
	theme.set_color("drop_on_item_color", "Tree", cfg.accent_color)
	theme.set_color("drop_position_color", "Tree", cfg.mono_color * Color(1, 1, 1, 0.9))
	theme.set_color("guide_color", "Tree", Color(1, 1, 1, 0))
	theme.set_color("scroll_hint_color", "Tree", Color(0, 0, 0, 1.0 if cfg.dark_theme else 0.5))

	var style_tree_hover := cfg.flat_button_hover.duplicate() as StyleBoxFlat
	style_tree_hover.set_content_margin_all(0)
	theme.set_stylebox("hover", "Tree", style_tree_hover)
	theme.set_stylebox("button_hover", "Tree", style_tree_hover)
	theme.set_stylebox("hovered", "Tree", style_tree_hover)
	theme.set_stylebox("hovered_dimmed", "Tree", style_tree_hover)
	theme.set_stylebox("custom_button_hover", "Tree", style_tree_hover)

	var style_tree_selected := cfg.flat_button_pressed.duplicate() as StyleBoxFlat
	style_tree_selected.set_content_margin_all(0)
	theme.set_stylebox("selected", "Tree", style_tree_selected)
	theme.set_stylebox("selected_focus", "Tree", cfg.focus_style)

	var style_tree_hovered_selected := cfg.flat_button_hover_pressed.duplicate() as StyleBoxFlat
	style_tree_hovered_selected.set_content_margin_all(0)
	theme.set_stylebox("hovered_selected", "Tree", style_tree_hovered_selected)
	theme.set_stylebox("hovered_selected_focus", "Tree", cfg.focus_style)

	var style_tree_cursor := cfg.base_style.duplicate() as StyleBoxFlat
	style_tree_cursor.bg_color = cfg.mono_color * Color(1, 1, 1, 0.04)

	var style_tree_title := cfg.base_style.duplicate() as StyleBoxFlat
	style_tree_title.bg_color = cfg.surface_lower_color
	style_tree_title.border_color = Color(cfg.surface_lower_color, 0)
	style_tree_title.set_border_width(SIDE_LEFT, ceili(ThemeG.EDSCALE))
	style_tree_title.set_border_width(SIDE_RIGHT, ceili(ThemeG.EDSCALE))

	theme.set_stylebox("cursor", "Tree", style_tree_cursor)
	theme.set_stylebox("cursor_unfocused", "Tree", style_tree_cursor)
	theme.set_stylebox("title_button_normal", "Tree", style_tree_title)
	theme.set_stylebox("title_button_hover", "Tree", style_tree_title)
	theme.set_stylebox("title_button_pressed", "Tree", style_tree_title)

	var style_project_list_hover := cfg.flat_button_hover.duplicate() as StyleBoxFlat
	style_project_list_hover.bg_color = _get_base_color(cfg, -0.2, 0.75)
	style_project_list_hover.set_content_margin_all(0)

	var style_project_list_selected := style_project_list_hover.duplicate() as StyleBoxFlat
	style_project_list_selected.bg_color = _get_base_color(cfg, -1.0, 0.75)

	var style_project_list_hover_pressed := style_project_list_selected.duplicate() as StyleBoxFlat
	style_project_list_hover_pressed.bg_color = _get_base_color(cfg, -1.2, 0.75)

	theme.set_stylebox("hovered", "ProjectList", style_project_list_hover)
	theme.set_stylebox("selected", "ProjectList", style_project_list_selected)
	theme.set_stylebox("hover_pressed", "ProjectList", style_project_list_hover_pressed)
	theme.set_stylebox("focus", "ProjectList", cfg.focus_style)
	theme.set_color("font_color", "ProjectList", cfg.font_color)
	theme.set_color("guide_color", "ProjectList", Color(1, 1, 1, 0))

	var style_itemlist_bg := cfg.base_style.duplicate() as StyleBoxFlat
	style_itemlist_bg.set_content_margin_all(cfg.base_margin * 2 * ThemeG.EDSCALE)
	var style_itemlist_cursor := cfg.base_style.duplicate() as StyleBoxFlat
	style_itemlist_cursor.bg_color = cfg.mono_color * Color(1, 1, 1, 0.04)

	theme.set_stylebox("panel", "ItemList", style_itemlist_bg)
	theme.set_stylebox("focus", "ItemList", cfg.focus_style)
	theme.set_stylebox("cursor", "ItemList", style_itemlist_cursor)
	theme.set_stylebox("cursor_unfocused", "ItemList", style_itemlist_cursor)
	theme.set_stylebox("selected_focus", "ItemList", cfg.focus_style)
	theme.set_stylebox("selected", "ItemList", cfg.flat_button_pressed)
	theme.set_stylebox("hovered", "ItemList", cfg.flat_button_hover)
	theme.set_stylebox("hovered_selected", "ItemList", cfg.flat_button_hover_pressed)
	theme.set_stylebox("hovered_selected_focus", "ItemList", cfg.focus_style)
	theme.set_color("font_color", "ItemList", cfg.font_color)
	theme.set_color("font_hovered_color", "ItemList", cfg.font_hover_color)
	theme.set_color("font_hovered_selected_color", "ItemList", cfg.font_hover_pressed_color)
	theme.set_color("font_selected_color", "ItemList", cfg.font_pressed_color)
	theme.set_color("font_outline_color", "ItemList", cfg.font_outline_color)
	theme.set_color("guide_color", "ItemList", Color(1, 1, 1, 0))
	theme.set_color("scroll_hint_color", "ItemList", Color(0, 0, 0, 1.0 if cfg.dark_theme else 0.5))
	theme.set_constant("v_separation", "ItemList", cfg.base_margin * 1.5 * ThemeG.EDSCALE)
	theme.set_constant("h_separation", "ItemList", (cfg.increased_margin + 2) * ThemeG.EDSCALE)
	theme.set_constant("icon_margin", "ItemList", (cfg.increased_margin + 2) * ThemeG.EDSCALE)
	theme.set_constant("line_separation", "ItemList", cfg.separation_margin)
	theme.set_constant("outline_size", "ItemList", 0)

	# TabBar and TabContainer.
	var style_tab_selected := cfg.base_style.duplicate() as StyleBoxFlat
	_margins(style_tab_selected, 
		cfg.base_margin * 4 * ThemeG.EDSCALE, cfg.base_margin * 2.1 * ThemeG.EDSCALE,
		cfg.base_margin * 4 * ThemeG.EDSCALE, cfg.base_margin * 2.1 * ThemeG.EDSCALE
	)
	style_tab_selected.set_corner_radius(CORNER_TOP_LEFT, cfg.corner_radius * ThemeG.EDSCALE)
	style_tab_selected.set_corner_radius(CORNER_TOP_RIGHT, cfg.corner_radius * ThemeG.EDSCALE)
	style_tab_selected.set_corner_radius(CORNER_BOTTOM_LEFT, 0)
	style_tab_selected.set_corner_radius(CORNER_BOTTOM_RIGHT, 0)

	var style_tab_focus := style_tab_selected.duplicate() as StyleBoxFlat
	style_tab_focus.bg_color = cfg.base_color
	style_tab_focus.border_color = cfg.accent_color

	var style_tab_unselected := style_tab_selected.duplicate() as StyleBoxFlat
	style_tab_unselected.bg_color = cfg.surface_lowest_color
	style_tab_unselected.set_border_width_all(0)

	var style_tab_hovered := style_tab_unselected.duplicate() as StyleBoxFlat
	style_tab_hovered.bg_color = cfg.surface_base_color * Color(1, 1, 1, 0.6)

	var drop_mark_color := cfg.dark_color_2.lerp(cfg.accent_color, 0.75)

	var style_tabbar_background := cfg.base_style.duplicate() as StyleBoxFlat
	style_tabbar_background.bg_color = cfg.surface_lowest_color
	style_tabbar_background.set_corner_radius(CORNER_BOTTOM_LEFT, 0)
	style_tabbar_background.set_corner_radius(CORNER_BOTTOM_RIGHT, 0)
	_margins(style_tabbar_background, 0, 0, cfg.base_margin * 0.25 * ThemeG.EDSCALE, 0)

	theme.set_stylebox("tabbar_background", "TabContainer", style_tabbar_background)
	theme.set_stylebox("panel", "TabContainer", cfg.tab_container_style)
	theme.set_stylebox("tab_selected", "TabContainer", style_tab_selected)
	theme.set_stylebox("tab_hovered", "TabContainer", style_tab_hovered)
	theme.set_stylebox("tab_unselected", "TabContainer", style_tab_unselected)
	theme.set_stylebox("tab_disabled", "TabContainer", style_tab_unselected)
	theme.set_stylebox("tab_focus", "TabContainer", cfg.focus_style)
	theme.set_stylebox("tab_selected", "TabBar", style_tab_selected)
	theme.set_stylebox("tab_hovered", "TabBar", style_tab_hovered)
	theme.set_stylebox("tab_unselected", "TabBar", style_tab_unselected)
	theme.set_stylebox("tab_disabled", "TabBar", style_tab_unselected)
	theme.set_stylebox("tab_focus", "TabBar", cfg.focus_style)
	theme.set_stylebox("button_pressed", "TabBar", cfg.panel_container_style)
	theme.set_stylebox("button_highlight", "TabBar", cfg.panel_container_style)

	theme.set_color("font_selected_color", "TabContainer", cfg.font_color)
	theme.set_color("font_hovered_color", "TabContainer", cfg.font_hover_color)
	theme.set_color("font_unselected_color", "TabContainer", cfg.font_secondary_color)
	theme.set_color("font_disabled_color", "TabContainer", cfg.font_disabled_color * Color(1, 1, 1, 0.55))
	theme.set_color("font_outline_color", "TabContainer", cfg.font_outline_color)
	theme.set_color("font_selected_color", "TabBar", cfg.font_color)
	theme.set_color("font_hovered_color", "TabBar", cfg.font_hover_color)
	theme.set_color("font_unselected_color", "TabBar", cfg.font_secondary_color)
	theme.set_color("font_disabled_color", "TabBar", cfg.font_disabled_color * Color(1, 1, 1, 0.55))
	theme.set_color("font_outline_color", "TabBar", cfg.font_outline_color)
	theme.set_color("drop_mark_color", "TabContainer", drop_mark_color)
	theme.set_color("drop_mark_color", "TabBar", drop_mark_color)
	theme.set_color("icon_selected_color", "TabContainer", cfg.icon_normal_color)
	theme.set_color("icon_hovered_color", "TabContainer", cfg.icon_hover_color)
	theme.set_color("icon_unselected_color", "TabContainer", cfg.icon_secondary_color)
	theme.set_color("icon_disabled_color", "TabContainer", cfg.icon_disabled_color * Color(1, 1, 1, 0.55))
	theme.set_color("icon_selected_color", "TabBar", cfg.icon_normal_color)
	theme.set_color("icon_hovered_color", "TabBar", cfg.icon_hover_color)
	theme.set_color("icon_unselected_color", "TabBar", cfg.icon_secondary_color)
	theme.set_color("icon_disabled_color", "TabBar", cfg.icon_disabled_color * Color(1, 1, 1, 0.55))

	theme.set_icon("menu", "TabContainer", theme.get_icon("GuiTabMenu", "EditorIcons"))
	theme.set_icon("menu_highlight", "TabContainer", theme.get_icon("GuiTabMenuHl", "EditorIcons"))
	theme.set_icon("close", "TabBar", theme.get_icon("GuiClose", "EditorIcons"))
	theme.set_icon("increment", "TabContainer", theme.get_icon("GuiScrollArrowRight", "EditorIcons"))
	theme.set_icon("decrement", "TabContainer", theme.get_icon("GuiScrollArrowLeft", "EditorIcons"))
	theme.set_icon("increment", "TabBar", theme.get_icon("GuiScrollArrowRight", "EditorIcons"))
	theme.set_icon("decrement", "TabBar", theme.get_icon("GuiScrollArrowLeft", "EditorIcons"))
	theme.set_icon("increment_highlight", "TabBar", theme.get_icon("GuiScrollArrowRightHl", "EditorIcons"))
	theme.set_icon("decrement_highlight", "TabBar", theme.get_icon("GuiScrollArrowLeftHl", "EditorIcons"))
	theme.set_icon("increment_highlight", "TabContainer", theme.get_icon("GuiScrollArrowRightHl", "EditorIcons"))
	theme.set_icon("decrement_highlight", "TabContainer", theme.get_icon("GuiScrollArrowLeftHl", "EditorIcons"))
	theme.set_icon("drop_mark", "TabContainer", theme.get_icon("GuiTabDropMark", "EditorIcons"))
	theme.set_icon("drop_mark", "TabBar", theme.get_icon("GuiTabDropMark", "EditorIcons"))

	theme.set_constant("side_margin", "TabContainer", 0)
	theme.set_constant("outline_size", "TabContainer", 0)
	theme.set_constant("h_separation", "TabBar", 4 * ThemeG.EDSCALE)
	theme.set_constant("outline_size", "TabBar", 0)
	theme.set_constant("hover_switch_wait_msec", "TabBar", cfg.dragging_hover_wait_msec)

	# Separators.
	var style_h_separator := ThemeG.make_line_stylebox(cfg.separator_color, roundi(2 * ThemeG.EDSCALE), cfg.base_margin * -1 * ThemeG.EDSCALE, cfg.base_margin * -1 * ThemeG.EDSCALE)
	theme.set_stylebox("separator", "HSeparator", style_h_separator)

	var style_v_separator := style_h_separator.duplicate() as StyleBoxLine
	style_v_separator.vertical = true
	theme.set_stylebox("separator", "VSeparator", style_v_separator)
	theme.set_constant("separation", "Separator", cfg.base_margin * 2 * ThemeG.EDSCALE)

	# LineEdit and TextEdit.
	var text_editor_style := cfg.base_style.duplicate() as StyleBoxFlat
	text_editor_style.bg_color = cfg.surface_lower_color
	_margins(text_editor_style, 
		cfg.base_margin * 2 * ThemeG.EDSCALE, ((cfg.base_margin * 0.75) + 1) * ThemeG.EDSCALE,
		cfg.base_margin * 2 * ThemeG.EDSCALE, ((cfg.base_margin * 0.75) + 1) * ThemeG.EDSCALE
	)
	if cfg.draw_extra_borders:
		text_editor_style.set_border_width_all(roundi(ThemeG.EDSCALE))
		text_editor_style.border_color = cfg.extra_border_color_1

	var text_editor_disabled_style := text_editor_style.duplicate() as StyleBoxFlat
	text_editor_disabled_style.bg_color = Color(0, 0, 0, 0.2) if cfg.dark_theme else Color(1, 1, 1, 0.5)

	theme.set_stylebox("normal", "LineEdit", text_editor_style)
	theme.set_stylebox("focus", "LineEdit", cfg.focus_style)
	theme.set_stylebox("read_only", "LineEdit", text_editor_disabled_style)
	theme.set_icon("clear", "LineEdit", theme.get_icon("GuiClose", "EditorIcons"))
	theme.set_color("font_color", "LineEdit", cfg.font_color)
	theme.set_color("font_selected_color", "LineEdit", cfg.font_pressed_color)
	theme.set_color("font_uneditable_color", "LineEdit", cfg.font_readonly_color)
	theme.set_color("font_placeholder_color", "LineEdit", cfg.font_placeholder_color)
	theme.set_color("font_outline_color", "LineEdit", cfg.font_outline_color)
	theme.set_color("caret_color", "LineEdit", cfg.font_color)
	theme.set_color("selection_color", "LineEdit", cfg.selection_color)
	theme.set_color("clear_button_color", "LineEdit", cfg.font_color)
	theme.set_color("clear_button_color_pressed", "LineEdit", cfg.accent_color)
	theme.set_constant("minimum_character_width", "LineEdit", 4)
	theme.set_constant("outline_size", "LineEdit", 0)
	theme.set_constant("caret_width", "LineEdit", 1)

	theme.set_stylebox("normal", "TextEdit", text_editor_style)
	theme.set_stylebox("focus", "TextEdit", cfg.focus_style)
	theme.set_stylebox("read_only", "TextEdit", text_editor_disabled_style)
	theme.set_icon("tab", "TextEdit", theme.get_icon("GuiTab", "EditorIcons"))
	theme.set_icon("space", "TextEdit", theme.get_icon("GuiSpace", "EditorIcons"))
	theme.set_color("font_color", "TextEdit", cfg.font_color)
	theme.set_color("font_readonly_color", "TextEdit", cfg.font_readonly_color)
	theme.set_color("font_placeholder_color", "TextEdit", cfg.font_placeholder_color)
	theme.set_color("font_outline_color", "TextEdit", cfg.font_outline_color)
	theme.set_color("caret_color", "TextEdit", cfg.font_color)
	theme.set_color("selection_color", "TextEdit", cfg.selection_color)
	theme.set_constant("line_spacing", "TextEdit", 4 * ThemeG.EDSCALE)
	theme.set_constant("outline_size", "TextEdit", 0)
	theme.set_constant("caret_width", "TextEdit", 1)

	# Containers.
	theme.set_constant("separation", "BoxContainer", cfg.separation_margin)
	theme.set_constant("separation", "HBoxContainer", cfg.separation_margin)
	theme.set_constant("separation", "VBoxContainer", cfg.separation_margin)
	theme.set_constant("margin_left", "MarginContainer", 0)
	theme.set_constant("margin_top", "MarginContainer", 0)
	theme.set_constant("margin_right", "MarginContainer", 0)
	theme.set_constant("margin_bottom", "MarginContainer", 0)
	theme.set_constant("h_separation", "GridContainer", cfg.separation_margin)
	theme.set_constant("v_separation", "GridContainer", cfg.separation_margin)
	theme.set_constant("h_separation", "FlowContainer", cfg.separation_margin)
	theme.set_constant("v_separation", "FlowContainer", cfg.separation_margin)
	theme.set_constant("h_separation", "HFlowContainer", cfg.separation_margin)
	theme.set_constant("v_separation", "HFlowContainer", cfg.separation_margin)
	theme.set_constant("h_separation", "VFlowContainer", cfg.separation_margin)
	theme.set_constant("v_separation", "VFlowContainer", cfg.separation_margin)

	theme.set_icon("h_grabber", "SplitContainer", theme.get_icon("GuiHsplitter", "EditorIcons"))
	theme.set_icon("v_grabber", "SplitContainer", theme.get_icon("GuiVsplitter", "EditorIcons"))
	theme.set_icon("grabber", "VSplitContainer", theme.get_icon("GuiVsplitter", "EditorIcons"))
	theme.set_icon("grabber", "HSplitContainer", theme.get_icon("GuiHsplitter", "EditorIcons"))
	theme.set_constant("separation", "SplitContainer", cfg.base_margin * 0.75 * ThemeG.EDSCALE)
	theme.set_constant("separation", "HSplitContainer", cfg.base_margin * 0.75 * ThemeG.EDSCALE)
	theme.set_constant("separation", "VSplitContainer", cfg.base_margin * 0.75 * ThemeG.EDSCALE)
	theme.set_constant("autohide", "SplitContainer", 1)
	theme.set_constant("autohide", "HSplitContainer", 1)
	theme.set_constant("autohide", "VSplitContainer", 1)
	theme.set_constant("minimum_grab_thickness", "SplitContainer", cfg.base_margin * 2 * ThemeG.EDSCALE)
	theme.set_constant("minimum_grab_thickness", "HSplitContainer", cfg.base_margin * 2 * ThemeG.EDSCALE)
	theme.set_constant("minimum_grab_thickness", "VSplitContainer", cfg.base_margin * 2 * ThemeG.EDSCALE)
	theme.set_constant("v_separation", "GridContainer", roundi(cfg.widget_margin.y - 2 * ThemeG.EDSCALE))

	var foldable_container_title := ThemeG.make_flat_stylebox(cfg.dark_color_1.darkened(0.125), cfg.base_margin, cfg.base_margin, cfg.base_margin, cfg.base_margin)
	foldable_container_title.set_corner_radius(CORNER_BOTTOM_LEFT, 0)
	foldable_container_title.set_corner_radius(CORNER_BOTTOM_RIGHT, 0)
	theme.set_stylebox("title_panel", "FoldableContainer", foldable_container_title)
	var foldable_container_hover := ThemeG.make_flat_stylebox(cfg.dark_color_1.lerp(cfg.base_color, 0.4), cfg.base_margin, cfg.base_margin, cfg.base_margin, cfg.base_margin)
	foldable_container_hover.set_corner_radius(CORNER_BOTTOM_LEFT, 0)
	foldable_container_hover.set_corner_radius(CORNER_BOTTOM_RIGHT, 0)
	theme.set_stylebox("title_hover_panel", "FoldableContainer", foldable_container_hover)
	theme.set_stylebox("title_collapsed_panel", "FoldableContainer", ThemeG.make_flat_stylebox(cfg.dark_color_1.darkened(0.125), cfg.base_margin, cfg.base_margin, cfg.base_margin, cfg.base_margin))
	theme.set_stylebox("title_collapsed_hover_panel", "FoldableContainer", ThemeG.make_flat_stylebox(cfg.dark_color_1.lerp(cfg.base_color, 0.4), cfg.base_margin, cfg.base_margin, cfg.base_margin, cfg.base_margin))
	var foldable_container_panel := ThemeG.make_flat_stylebox(cfg.dark_color_1, cfg.base_margin, cfg.base_margin, cfg.base_margin, cfg.base_margin)
	foldable_container_panel.set_corner_radius(CORNER_TOP_LEFT, 0)
	foldable_container_panel.set_corner_radius(CORNER_TOP_RIGHT, 0)
	theme.set_stylebox("panel", "FoldableContainer", foldable_container_panel)
	theme.set_stylebox("focus", "FoldableContainer", cfg.focus_style)
	theme.set_font("font", "FoldableContainer", theme.get_font("font", "HeaderSmall"))
	theme.set_font_size("font_size", "FoldableContainer", theme.get_font_size("font_size", "HeaderSmall"))
	theme.set_color("font_color", "FoldableContainer", cfg.font_color)
	theme.set_color("hover_font_color", "FoldableContainer", cfg.font_hover_color)
	theme.set_color("collapsed_font_color", "FoldableContainer", cfg.font_pressed_color)
	theme.set_color("font_outline_color", "FoldableContainer", cfg.font_outline_color)
	theme.set_icon("expanded_arrow", "FoldableContainer", theme.get_icon("GuiTreeArrowDown", "EditorIcons"))
	theme.set_icon("expanded_arrow_mirrored", "FoldableContainer", theme.get_icon("GuiArrowUp", "EditorIcons"))
	theme.set_icon("folded_arrow", "FoldableContainer", theme.get_icon("GuiTreeArrowRight", "EditorIcons"))
	theme.set_icon("folded_arrow_mirrored", "FoldableContainer", theme.get_icon("GuiTreeArrowLeft", "EditorIcons"))
	theme.set_constant("outline_size", "FoldableContainer", 0)
	theme.set_constant("h_separation", "FoldableContainer", cfg.separation_margin)

	# Window and dialogs.
	theme.set_stylebox("embedded_border", "Window", cfg.window_style)
	theme.set_stylebox("embedded_unfocused_border", "Window", cfg.window_style)
	theme.set_color("title_color", "Window", cfg.font_color)
	theme.set_icon("close", "Window", theme.get_icon("GuiClose", "EditorIcons"))
	theme.set_icon("close_pressed", "Window", theme.get_icon("GuiClose", "EditorIcons"))
	theme.set_constant("close_h_offset", "Window", 22 * ThemeG.EDSCALE)
	theme.set_constant("close_v_offset", "Window", 20 * ThemeG.EDSCALE)
	theme.set_constant("title_height", "Window", 24 * ThemeG.EDSCALE)
	theme.set_constant("resize_margin", "Window", 4 * ThemeG.EDSCALE)
	theme.set_font("title_font", "Window", theme.get_font("title", "EditorFonts"))
	theme.set_font_size("title_font_size", "Window", theme.get_font_size("title_size", "EditorFonts"))

	theme.set_stylebox("panel", "AcceptDialog", cfg.dialog_style)
	theme.set_constant("buttons_separation", "AcceptDialog", 8 * ThemeG.EDSCALE)
	theme.set_constant("buttons_min_width", "AcceptDialog", cfg.dialogs_buttons_min_size.x * ThemeG.EDSCALE)
	theme.set_constant("buttons_min_height", "AcceptDialog", cfg.dialogs_buttons_min_size.y * ThemeG.EDSCALE)

	theme.set_icon("folder", "FileDialog", theme.get_icon("Folder", "EditorIcons"))
	theme.set_icon("file", "FileDialog", theme.get_icon("File", "EditorIcons"))
	theme.set_icon("folder_thumbnail", "FileDialog", theme.get_icon("FolderBigThumb", "EditorIcons"))
	theme.set_icon("file_thumbnail", "FileDialog", theme.get_icon("FileBigThumb", "EditorIcons"))
	theme.set_icon("parent_folder", "FileDialog", theme.get_icon("ArrowUp", "EditorIcons"))
	theme.set_icon("back_folder", "FileDialog", theme.get_icon("Back", "EditorIcons"))
	theme.set_icon("forward_folder", "FileDialog", theme.get_icon("Forward", "EditorIcons"))
	theme.set_icon("reload", "FileDialog", theme.get_icon("Reload", "EditorIcons"))
	theme.set_icon("toggle_hidden", "FileDialog", theme.get_icon("GuiVisibilityVisible", "EditorIcons"))
	theme.set_icon("toggle_filename_filter", "FileDialog", theme.get_icon("FilenameFilter", "EditorIcons"))
	theme.set_icon("thumbnail_mode", "FileDialog", theme.get_icon("FileThumbnail", "EditorIcons"))
	theme.set_icon("list_mode", "FileDialog", theme.get_icon("FileList", "EditorIcons"))
	theme.set_icon("sort", "FileDialog", theme.get_icon("Sort", "EditorIcons"))
	theme.set_icon("favorite", "FileDialog", theme.get_icon("Favorites", "EditorIcons"))
	theme.set_icon("favorite_up", "FileDialog", theme.get_icon("MoveUp", "EditorIcons"))
	theme.set_icon("favorite_down", "FileDialog", theme.get_icon("MoveDown", "EditorIcons"))
	theme.set_icon("create_folder", "FileDialog", theme.get_icon("FolderCreate", "EditorIcons"))
	theme.set_icon("menu_copy_path", "FileDialog", theme.get_icon("ActionCopy", "EditorIcons"))
	theme.set_icon("menu_delete", "FileDialog", theme.get_icon("Remove", "EditorIcons"))
	theme.set_icon("menu_refresh", "FileDialog", theme.get_icon("Reload", "EditorIcons"))
	theme.set_icon("menu_new_folder", "FileDialog", theme.get_icon("Folder", "EditorIcons"))
	theme.set_icon("menu_show_in_file_manager", "FileDialog", theme.get_icon("Filesystem", "EditorIcons"))
	theme.set_icon("menu_open_bundle", "FileDialog", theme.get_icon("FolderBrowse", "EditorIcons"))
	theme.set_color("folder_icon_color", "FileDialog", (Color(1, 1, 1) if cfg.dark_icon_and_font else Color(4.25, 4.25, 4.25)).lerp(cfg.accent_color, 0.7))
	theme.set_color("file_disabled_color", "FileDialog", cfg.font_disabled_color)
	theme.set_constant("thumbnail_size", "EditorFileDialog", cfg.thumb_size)

	theme.set_stylebox("panel", "PopupDialog", cfg.dialog_style)

	var style_popup_menu := cfg.base_style.duplicate() as StyleBoxFlat
	style_popup_menu.bg_color = cfg.surface_popup_color
	style_popup_menu.set_content_margin_all(cfg.popup_margin)
	style_popup_menu.set_corner_radius_all(0)
	if cfg.draw_extra_borders:
		style_popup_menu.set_border_width_all(roundi(ThemeG.EDSCALE))
		style_popup_menu.border_color = cfg.extra_border_color_2
	theme.set_stylebox("panel", "PopupMenu", style_popup_menu)

	var style_popup_hover := cfg.flat_button_hover.duplicate() as StyleBoxFlat
	style_popup_hover.bg_color = _get_base_color(cfg, -0.5, 0.75)
	theme.set_stylebox("hover", "PopupMenu", style_popup_hover)

	var style_popup_separator := ThemeG.make_line_stylebox(
		cfg.mono_color * Color(1, 1, 1, 0.075 if cfg.dark_theme else 0.125),
		roundi(2 * ThemeG.EDSCALE), cfg.base_margin * -2 * ThemeG.EDSCALE, cfg.base_margin * -2 * ThemeG.EDSCALE
	)
	theme.set_stylebox("separator", "PopupMenu", style_popup_separator)
	theme.set_stylebox("labeled_separator_left", "PopupMenu", style_popup_separator)
	theme.set_stylebox("labeled_separator_right", "PopupMenu", style_popup_separator)

	theme.set_color("font_color", "PopupMenu", cfg.font_color)
	theme.set_color("font_hover_color", "PopupMenu", cfg.font_hover_color)
	theme.set_color("font_accelerator_color", "PopupMenu", cfg.font_disabled_color)
	theme.set_color("font_disabled_color", "PopupMenu", cfg.font_disabled_color)
	theme.set_color("font_separator_color", "PopupMenu", cfg.font_disabled_color)
	theme.set_color("font_outline_color", "PopupMenu", cfg.font_outline_color)
	theme.set_icon("checked", "PopupMenu", theme.get_icon("GuiChecked", "EditorIcons"))
	theme.set_icon("unchecked", "PopupMenu", theme.get_icon("GuiUnchecked", "EditorIcons"))
	theme.set_icon("radio_checked", "PopupMenu", theme.get_icon("GuiRadioChecked", "EditorIcons"))
	theme.set_icon("radio_unchecked", "PopupMenu", theme.get_icon("GuiRadioUnchecked", "EditorIcons"))
	theme.set_icon("checked_disabled", "PopupMenu", theme.get_icon("GuiCheckedDisabled", "EditorIcons"))
	theme.set_icon("unchecked_disabled", "PopupMenu", theme.get_icon("GuiUncheckedDisabled", "EditorIcons"))
	theme.set_icon("radio_checked_disabled", "PopupMenu", theme.get_icon("GuiRadioCheckedDisabled", "EditorIcons"))
	theme.set_icon("radio_unchecked_disabled", "PopupMenu", theme.get_icon("GuiRadioUncheckedDisabled", "EditorIcons"))
	theme.set_icon("submenu", "PopupMenu", theme.get_icon("ArrowRight", "EditorIcons"))
	theme.set_icon("submenu_mirrored", "PopupMenu", theme.get_icon("ArrowLeft", "EditorIcons"))
	theme.set_icon("search", "PopupMenu", theme.get_icon("Search", "EditorIcons"))
	theme.set_constant("h_separation", "PopupMenu", cfg.base_margin * 1.75 * ThemeG.EDSCALE)
	var v_sep: float = (12.0 if cfg.enable_touch_optimizations else cfg.base_margin * 1.75) * ThemeG.EDSCALE
	theme.set_constant("v_separation", "PopupMenu", v_sep)
	theme.set_constant("search_bar_separation", "PopupMenu", v_sep)
	theme.set_constant("outline_size", "PopupMenu", 0)
	theme.set_constant("item_start_padding", "PopupMenu", cfg.popup_margin)
	theme.set_constant("item_end_padding", "PopupMenu", cfg.popup_margin)

	# Sliders and scrollbars.
	var empty_icon := ImageTexture.new()

	var grabber_style := cfg.base_style.duplicate() as StyleBoxFlat
	grabber_style.bg_color = cfg.mono_color * Color(1, 1, 1, 0.225)
	var grabber_hl_style := cfg.base_style.duplicate() as StyleBoxFlat
	grabber_hl_style.bg_color = cfg.mono_color * Color(1, 1, 1, 0.5)

	var scroll_margin := (10 if cfg.enable_touch_optimizations else 3) * ThemeG.EDSCALE

	var h_scroll_style := cfg.base_empty_style.duplicate() as StyleBoxEmpty
	_margins(h_scroll_style, 0, scroll_margin, 0, scroll_margin)
	theme.set_stylebox("scroll", "HScrollBar", h_scroll_style)
	theme.set_stylebox("scroll_focus", "HScrollBar", cfg.focus_style)
	theme.set_stylebox("grabber", "HScrollBar", grabber_style)
	theme.set_stylebox("grabber_highlight", "HScrollBar", grabber_hl_style)
	theme.set_stylebox("grabber_pressed", "HScrollBar", grabber_hl_style)
	theme.set_constant("padding_top", "HScrollBar", cfg.base_margin * ThemeG.EDSCALE)
	theme.set_constant("padding_bottom", "HScrollBar", cfg.base_margin * ThemeG.EDSCALE)

	var v_scroll_style := cfg.base_empty_style.duplicate() as StyleBoxEmpty
	_margins(v_scroll_style, scroll_margin, 0, scroll_margin, 0)
	theme.set_stylebox("scroll", "VScrollBar", v_scroll_style)
	theme.set_stylebox("scroll_focus", "VScrollBar", cfg.focus_style)
	theme.set_stylebox("grabber", "VScrollBar", grabber_style)
	theme.set_stylebox("grabber_highlight", "VScrollBar", grabber_hl_style)
	theme.set_stylebox("grabber_pressed", "VScrollBar", grabber_hl_style)
	theme.set_constant("padding_left", "VScrollBar", cfg.base_margin * ThemeG.EDSCALE)
	theme.set_constant("padding_right", "VScrollBar", cfg.base_margin * ThemeG.EDSCALE)

	for scrollbar_type: String in ["HScrollBar", "VScrollBar"]:
		theme.set_icon("increment", scrollbar_type, empty_icon)
		theme.set_icon("increment_highlight", scrollbar_type, empty_icon)
		theme.set_icon("increment_pressed", scrollbar_type, empty_icon)
		theme.set_icon("decrement", scrollbar_type, empty_icon)
		theme.set_icon("decrement_highlight", scrollbar_type, empty_icon)
		theme.set_icon("decrement_pressed", scrollbar_type, empty_icon)

	var background_margin := maxi(2, cfg.base_margin / 2)

	var style_h_slider := cfg.base_style.duplicate() as StyleBoxFlat
	style_h_slider.bg_color = cfg.mono_color_inv * Color(1, 1, 1, 0.35)
	_margins(style_h_slider, 0, 2 * ThemeG.EDSCALE, 0, 2 * ThemeG.EDSCALE)

	theme.set_icon("grabber_highlight", "HSlider", theme.get_icon("GuiSliderGrabberHl", "EditorIcons"))
	theme.set_icon("grabber", "HSlider", theme.get_icon("GuiSliderGrabber", "EditorIcons"))
	theme.set_stylebox("slider", "HSlider", style_h_slider)
	theme.set_stylebox("grabber_area", "HSlider", ThemeG.make_flat_stylebox(cfg.contrast_color_1, 0, background_margin, 0, background_margin, cfg.corner_radius))
	theme.set_stylebox("grabber_area_highlight", "HSlider", ThemeG.make_flat_stylebox(cfg.contrast_color_1, 0, background_margin, 0, background_margin))
	theme.set_constant("center_grabber", "HSlider", 0)
	theme.set_constant("grabber_offset", "HSlider", 0)

	var style_v_slider := style_h_slider.duplicate() as StyleBoxFlat
	_margins(style_v_slider, 2 * ThemeG.EDSCALE, 0, 2 * ThemeG.EDSCALE, 0)
	theme.set_icon("grabber", "VSlider", theme.get_icon("GuiSliderGrabber", "EditorIcons"))
	theme.set_icon("grabber_highlight", "VSlider", theme.get_icon("GuiSliderGrabberHl", "EditorIcons"))
	theme.set_stylebox("slider", "VSlider", style_v_slider)
	theme.set_stylebox("grabber_area", "VSlider", ThemeG.make_flat_stylebox(cfg.contrast_color_1, background_margin, 0, background_margin, 0, cfg.corner_radius))
	theme.set_stylebox("grabber_area_highlight", "VSlider", ThemeG.make_flat_stylebox(cfg.contrast_color_1, background_margin, 0, background_margin, 0))
	theme.set_constant("center_grabber", "VSlider", 0)
	theme.set_constant("grabber_offset", "VSlider", 0)

	# Labels.
	var rich_text_style := cfg.base_style.duplicate() as StyleBoxFlat
	rich_text_style.bg_color = cfg.surface_low_color
	rich_text_style.set_content_margin_all(cfg.base_margin * 2 * ThemeG.EDSCALE)
	theme.set_stylebox("normal", "RichTextLabel", rich_text_style)
	theme.set_stylebox("focus", "RichTextLabel", ThemeG.make_empty_stylebox())
	theme.set_color("default_color", "RichTextLabel", cfg.font_color)
	theme.set_color("font_shadow_color", "RichTextLabel", Color(1, 1, 1, 0))
	theme.set_color("font_outline_color", "RichTextLabel", cfg.font_outline_color)
	theme.set_color("selection_color", "RichTextLabel", cfg.selection_color)
	theme.set_constant("shadow_offset_x", "RichTextLabel", 1 * ThemeG.EDSCALE)
	theme.set_constant("shadow_offset_y", "RichTextLabel", 1 * ThemeG.EDSCALE)
	theme.set_constant("shadow_outline_size", "RichTextLabel", 1 * ThemeG.EDSCALE)
	theme.set_constant("outline_size", "RichTextLabel", 0)

	var label_style := cfg.base_empty_style.duplicate() as StyleBoxEmpty
	_margins(label_style, 
		cfg.base_margin * 2 * ThemeG.EDSCALE, cfg.base_margin * ThemeG.EDSCALE,
		cfg.base_margin * 2 * ThemeG.EDSCALE, cfg.base_margin * ThemeG.EDSCALE
	)
	theme.set_stylebox("normal", "Label", label_style)
	theme.set_stylebox("focus", "Label", cfg.focus_style)
	theme.set_color("font_color", "Label", cfg.font_color)
	theme.set_color("font_shadow_color", "Label", Color(1, 1, 1, 0))
	theme.set_color("font_outline_color", "Label", cfg.font_outline_color)
	theme.set_constant("shadow_offset_x", "Label", 1 * ThemeG.EDSCALE)
	theme.set_constant("shadow_offset_y", "Label", 1 * ThemeG.EDSCALE)
	theme.set_constant("shadow_outline_size", "Label", 1 * ThemeG.EDSCALE)
	theme.set_constant("line_spacing", "Label", 3 * ThemeG.EDSCALE)
	theme.set_constant("outline_size", "Label", 0)

	theme.set_type_variation("LabelNoMargin", "Label")
	theme.set_stylebox("normal", "LabelNoMargin", cfg.base_empty_style)

	theme.set_type_variation("LabelNoMarginVertical", "Label")
	var no_v_margin_style := label_style.duplicate() as StyleBoxEmpty
	no_v_margin_style.set_content_margin(SIDE_TOP, 0)
	no_v_margin_style.set_content_margin(SIDE_BOTTOM, 0)
	theme.set_stylebox("normal", "LabelNoMarginVertical", no_v_margin_style)

	# SpinBox.
	theme.set_icon("updown", "SpinBox", empty_icon)
	theme.set_icon("up", "SpinBox", theme.get_icon("GuiSpinboxUp", "EditorIcons"))
	theme.set_icon("up_hover", "SpinBox", theme.get_icon("GuiSpinboxUp", "EditorIcons"))
	theme.set_icon("up_pressed", "SpinBox", theme.get_icon("GuiSpinboxUp", "EditorIcons"))
	theme.set_icon("up_disabled", "SpinBox", theme.get_icon("GuiSpinboxUp", "EditorIcons"))
	theme.set_icon("down", "SpinBox", theme.get_icon("GuiSpinboxDown", "EditorIcons"))
	theme.set_icon("down_hover", "SpinBox", theme.get_icon("GuiSpinboxDown", "EditorIcons"))
	theme.set_icon("down_pressed", "SpinBox", theme.get_icon("GuiSpinboxDown", "EditorIcons"))
	theme.set_icon("down_disabled", "SpinBox", theme.get_icon("GuiSpinboxDown", "EditorIcons"))
	theme.set_stylebox("up_background", "SpinBox", ThemeG.make_empty_stylebox())
	theme.set_stylebox("up_background_hovered", "SpinBox", cfg.button_style_hover)
	theme.set_stylebox("up_background_pressed", "SpinBox", cfg.button_style_pressed)
	theme.set_stylebox("up_background_disabled", "SpinBox", ThemeG.make_empty_stylebox())
	theme.set_stylebox("down_background", "SpinBox", ThemeG.make_empty_stylebox())
	theme.set_stylebox("down_background_hovered", "SpinBox", cfg.button_style_hover)
	theme.set_stylebox("down_background_pressed", "SpinBox", cfg.button_style_pressed)
	theme.set_stylebox("down_background_disabled", "SpinBox", ThemeG.make_empty_stylebox())
	theme.set_color("up_icon_modulate", "SpinBox", cfg.icon_normal_color)
	theme.set_color("up_hover_icon_modulate", "SpinBox", cfg.icon_hover_color)
	theme.set_color("up_pressed_icon_modulate", "SpinBox", cfg.icon_pressed_color)
	theme.set_color("up_disabled_icon_modulate", "SpinBox", cfg.icon_disabled_color)
	theme.set_color("down_icon_modulate", "SpinBox", cfg.icon_normal_color)
	theme.set_color("down_hover_icon_modulate", "SpinBox", cfg.icon_hover_color)
	theme.set_color("down_pressed_icon_modulate", "SpinBox", cfg.icon_pressed_color)
	theme.set_color("down_disabled_icon_modulate", "SpinBox", cfg.icon_disabled_color)
	theme.set_stylebox("field_and_buttons_separator", "SpinBox", ThemeG.make_empty_stylebox())
	theme.set_stylebox("up_down_buttons_separator", "SpinBox", ThemeG.make_empty_stylebox())
	theme.set_constant("buttons_vertical_separation", "SpinBox", 0)
	theme.set_constant("field_and_buttons_separation", "SpinBox", 2)
	theme.set_constant("buttons_width", "SpinBox", 16)
	theme.set_constant("set_min_buttons_width_from_icons", "SpinBox", 1)

	# ProgressBar.
	var progress_bar_style := cfg.base_style.duplicate() as StyleBoxFlat
	progress_bar_style.bg_color = cfg.surface_lowest_color
	progress_bar_style.set_expand_margin(SIDE_TOP, cfg.base_margin * 0.5 * ThemeG.EDSCALE)
	progress_bar_style.set_expand_margin(SIDE_BOTTOM, cfg.base_margin * 0.5 * ThemeG.EDSCALE)
	progress_bar_style.set_content_margin_all(cfg.base_margin * ThemeG.EDSCALE)
	if cfg.draw_extra_borders:
		progress_bar_style.set_border_width_all(roundi(ThemeG.EDSCALE))
		progress_bar_style.border_color = cfg.extra_border_color_2

	var progress_fill_style := progress_bar_style.duplicate() as StyleBoxFlat
	progress_fill_style.bg_color = cfg.button_normal_color
	if cfg.draw_extra_borders:
		progress_fill_style.border_color = cfg.extra_border_color_1
	theme.set_stylebox("background", "ProgressBar", progress_bar_style)
	theme.set_stylebox("fill", "ProgressBar", progress_fill_style)
	theme.set_color("font_color", "ProgressBar", cfg.font_color)
	theme.set_color("font_outline_color", "ProgressBar", cfg.font_outline_color)
	theme.set_constant("outline_size", "ProgressBar", 0)

	theme.set_type_variation("PopupProgressBar", "ProgressBar")
	var popup_progress_bar_style := progress_bar_style.duplicate() as StyleBoxFlat
	popup_progress_bar_style.bg_color = _get_base_color(cfg, 0.4, 0.9)
	var popup_progress_fill_style := progress_fill_style.duplicate() as StyleBoxFlat
	popup_progress_fill_style.bg_color = _get_base_color(cfg, -1.6, 0.9)
	theme.set_stylebox("background", "PopupProgressBar", popup_progress_bar_style)
	theme.set_stylebox("fill", "PopupProgressBar", popup_progress_fill_style)

	# ColorPicker.
	var circle_style_focus := cfg.base_style.duplicate() as StyleBoxFlat
	circle_style_focus.border_color = cfg.mono_color * Color(1, 1, 1, 0.3)
	circle_style_focus.draw_center = false
	circle_style_focus.set_corner_radius_all(256 * ThemeG.EDSCALE)
	circle_style_focus.corner_detail = int(32 * ThemeG.EDSCALE)
	theme.set_constant("margin", "ColorPicker", cfg.base_margin)
	theme.set_constant("sv_width", "ColorPicker", 256 * ThemeG.EDSCALE)
	theme.set_constant("sv_height", "ColorPicker", 256 * ThemeG.EDSCALE)
	theme.set_constant("h_width", "ColorPicker", 30 * ThemeG.EDSCALE)
	theme.set_constant("label_width", "ColorPicker", 10 * ThemeG.EDSCALE)
	theme.set_constant("center_slider_grabbers", "ColorPicker", 1)
	theme.set_stylebox("sample_focus", "ColorPicker", cfg.focus_style)
	theme.set_stylebox("picker_focus_rectangle", "ColorPicker", cfg.focus_style)
	theme.set_stylebox("picker_focus_circle", "ColorPicker", circle_style_focus)
	theme.set_color("focused_not_editing_cursor_color", "ColorPicker", cfg.highlight_color)
	theme.set_icon("menu_option", "ColorPicker", theme.get_icon("GuiTabMenuHl", "EditorIcons"))
	theme.set_icon("expanded_arrow", "ColorPicker", theme.get_icon("GuiTreeArrowDown", "EditorIcons"))
	theme.set_icon("folded_arrow", "ColorPicker", theme.get_icon("GuiTreeArrowRight", "EditorIcons"))
	theme.set_icon("screen_picker", "ColorPicker", theme.get_icon("ColorPick", "EditorIcons"))
	theme.set_icon("shape_circle", "ColorPicker", theme.get_icon("PickerShapeCircle", "EditorIcons"))
	theme.set_icon("shape_rect", "ColorPicker", theme.get_icon("PickerShapeRectangle", "EditorIcons"))
	theme.set_icon("shape_rect_wheel", "ColorPicker", theme.get_icon("PickerShapeRectangleWheel", "EditorIcons"))
	theme.set_icon("add_preset", "ColorPicker", theme.get_icon("Add", "EditorIcons"))
	theme.set_icon("sample_bg", "ColorPicker", theme.get_icon("GuiMiniCheckerboard", "EditorIcons"))
	theme.set_icon("sample_revert", "ColorPicker", theme.get_icon("Reload", "EditorIcons"))
	theme.set_icon("overbright_indicator", "ColorPicker", theme.get_icon("OverbrightIndicator", "EditorIcons"))
	theme.set_icon("bar_arrow", "ColorPicker", theme.get_icon("ColorPickerBarArrow", "EditorIcons"))
	theme.set_icon("picker_cursor", "ColorPicker", theme.get_icon("PickerCursor", "EditorIcons"))
	theme.set_icon("picker_cursor_bg", "ColorPicker", theme.get_icon("PickerCursorBg", "EditorIcons"))
	theme.set_icon("color_script", "ColorPicker", theme.get_icon("Script", "EditorIcons"))
	theme.set_icon("color_copy", "ColorPicker", theme.get_icon("ActionCopy", "EditorIcons"))
	theme.set_icon("bg", "ColorPickerButton", theme.get_icon("GuiMiniCheckerboard", "EditorIcons"))
	theme.set_stylebox("preset_fg", "ColorPresetButton", ThemeG.make_flat_stylebox(Color(1, 1, 1), 2, 2, 2, 2, 2))
	theme.set_icon("preset_bg", "ColorPresetButton", theme.get_icon("GuiMiniCheckerboard", "EditorIcons"))
	theme.set_icon("overbright_indicator", "ColorPresetButton", theme.get_icon("OverbrightIndicator", "EditorIcons"))


static func _populate_editor_styles(theme: Theme, cfg: Cfg) -> void:
	# Project manager.
	var style_project_list := cfg.base_style.duplicate() as StyleBoxFlat
	style_project_list.bg_color = cfg.surface_low_color
	theme.set_stylebox("panel_container", "ProjectManager", cfg.foreground_panel)
	theme.set_stylebox("project_list", "ProjectManager", style_project_list)
	theme.set_stylebox("quick_settings_panel", "ProjectManager", style_project_list)
	theme.set_stylebox("search_panel", "ProjectManager", style_project_list)
	theme.set_constant("sidebar_button_icon_separation", "ProjectManager", int(6 * ThemeG.EDSCALE))
	theme.set_icon("browse_folder", "ProjectManager", theme.get_icon("FolderBrowse", "EditorIcons"))
	theme.set_icon("browse_file", "ProjectManager", theme.get_icon("FileBrowse", "EditorIcons"))

	theme.set_type_variation("ProjectTagButton", "Button")
	var tag := cfg.button_style.duplicate() as StyleBoxFlat
	tag.set_border_width_all(0)
	tag.set_corner_radius(CORNER_TOP_LEFT, 0)
	tag.set_corner_radius(CORNER_BOTTOM_LEFT, 0)
	tag.set_corner_radius(CORNER_TOP_RIGHT, 4)
	tag.set_corner_radius(CORNER_BOTTOM_RIGHT, 4)
	theme.set_stylebox("normal", "ProjectTagButton", tag)

	tag = cfg.button_style_hover.duplicate() as StyleBoxFlat
	tag.set_border_width_all(0)
	tag.set_corner_radius(CORNER_TOP_LEFT, 0)
	tag.set_corner_radius(CORNER_BOTTOM_LEFT, 0)
	tag.set_corner_radius(CORNER_TOP_RIGHT, 4)
	tag.set_corner_radius(CORNER_BOTTOM_RIGHT, 4)
	theme.set_stylebox("hover", "ProjectTagButton", tag)

	tag = cfg.button_style_pressed.duplicate() as StyleBoxFlat
	tag.set_border_width_all(0)
	tag.set_corner_radius(CORNER_TOP_LEFT, 0)
	tag.set_corner_radius(CORNER_BOTTOM_LEFT, 0)
	tag.set_corner_radius(CORNER_TOP_RIGHT, 4)
	tag.set_corner_radius(CORNER_BOTTOM_RIGHT, 4)
	theme.set_stylebox("pressed", "ProjectTagButton", tag)

	# Editor background.
	var background_color := cfg.surface_lowest_color
	theme.set_color("background", "Editor", background_color)
	var style_bg := cfg.base_style.duplicate() as StyleBoxFlat
	style_bg.bg_color = background_color
	style_bg.set_content_margin_all(0)
	style_bg.set_corner_radius_all(0)
	theme.set_stylebox("Background", "EditorStyles", style_bg)

	var editor_panel_foreground := cfg.base_style.duplicate() as StyleBoxFlat
	editor_panel_foreground.set_corner_radius_all(0)
	theme.set_stylebox("PanelForeground", "EditorStyles", editor_panel_foreground)
	theme.set_stylebox("Focus", "EditorStyles", cfg.focus_style)

	var style_widget_focus_viewport := cfg.base_style.duplicate() as StyleBoxFlat
	style_widget_focus_viewport.set_corner_radius_all(0)
	style_widget_focus_viewport.set_border_width_all(2)
	style_widget_focus_viewport.border_color = cfg.mono_color * Color(1, 1, 1, 0.07)
	style_widget_focus_viewport.draw_center = false
	theme.set_stylebox("FocusViewport", "EditorStyles", style_widget_focus_viewport)

	theme.set_stylebox("panel", "ScrollContainer", cfg.base_empty_style)
	theme.set_stylebox("focus", "ScrollContainer", cfg.focus_style)
	theme.set_color("scroll_hint_vertical_color", "ScrollContainer", Color(0, 0, 0, 1.0 if cfg.dark_theme else 0.5))
	theme.set_color("scroll_hint_horizontal_color", "ScrollContainer", Color(0, 0, 0, 1.0 if cfg.dark_theme else 0.5))

	var style_content_panel_vp := cfg.content_panel_style.duplicate() as StyleBoxFlat
	_margins(style_content_panel_vp, cfg.border_width * 2, cfg.base_margin * ThemeG.EDSCALE, cfg.border_width * 2, cfg.border_width * 2)
	theme.set_stylebox("Content", "EditorStyles", style_content_panel_vp)

	# Asset library.
	theme.set_stylebox("bg", "AssetLib", ThemeG.make_empty_stylebox())
	theme.set_stylebox("panel", "AssetLib", cfg.content_panel_style)
	theme.set_color("status_color", "AssetLib", Color(0.5, 0.5, 0.5))
	theme.set_icon("dismiss", "AssetLib", theme.get_icon("Close", "EditorIcons"))

	theme.set_color("string_color", "CodeEdit", Color(1, 0.93, 0.63) if cfg.dark_theme else Color(0.6, 0.42, 0))
