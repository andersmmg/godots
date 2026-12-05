class_name AssetCategoryOptionButton
extends OptionButton


signal changed


var _src: Src


func init(src: Src) -> void:
	_src = src


func _init() -> void:
	item_selected.connect(func(_idx: Variant) -> void: changed.emit())
	add_item(tr("All"), 0)


func async_load_items(url: String, api: AssetLib.Api) -> Array[String]:
	var errors: Array[String] = []
	clear()
	add_item(tr("All"), 0)
	set_item_metadata(0, {})
	var categories := await _src.async_load(url, api, errors)
	for category: Dictionary in categories:
		add_item(tr(category.name as String), item_count)
		set_item_metadata(item_count - 1, category)
	return errors


func get_selected_category_id() -> int:
	var meta: Variant = get_selected_metadata()
	if not (meta is Dictionary):
		return 0
	var id: int = (meta as Dictionary).get("id", 0)
	return id


func get_selected_tag() -> String:
	var meta: Variant = get_selected_metadata()
	if not meta is Dictionary:
		return ""
	return (meta as Dictionary).get("slug", "")


func fill_params(params: AssetLib.Params) -> void:
	params.category = get_selected_category_id()
	var tag := get_selected_tag()
	if tag.is_empty():
		params.tags = []
	else:
		params.tags = PackedStringArray([tag])


func _on_fetch_disable() -> void:
	disabled = true


func _on_fetch_enable() -> void:
	disabled = false


func force_select_by_label(opt_label: String) -> void:
	for i in item_count:
		if get_item_text(i) == tr(opt_label):
			select(i)
			changed.emit()


class Src:
	func async_load(url: String, api: AssetLib.Api, errors: Array[String]=[]) -> Array[Dictionary]:
		return []


class SrcRemote extends Src:
	func async_load(url: String, api: AssetLib.Api, errors: Array[String]=[]) -> Array[Dictionary]:
		var result: Array[Dictionary] = []
		if api == AssetLib.Api.STORE:
			var tags_response := HttpClient.Response.new(await HttpClient.async_http_get(
				url.path_join("tags/?featured_only=true")
			))
			var tags_info := tags_response.to_response_info(url)
			if tags_info.error_text:
				errors.append(tags_info.error_text)
			var tags: Variant = tags_response.to_json()
			if tags is Array:
				for tag: Variant in tags as Array:
					if not tag is Dictionary:
						continue
					result.append({
						"id": 0,
						"slug": (tag as Dictionary).get("slug", ""),
						"name": (tag as Dictionary).get("display_name", ""),
					})
			return result
		
		var response := HttpClient.Response.new(await HttpClient.async_http_get(
			url.path_join("configure?type=project")
		))
		var info := response.to_response_info(url)
		if info.error_text:
			errors.append(info.error_text)
		var json: Variant = response.to_json()
		if not json is Dictionary:
			return result
		var categories: Variant = (json as Dictionary).get("categories", [])
		if categories is Array:
			for category: Variant in categories as Array:
				if not category is Dictionary:
					continue
				result.append({
					"id": (category as Dictionary).get("id", 0),
					"slug": "",
					"name": (category as Dictionary).get("name", ""),
				})
		return result
