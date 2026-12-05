class_name AssetLibItemDetailsDialog
extends ConfirmationDialog

signal download_requested(item: AssetLib.Item, icon: Texture2D)

@onready var _asset_list_item := %AssetListItem as AssetListItemView
@onready var _description_label := %DescriptionLabel as AssetLibDetailsDescriptionLabel
@onready var _preview := %Preview as TextureRect
@onready var _preview_bg := %PreviewBg as PanelContainer
@onready var _previews_container := %PreviewsContainer as HBoxContainer
@onready var _version_option := %VersionOption as OptionButton
@onready var _store_page_button := %StorePageButton as Button
@onready var _tabs := %Tabs as TabContainer
@onready var _changelog_label := %ChangelogLabel as RichTextLabel

var _item_id: String
var _asset_lib: AssetLib.I
var _images_src: RemoteImageSrc.I
var _params: AssetLib.Params
var _item: AssetLib.Item


func init(
	item_id: String,
	asset_lib: AssetLib.I,
	images: RemoteImageSrc.I,
	params: AssetLib.Params = null
) -> void:
	_item_id = item_id
	_asset_lib = asset_lib
	_images_src = images
	_params = params


func _ready() -> void:
	_description_label.add_theme_constant_override("line_separation", roundi(5 * Config.EDSCALE))
	min_size = Vector2(1100, 600) * Config.EDSCALE

	_preview.custom_minimum_size = Vector2(640, 345) * Config.EDSCALE
	_preview_bg.custom_minimum_size = Vector2(640, 101) * Config.EDSCALE

	_tabs.set_tab_title(0, tr("Description"))
	_tabs.set_tab_title(1, tr("Changelog"))

	_store_page_button.icon = get_theme_icon("ExternalLink", "EditorIcons")
	_store_page_button.disabled = true

	_version_option.item_selected.connect(_on_version_selected)
	confirmed.connect(_async_download)
	get_ok_button().disabled = true

	var item := await _asset_lib.async_fetch_one(_item_id, _params)
	if item == null:
		return
	get_ok_button().disabled = false
	_configure(item)


func _configure(item: AssetLib.Item) -> void:
	_item = item
	_asset_list_item.init(item, _images_src)
	_description_label.configure(item)
	title = item.title

	_populate_versions(item)

	_store_page_button.disabled = item.browse_url.is_empty()
	if not item.browse_url.is_empty():
		_store_page_button.pressed.connect(func() -> void: OS.shell_open(item.browse_url))

	var first_preview_selected := false
	for preview in item.previews:
		var btn := add_preview(preview)
		if not first_preview_selected and not preview.is_video:
			first_preview_selected = true
			_handle_btn_pressed.bind(preview, btn).call_deferred()


func _populate_versions(item: AssetLib.Item) -> void:
	_version_option.clear()
	for release in item.releases:
		var label := release.version if not release.version.is_empty() else tr("Latest")
		if not release.stable:
			label += " (" + tr("Unstable") + ")"
		_version_option.add_item(label)
		_version_option.set_item_metadata(_version_option.item_count - 1, release)
	if _version_option.item_count == 0:
		_version_option.add_item(tr("No releases"))
		_version_option.disabled = true
	get_ok_button().disabled = _version_option.item_count == 0
	_version_option.select(0)
	_show_release(_selected_release())


func _selected_release() -> AssetLib.ItemRelease:
	var meta: Variant = _version_option.get_selected_metadata()
	if not (meta is AssetLib.ItemRelease):
		return null
	return meta as AssetLib.ItemRelease


func _on_version_selected(_index: int) -> void:
	_show_release(_selected_release())


