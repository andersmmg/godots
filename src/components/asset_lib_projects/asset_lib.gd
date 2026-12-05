class_name AssetLib

## which API the repository uses
enum Api {
	## https://github.com/godotengine/godot-asset-library/blob/master/API.md
	LEGACY,
	## https://store.godotengine.org/api/v1/redoc
	STORE,
}


static func api_from_url(url: String) -> Api:
	var normalized := url.strip_edges().trim_suffix("/").to_lower()
	if normalized.contains("asset-library"):
		return Api.LEGACY
	if normalized.contains("store.godotengine.org") or normalized.ends_with("/api/v1"):
		return Api.STORE
	return Api.LEGACY


class Params:
	# any|addon|project
	var type: String = "project":
		set(value): 
			assert(value in ["any", "addon", "project"])
			type = value
	
	# legacy category id
	var category: int = 0
	
	# store tag slugs
	var tags: PackedStringArray = []
	
	# official|community|testing
	var support: PackedStringArray = ["official", "community"]:
		set(value):
			for el in value:
				assert(el in ["official", "community", "testing"])
			support = value
	
	# raw search text
	var filter_raw: String = ""
	
	# encoded search text to be used in URL 
	var filter: String:
		get: return filter_raw.strip_edges().uri_encode()

	# submitter username
	var user: String = ""
	
	# license
	var cost := ""
	
	# store license type filters
	var licenses: PackedStringArray = []
	
	# (major).(minor).(patch)
	var godot_version: String = ""
	
	# number 1…500
	var max_results: int = 40
	
	#(number, pages to skip)
	var page: int = 0
	
	# rating|cost|name|updated
	var sort: String = "updated":
		set(value): 
			assert(value in ["rating", "cost", "name", "updated"])
			sort = value
	
	var reverse := false
	
	# relevance|updated_desc|updated_asc|reviews_desc|reviews_asc|created_desc|created_asc
	var store_sort: String = "relevance":
		set(value):
			assert(value in [
				"relevance", "updated_desc", "updated_asc", "reviews_desc", 
				"reviews_asc", "created_desc", "created_asc"
			])
			store_sort = value
	
	# store only
	var stable_only := false


static func params_to_search(params: Params) -> String:
	var scalar := func(n: String, p:Variant = null) -> _UrlSearchParamBase: return _UrlSearchParamScalar.new(n, p)
	var array := func(n: String, p:Variant = null) -> _UrlSearchParamBase: return _UrlSearchParamArray.new(n, p)
	
	var parts := [
		scalar.call("type"),
		_UrlSearchParamCategory.new(),
		array.call("support"),
		scalar.call("filter"),
		scalar.call("user"),
		scalar.call("cost"),
		scalar.call("godot_version"),
		scalar.call("max_results"),
		scalar.call("page"),
		scalar.call("sort"),
		_UrlSearchParamReverse.new()
	]
	
	var result := "?"
	for part: _IUrlSearchParam in parts:
		result = part.join(result, params)
	return result


static func legacy_parse_items(json: Dictionary) -> Items:
	var result: Array[Item] = []
	for el: Dictionary in json.get('result', []):
		result.append(Item.new(el))
	json.result = result
	return Items.new(json)


static func store_parse_items(json: Dictionary, params: Params) -> Items:
	var page_len: int = params.max_results if params != null else 40
	var total := _to_int(json.get("count", 0))
	var result: Array[Item] = []
	var hits: Variant = json.get("hits", [])
	if hits is Array:
		for hit: Variant in hits as Array:
			if not hit is Dictionary:
				continue
			var asset: Variant = (hit as Dictionary).get("asset")
			if asset is Dictionary:
				result.append(Item.new(store_parse_asset(asset as Dictionary)))
	var pages := maxi(1, ceili(float(total) / float(page_len)))
	return Items.new({
		"result": result,
		"page": params.page if params != null else 0,
		"pages": pages,
		"page_length": page_len,
		"total_items": total,
	})


