class_name AssetLibProjectsSiteOptionButton
extends OptionButton

signal site_selected

const STORE_SITE = "https://store.godotengine.org/api/v1"
const LEGACY_SITE = "https://godotengine.org/asset-library/api"
const default_repositories := {
	"Godot Asset Store (Official)": STORE_SITE,
	"godotengine.org (Legacy)": LEGACY_SITE,
}


func _init() -> void:
	item_selected.connect(func(_idx: int) -> void: 
		site_selected.emit()
	)
	_update_options()


func _on_fetch_disable() -> void:
	disabled = true


func _on_fetch_enable() -> void:
	disabled = false


func enable() -> void:
	disabled = false


func _update_options() -> void:
	clear()
	var repositories := default_repositories.duplicate()
	for key: String in ["asset_store/available_urls", "asset_library/available_urls"]:
		var configured: Variant = Config.editor_settings_proxy_get(key, {})
		if configured is Dictionary:
			repositories.merge(configured as Dictionary, true)
	var idx := 0
	for key: String in repositories.keys():
		add_item(key)
		set_item_metadata(idx, repositories[key])
		idx += 1


func get_selected_site() -> String:
	if get_selected_id() == -1:
		return STORE_SITE
	return get_selected_metadata()
