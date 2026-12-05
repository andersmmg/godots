class_name GodotNewsItemView
extends HBoxListItem

const THUMBNAIL_SIZE = Vector2(160, 90)

@onready var _icon := %Icon as TextureRect
@onready var _title := %Title as LinkButton
@onready var _meta := %Meta as Label
@onready var _summary := %Summary as Label

var _link := ""


func _init() -> void:
	custom_minimum_size = Vector2(0, (THUMBNAIL_SIZE.y + 20) * Config.EDSCALE)
	add_theme_constant_override("separation", 15 * Config.EDSCALE)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL


func _ready() -> void:
	super._ready()
	_icon.custom_minimum_size = THUMBNAIL_SIZE * Config.EDSCALE
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_meta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_summary.mouse_filter = Control.MOUSE_FILTER_IGNORE
	(_title.get_parent() as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE

	_meta.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5))
	_summary.add_theme_color_override("font_color", Color(0.75, 0.75, 0.75))
	_title.underline = LinkButton.UNDERLINE_MODE_ON_HOVER

	clicked.connect(_open)
	_title.pressed.connect(_open)


func init(article: Dictionary, images: RemoteImageSrc.I) -> void:
	_link = article.get("link", "") as String
	_title.text = article.get("title", "") as String
	_title.tooltip_text = _link

	_summary.text = article.get("summary", "") as String
	_summary.visible = not _summary.text.is_empty()

	var meta_parts: Array[String] = []
	for key: String in ["category", "date", "author"]:
		var value := article.get(key, "") as String
		if not value.is_empty():
			meta_parts.append(value)
	_meta.text = " · ".join(meta_parts)

	var image_url := article.get("image", "") as String
	if image_url.is_empty() or images == null:
		_icon.hide()
	else:
		images.async_load_img(image_url, _set_icon)


func _open() -> void:
	if not _link.is_empty():
		OS.shell_open(_link)


func _set_icon(tex: Texture2D) -> void:
	var image := tex.get_image()
	if image == null or image.is_empty():
		_icon.texture = tex
		return

	var target := THUMBNAIL_SIZE * Config.EDSCALE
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