static func store_parse_asset(asset: Dictionary) -> Dictionary:
	var publisher: Dictionary = asset.get("publisher", {})
	var tag_names: PackedStringArray = []
	var tag_slugs: PackedStringArray = []
	var tags: Variant = asset.get("tags", [])
	if tags is Array:
		for tag: Variant in tags as Array:
			if not tag is Dictionary:
				continue
			var display_name: String = (tag as Dictionary).get("display_name", "")
			var tag_slug: String = (tag as Dictionary).get("slug", "")
			tag_names.append(display_name)
			tag_slugs.append(tag_slug)
	
	var previews: Array[Dictionary] = []
	var media: Variant = asset.get("media", [])
	if media is Array:
		for url: Variant in media as Array:
			if not (url is String) or (url as String).is_empty():
				continue
			previews.append({"link": url, "thumbnail": url})
	var video_url: String = asset.get("video_playback_url", "")
	if not video_url.is_empty():
		previews.append({
			"link": video_url, 
			"thumbnail": asset.get("video_thumbnail_url", ""), 
			"type": "video",
		})
	
	return {
		"asset_id": str(publisher.get("slug", "")) + "/" + str(asset.get("slug", "")),
		"author": publisher.get("name", ""),
		"publisher_slug": publisher.get("slug", ""),
		"verified": publisher.get("verified", false),
		"cost": asset.get("license_type", ""),
		"license_url": asset.get("license_url", ""),
		"title": asset.get("name", ""),
		"category": tag_names[0] if not tag_names.is_empty() else "",
		"tags": tag_names,
		"tag_slugs": tag_slugs,
		"description": asset.get("description", ""),
		"body_bbcode": asset.get("body_bbcode", ""),
		"icon_url": asset.get("thumbnail", ""),
		"browse_url": asset.get("store_url", ""),
		"rating": asset.get("reviews_score", 0),
		"uses_ai": asset.get("uses_ai", false),
		"source_url": asset.get("source", ""),
		"previews": previews,
	}


static func normalize_release(release: Dictionary) -> Dictionary:
	return {
		"version": release.get("version", ""),
		"download_url": release.get("download_url", ""),
		"download_hash": "",
		"changes": release.get("changes_bbcode", ""),
		"stable": release.get("stable", true),
		"min_godot_version": release.get("min_godot_version"),
		"max_godot_version": release.get("max_godot_version"),
		"size": release.get("size", 0.0),
		"created": release.get("created", ""),
	}


static func _to_int(value: Variant) -> int:
	if value is int:
		return value
	if value is float:
		var as_float: float = value
		return roundi(as_float)
	if value is String:
		var as_string: String = value
		return as_string.to_int()
	return 0


static func store_params_to_search(params: Params) -> String:
	var query := params.filter
	if not params.tags.is_empty():
		query += "%23" + (params.tags[0] as String).uri_encode()
	
	var parts: Array[String] = ["query=" + query]
	match params.type:
		"addon":
			parts.append("type=0")
		"project":
			parts.append("type=1")
	parts.append("require_release=true")
	if params.stable_only:
		parts.append("stable_only=true")
	if not params.godot_version.is_empty():
		parts.append("compatibility=" + params.godot_version.uri_encode())
	parts.append("sort=" + params.store_sort)
	for license: String in params.licenses:
		parts.append("licenses=" + license.uri_encode())
	parts.append("page=" + str(params.page + 1))
	parts.append("batch_size=" + str(params.max_results))
	return "?" + "&".join(parts)


class _IUrlSearchParam:
	func join(prev: String, params: Params) -> String:
		return utils.not_implemeted()


class _UrlSearchParamBase extends _IUrlSearchParam:
	var _name: String
	var _prop: String
	
	## prop: Optional[String]
	func _init(name: String, prop: Variant = null) -> void:
		if prop == null:
			_prop = name
		else:
			_prop = prop
		_name = name


class _UrlSearchParamScalar extends _UrlSearchParamBase:
	func join(prev: String, params: Params) -> String:
		var value: Variant = params.get(_prop)
		if value is String and value == "":
			return prev
		return prev + "&{name}={value}".format({"name": _name, "value": value})


class _UrlSearchParamArray extends _UrlSearchParamBase:
	func join(prev: String, params: Params) -> String:
		var param_value: Array = params.get(_prop)
		if len(param_value) == 0:
			return prev
		var value := "+".join(param_value)
		return prev + "&{name}={value}".format({"name": _name, "value": value})


class _UrlSearchParamReverse extends _IUrlSearchParam:
	func join(prev: String, params: Params) -> String:
		if params.reverse:
			return prev + "&reverse"
		else:
			return prev


