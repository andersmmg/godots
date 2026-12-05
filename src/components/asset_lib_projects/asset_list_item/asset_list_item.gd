class_name AssetListItemView
extends HBoxContainer

const DEFAULT_MIN_SIZE_X = 390
const THUMBNAIL_SIZE = Vector2i(114, 64)

signal title_pressed(item: AssetLib.Item)
signal category_pressed(item: AssetLib.Item)
signal author_pressed(item: AssetLib.Item)

@onready var _title := %Title as LinkButton
@onready var _category := %Category as LinkButton
@onready var _author := %Author as LinkButton
@onready var _cost := %Cost as Label
@onready var _rating := %Rating as Label
@onready var _icon := %Icon as TextureRect


var _original_title_text: String
var _item: AssetLib.Item
var _is_hovering := false


func _init() -> void:
	custom_minimum_size = Vector2i(DEFAULT_MIN_SIZE_X, 100) * Config.EDSCALE
	add_theme_constant_override("separation", 15 * Config.EDSCALE)


func _ready() -> void:
	_icon.custom_minimum_size = THUMBNAIL_SIZE * Config.EDSCALE
	_icon.texture = get_theme_icon("ProjectIconLoading", "EditorIcons")
	_category.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5))
	_author.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5))
	_cost.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5))
	_rating.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5))

	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rating.mouse_filter = Control.MOUSE_FILTER_IGNORE
	(_title.get_parent() as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_set_hovering(is_visible_in_tree() and get_global_rect().has_point(get_global_mouse_position()))


func _gui_input(event: InputEvent) -> void:
	var mb := event as InputEventMouseButton
	if mb != null and mb.button_index == MOUSE_BUTTON_LEFT and mb.is_pressed():
		title_pressed.emit(_item)


func _draw() -> void:
	if _is_hovering:
		draw_style_box(get_theme_stylebox("hover", "Tree"), Rect2(Vector2.ZERO, size))


func _set_hovering(value: bool) -> void:
	if value == _is_hovering:
		return
	_is_hovering = value
	queue_redraw()


func init(item: AssetLib.Item, images: RemoteImageSrc.I) -> void:
	_item = item
	_title.text = item.title
	_category.text = item.category
	_author.text = item.author
	_cost.text = item.cost

	_rating.visible = item.rating > 0
	_rating.text = "★ %d" % item.rating
	_rating.tooltip_text = tr("Review Score")

	_original_title_text = item.title

	_title.pressed.connect(func() -> void:
		title_pressed.emit(item)
	)
	_category.pressed.connect(func() -> void:
		category_pressed.emit(item)
	)
	_author.pressed.connect(func() -> void:
		author_pressed.emit(item)
	)

	images.async_load_img(item.icon_url, _set_icon)
	clamp_width(DEFAULT_MIN_SIZE_X)


func _set_icon(tex: Texture2D) -> void:
	var image := tex.get_image()
	if image == null or image.is_empty():
		_icon.texture = tex
		return

	# keep aspect ratio but scale to fit because new store thums are wide
	var target := Vector2(THUMBNAIL_SIZE) * Config.EDSCALE
	var scale_ratio := minf(
		target.x / float(image.get_width()),
		target.y / float(image.get_height())
	)
	if scale_ratio < 1.0:
		image.resize(
			roundi(image.get_width() * scale_ratio),
			roundi(image.get_height() * scale_ratio),
			Image.INTERPOLATE_LANCZOS
		)
	_icon.texture = ImageTexture.create_from_image(image)


func get_icon_texture() -> Texture2D:
	return _icon.texture


func clamp_width(max_width: int) -> void:
	var _title_font: Font = _title.get_theme_font("font")
	var text_pixel_width := _title_font.get_string_size(_original_title_text).x * Config.EDSCALE

	var full_text := _original_title_text
	_title.tooltip_text = full_text

	if text_pixel_width > max_width:
		# Truncate title text to within the current column width.
		var max_length := max_width / (text_pixel_width / full_text.length())
		var truncated_text := full_text.left(max_length - 3) + "..."
		_title.text = truncated_text
