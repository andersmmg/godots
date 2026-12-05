class_name AssetLibSortOptionButton
extends OptionButton


signal changed 

const LEGACY_SORTS := [
	{"text": "Recently Updated", "sort": "updated", "reverse": false},
	{"text": "Least Recently Updated", "sort": "updated", "reverse": true},
	{"text": "Name (A-Z)", "sort": "name", "reverse": false},
	{"text": "Name (Z-A)", "sort": "name", "reverse": true},
	{"text": "License (A-Z)", "sort": "cost", "reverse": false},
	{"text": "License (Z-A)", "sort": "cost", "reverse": true},
]

const STORE_SORTS := [
	{"text": "Relevance", "store_sort": "relevance"},
	{"text": "Updated (Newest First)", "store_sort": "updated_desc"},
	{"text": "Updated (Oldest First)", "store_sort": "updated_asc"},
	{"text": "Reviews (Highest Score First)", "store_sort": "reviews_desc"},
	{"text": "Reviews (Lowest Score First)", "store_sort": "reviews_asc"},
	{"text": "Created (Newest First)", "store_sort": "created_desc"},
	{"text": "Created (Oldest First)", "store_sort": "created_asc"},
]

var _api := AssetLib.Api.LEGACY


func _init() -> void:
	item_selected.connect(func(_idx: int) -> void: changed.emit())
	_rebuild()


func set_api(api: AssetLib.Api) -> void:
	if api == _api and item_count > 0:
		return
	_api = api
	_rebuild()


func fill_params(params: AssetLib.Params) -> void:
	var el: Dictionary = get_selected_metadata()
	if el.is_empty():
		return
	if _api == AssetLib.Api.STORE:
		params.store_sort = el["store_sort"]
	else:
		params.sort = el["sort"]
		params.reverse = el["reverse"]


func _rebuild() -> void:
	var previous: Variant = get_selected_metadata()
	var previous_text := ""
	if previous is Dictionary:
		previous_text = _entry_text(previous as Dictionary)
	
	clear()
	var data := STORE_SORTS if _api == AssetLib.Api.STORE else LEGACY_SORTS
	for entry: Dictionary in data:
		add_item(tr(_entry_text(entry)))
		set_item_metadata(item_count - 1, entry)
	
	for i in item_count:
		if get_item_text(i) == tr(previous_text):
			select(i)
			return
	select(0)


func _entry_text(entry: Dictionary) -> String:
	return entry["text"]


func _on_fetch_disable() -> void:
	disabled = true


func _on_fetch_enable() -> void:
	disabled = false