class _UrlSearchParamCategory extends _UrlSearchParamScalar:
	func _init() -> void:
		super._init("category")
	
	func join(prev: String, params: Params) -> String:
		var value := params.get(_prop) as int
		if value == 0:
			return prev
		return super.join(prev, params)


class I:
	func api() -> Api:
		return Api.LEGACY
	
	func async_fetch(params: Params, errors: Array[String]=[]) -> Items:
		return Items.new({})

	func async_fetch_one(id: String, params: Params = null) -> Item:
		return null


class Items:
	var result: Array[Item]:
		get:
			if _data.has('result'):
				return _data.get('result')
			else:
				var default: Array[Item] = [] 
				return default
	
	var page: int:
		get: return _data.get('page', 0)
	
	var pages: int:
		get: return _data.get('pages', 0)
	
	var page_length: int:
		get: return _data.get('page_length', 0)
	
	var total_items: int:
		get: return _data.get('total_items', 0)
	
	var _data: Dictionary
	
	func _init(data: Dictionary) -> void:
		_data = data


class Factory:
	func construct(url: String) -> I:
		return I.new() 


class FactoryDefault extends Factory:
	var _req: HTTPRequest
	
	func _init(req: HTTPRequest) -> void:
		_req = req
	
	func construct(url: String) -> I:
		if AssetLib.api_from_url(url) == Api.STORE:
			return Store.new(url, _req)
		return Legacy.new(url, _req)


class Legacy extends I:
	var _url: String
	var _req: HTTPRequest
	
	func _init(url: String, req: HTTPRequest) -> void:
		_url = url
		_req = req
	
	func async_fetch(params: Params, errors: Array[String]=[]) -> Items:
		_req.cancel_request()
		var response := HttpClient.Response.new(await HttpClient.async_http_get_using(
			_req,
			_url.path_join("asset") + AssetLib.params_to_search(params),
			["Accept: application/vnd.github.v3+json"]
		))
		var info := response.to_response_info(_url)
		if info.error_text:
			errors.append(info.error_text)
		var json: Variant = response.to_json()
		if json == null:
			return Items.new({})
		return AssetLib.legacy_parse_items(json as Dictionary)

	func async_fetch_one(id: String, params: Params = null) -> Item:
		var json: Variant = utils.response_to_json(await HttpClient.async_http_get(
			_url.path_join("asset").path_join(id),
			["Accept: application/vnd.github.v3+json"]
		))
		if json == null:
			return null
		else:
			return Item.new(json as Dictionary)
	

class Store extends I:
	var _url: String
	var _req: HTTPRequest
	
	func _init(url: String, req: HTTPRequest) -> void:
		_url = url
		_req = req
	
	func api() -> Api:
		return Api.STORE
	
	func async_fetch(params: Params, errors: Array[String]=[]) -> Items:
		_req.cancel_request()
		var response := HttpClient.Response.new(await HttpClient.async_http_get_using(
			_req,
			_url.path_join("search/query/") + AssetLib.store_params_to_search(params),
			["Accept: application/json"]
		))
		var info := response.to_response_info(_url)
		if info.error_text:
			errors.append(info.error_text)
		var json: Variant = response.to_json()
		if not json is Dictionary:
			return Items.new({})
		return AssetLib.store_parse_items(json as Dictionary, params)
	
	func async_fetch_one(id: String, params: Params = null) -> Item:
		var id_parts := id.strip_edges().split("/", false)
		if id_parts.size() != 2:
			return null
		var publisher := (id_parts[0] as String).uri_encode()
		var slug := (id_parts[1] as String).uri_encode()
		
		var detail: Variant = await _async_get_json(_url.path_join("assets/") + publisher + "/" + slug + "/")
		if not detail is Dictionary:
			return null
		
		var query := ""
		if params != null and not params.godot_version.is_empty():
			query = "?compatibility=" + params.godot_version.uri_encode()
		var releases: Variant = await _async_get_json(
			_url.path_join("releases/") + publisher + "/" + slug + "/" + query
		)
		
		var data := AssetLib.store_parse_asset(detail as Dictionary)
		var normalized: Array[Dictionary] = []
		if releases is Array:
			for el: Variant in releases as Array:
				if el is Dictionary:
					normalized.append(AssetLib.normalize_release(el as Dictionary))
		data["releases"] = normalized
		if not normalized.is_empty():
			data["version_string"] = normalized[0].get("version", "")
			data["download_url"] = normalized[0].get("download_url", "")
		return Item.new(data)
	
	func _async_get_json(url: String) -> Variant:
		var response := HttpClient.Response.new(await HttpClient.async_http_get(url, ["Accept: application/json"]))
		if response.to_response_info(url).error_text:
			return null
		return response.to_json()
	