func _show_release(release: AssetLib.ItemRelease) -> void:
	_changelog_label.clear()
	if release == null:
		_changelog_label.append_text("[i]" + tr("No changelog provided for this version.") + "[/i]")
		return

	var header := "[b]%s[/b]" % (release.version if not release.version.is_empty() else tr("Latest"))
	var meta: Array[String] = []
	if not release.created.is_empty():
		meta.append(release.created)
	if release.size > 0:
		meta.append("%.1f MB" % release.size)
	if not release.min_godot_version.is_empty():
		meta.append(tr("Godot %s+") % release.min_godot_version)
	if not meta.is_empty():
		header += "  [color=#808080]%s[/color]" % " · ".join(meta)
	_changelog_label.append_text(header + "\n\n")

	if release.changes.is_empty():
		_changelog_label.append_text("[i]" + tr("No changelog provided for this version.") + "[/i]")
	else:
		_changelog_label.append_text(release.changes)


func _async_download() -> void:
	var release := _selected_release()
	if release == null or _item == null:
		return

	if _asset_lib.api() == AssetLib.Api.STORE:
		# store download links are signed and expire
		var fresh := await _asset_lib.async_fetch_one(_item_id, _params)
		if fresh != null and not fresh.releases.is_empty():
			var fresh_release := _find_release(fresh, release.version)
			_item = fresh
			release = fresh_release if fresh_release != null else fresh.releases[0]

	download_requested.emit(_item.with_release(release), _asset_list_item.get_icon_texture())


func _find_release(item: AssetLib.Item, version: String) -> AssetLib.ItemRelease:
	for release in item.releases:
		if release.version == version:
			return release
	return null


func add_preview(item: AssetLib.ItemPreview) -> Button:
	var btn := Button.new()
	btn.icon = get_theme_icon("ThumbnailWait", "EditorIcons")
	btn.toggle_mode = true
	btn.pressed.connect(_handle_btn_pressed.bind(item, btn))
	_previews_container.add_child(btn)
	_images_src.async_load_img(item.thumbnail, func(tex: Texture2D) -> void:
		if not item.is_video:
			if tex is ImageTexture:
				utils.fit_height(85 * Config.EDSCALE, tex.get_size(), func(new_size: Vector2i) -> void:
					(tex as ImageTexture).set_size_override(new_size)
				)
			btn.icon = tex
		else:
			var overlay := get_theme_icon("PlayOverlay", "EditorIcons").get_image()
			var tex_image: Image = tex.get_image()
			if tex_image == null:
				tex_image = get_theme_icon("FileBrokenBigThumb", "EditorIcons").get_image()
			utils.fit_height(85 * Config.EDSCALE, tex_image.get_size(), func(new_size: Vector2i) -> void:
				tex_image.resize(new_size.x, new_size.y, Image.INTERPOLATE_LANCZOS)
			)
			var thumbnail := tex_image.duplicate() as Image
			var overlay_pos := Vector2i(
				(thumbnail.get_width() - overlay.get_width()) / 2,
				(thumbnail.get_height() - overlay.get_height()) / 2
			)
			thumbnail.convert(Image.FORMAT_RGBA8)
			thumbnail.blend_rect(overlay, overlay.get_used_rect(), overlay_pos)
			btn.icon = ImageTexture.create_from_image(thumbnail)
			btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	)
	return btn


func _handle_btn_pressed(item: AssetLib.ItemPreview, btn: Button) -> void:
	for child in _previews_container.get_children():
		child.set("button_pressed", false)
	btn.button_pressed = true
	if item.is_video:
		OS.shell_open(item.link)
	else:
		_images_src.async_load_img(item.link, func(tex: Texture2D) -> void:
			if tex is ImageTexture:
				utils.fit_height(397 * Config.EDSCALE, tex.get_size(), func(new_size: Vector2i) -> void:
					(tex as ImageTexture).set_size_override(new_size)
				)
			_preview.texture = tex
		)


func _notification(what: int) -> void:
	if what == NOTIFICATION_THEME_CHANGED and is_node_ready():
		_preview_bg.add_theme_stylebox_override("panel", get_theme_stylebox("normal", "TextEdit"))