class Item:
	var _data: Dictionary
	
	## Optional String?
	var id: Variant:
		get: return _data.get("asset_id", null)

	var author: String:
		get: return _data.get("author", "")
	
	var publisher_slug: String:
		get: return _data.get("publisher_slug", "")
	
	var verified: bool:
		get: return _data.get("verified", false)
	
	var cost: String:
		get: return _data.get("cost", "")
	
	var license_url: String:
		get: return _data.get("license_url", "")

	var title: String:
		get: return _data.get("title", "")
	
	var category: String:
		get: return _data.get("category", "")
	
	var tags: PackedStringArray:
		get: return _data.get("tags", [])
	
	var tag_slugs: PackedStringArray:
		get: return _data.get("tag_slugs", [])
	
	var description: String:
		get: return _data.get("description", "")
	
	var body_bbcode: String:
		get: return _data.get("body_bbcode", "")
	
	var version_string: String:
		get: return _data.get("version_string", "")
	
	var browse_url: String:
		get: return _data.get("browse_url", "")

	var download_url: String:
		get: return _data.get("download_url", "")
	
	var download_hash: String:
		get: return _data.get("download_hash", "")
	
	var icon_url: String:
		get: return _data.get("icon_url", "")
	
	var rating: int:
		get: return _data.get("rating", 0)
	
	var uses_ai: bool:
		get: return _data.get("uses_ai", false)
	
	var source_url: String:
		get: return _data.get("source_url", "")
	
	var releases: Array[ItemRelease]:
		get:
			var result: Array[ItemRelease] = []
			if _data.has("releases"):
				for x: Dictionary in _data.get("releases", []):
					result.append(ItemRelease.new(x))
				return result
			if not version_string.is_empty() or not download_url.is_empty():
				result.append(ItemRelease.new({
					"version": version_string,
					"download_url": download_url,
					"download_hash": download_hash,
				}))
			for x: Dictionary in _data.get("previous_versions", []):
				result.append(ItemRelease.new(x))
			return result
	
	var previews: Array[ItemPreview]:
		get:
			var result: Array[ItemPreview] = []
			for x: Dictionary in _data.get("previews", []):
				result.append(ItemPreview.new(x))
			return result

	func _init(data: Dictionary) -> void:
		_data = data
	
	func with_release(release: ItemRelease) -> Item:
		var data := _data.duplicate(true)
		data["version_string"] = release.version
		data["download_url"] = release.download_url
		data["download_hash"] = release.download_hash
		return Item.new(data)


class ItemRelease:
	var _data: Dictionary
	
	var version: String:
		get: return _data.get("version", _data.get("version_string", ""))
	
	var download_url: String:
		get: return _data.get("download_url", "")
	
	var download_hash: String:
		get: return _data.get("download_hash", "")
	
	## BBCode
	var changes: String:
		get: return _data.get("changes", "")
	
	var stable: bool:
		get: return _data.get("stable", true)
	
	var min_godot_version: String:
		get: return _str_or_empty(_data.get("min_godot_version", _data.get("godot_version")))
	
	var max_godot_version: String:
		get: return _str_or_empty(_data.get("max_godot_version"))
	
	## megabytes
	var size: float:
		get: return _data.get("size", 0.0)
	
	var created: String:
		get: return _data.get("created", "")
	
	func _init(data: Dictionary) -> void:
		_data = data
	
	func _str_or_empty(value: Variant) -> String:
		return "" if value == null else str(value)


class ItemPreview:
	var _data: Dictionary
	
	var link: String:
		get: return _data.get("link", "")

	var thumbnail: String:
		get: return _data.get("thumbnail", "")

	var is_video: bool:
		get: return _data.get("type", "") == "video"

	func _init(data: Dictionary) -> void:
		_data = data
