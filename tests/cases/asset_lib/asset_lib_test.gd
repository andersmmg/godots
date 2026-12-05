class_name AssetLibTests
extends GdUnitTestSuite

const LIST_ITEM_SCENE := preload("res://src/components/asset_lib_projects/asset_list_item/asset_list_item.tscn")


func test_api_detection() -> void:
	assert_int(AssetLib.api_from_url("https://store.godotengine.org/api/v1")).is_equal(AssetLib.Api.STORE)
	assert_int(AssetLib.api_from_url("https://store.godotengine.org/api/v1/")).is_equal(AssetLib.Api.STORE)
	assert_int(AssetLib.api_from_url("https://godotengine.org/asset-library/api")).is_equal(AssetLib.Api.LEGACY)
	assert_int(AssetLib.api_from_url("https://example.com/asset-library/api")).is_equal(AssetLib.Api.LEGACY)


func test_legacy_params_to_search() -> void:
	var p := AssetLib.Params.new()
	p.type = "project"
	p.category = 3
	p.support = ["community"]
	p.filter_raw = "2d game"
	p.godot_version = "4.5"
	p.max_results = 40
	p.page = 2
	p.sort = "rating"
	p.reverse = true
	
	assert_str(AssetLib.params_to_search(p)).is_equal(
		"?&type=project&category=3&support=community&filter=2d%20game"
		+ "&godot_version=4.5&max_results=40&page=2&sort=rating&reverse"
	)


func test_legacy_params_to_search_defaults() -> void:
	var p := AssetLib.Params.new()
	assert_str(AssetLib.params_to_search(p)).is_equal(
		"?&type=project&support=official+community&max_results=40&page=0&sort=updated"
	)


func test_store_params_to_search() -> void:
	var p := AssetLib.Params.new()
	p.type = "project"
	p.tags = ["3d"]
	p.filter_raw = "camera"
	p.licenses = ["MIT", "CC0 1.0 Universal"]
	p.godot_version = "4.5"
	p.store_sort = "reviews_desc"
	p.page = 1
	p.max_results = 24
	
	assert_str(AssetLib.store_params_to_search(p)).is_equal(
		"?query=camera%233d&type=1&require_release=true&compatibility=4.5"
		+ "&sort=reviews_desc&licenses=MIT&licenses=CC0%201.0%20Universal"
		+ "&page=2&batch_size=24"
	)


func test_store_params_to_search_browse() -> void:
	var p := AssetLib.Params.new()
	p.type = "any"
	p.stable_only = true
	assert_str(AssetLib.store_params_to_search(p)).is_equal(
		"?query=&require_release=true&stable_only=true&sort=relevance&page=1&batch_size=40"
	)


func test_legacy_parse_items() -> void:
	var json := {
		"page": 0,
		"pages": 2,
		"page_length": 40,
		"total_items": 80,
		"result": [{
			"asset_id": 1001,
			"author": "someone",
			"cost": "Free",
			"title": "Some Asset",
			"category": "Projects",
			"description": "desc",
			"version_string": "1.0",
			"browse_url": "https://godotengine.org/asset-library/asset/1001",
			"download_url": "https://example.com/1.0.zip",
			"download_hash": "abc",
			"icon_url": "https://example.com/icon.png",
			"previous_versions": [{
				"version_string": "0.9",
				"godot_version": "4.4",
				"download_url": "https://example.com/0.9.zip",
				"download_hash": "def",
			}],
		}],
	}
	
	var items := AssetLib.legacy_parse_items(json)
	assert_int(items.result.size()).is_equal(1)
	assert_int(items.pages).is_equal(2)
	assert_int(items.page_length).is_equal(40)
	assert_int(items.total_items).is_equal(80)
	
	var item := items.result[0]
	assert_int(item.id).is_equal(1001)
	assert_str(item.title).is_equal("Some Asset")
	assert_str(item.download_url).is_equal("https://example.com/1.0.zip")
	
	assert_int(item.releases.size()).is_equal(2)
	assert_str(item.releases[0].version).is_equal("1.0")
	assert_str(item.releases[0].download_hash).is_equal("abc")
	assert_str(item.releases[1].version).is_equal("0.9")
	assert_str(item.releases[1].min_godot_version).is_equal("4.4")


func test_store_parse_items() -> void:
	var json := {
		"count": "1156",
		"hits": [{
			"asset": {
				"slug": "phantom-camera",
				"name": "Phantom Camera",
				"description": "A Camera addon for Godot 4.",
				"type": 0,
				"price_cent": 0,
				"license_type": "MIT",
				"license_url": "https://choosealicense.com/licenses/mit/",
				"thumbnail": "https://cdn.example.com/pcam.webp",
				"reviews_score": 82,
				"store_url": "https://store.godotengine.org/asset/ramokz/phantom-camera/",
				"uses_ai": false,
				"publisher": {
					"slug": "ramokz",
					"name": "Ramokz",
					"verified": false,
				},
				"tags": [
					{"slug": "3d", "display_name": "3D", "featured": true},
					{"slug": "camera", "display_name": "Camera", "featured": false},
				],
				"highlights": {"body": "<span class=\"search-highlight\">Godot</span>"},
			},
		}],
		"tag_filters": [],
	}
	
	var p := AssetLib.Params.new()
	p.max_results = 24
	var items := AssetLib.store_parse_items(json, p)
	
	assert_int(items.total_items).is_equal(1156)
	assert_int(items.page_length).is_equal(24)
	assert_int(items.pages).is_equal(49)
	assert_int(items.page).is_equal(0)
	assert_int(items.result.size()).is_equal(1)
	
	var item := items.result[0]
	assert_str(item.id).is_equal("ramokz/phantom-camera")
	assert_str(item.title).is_equal("Phantom Camera")
	assert_str(item.author).is_equal("Ramokz")
	assert_str(item.publisher_slug).is_equal("ramokz")
	assert_str(item.cost).is_equal("MIT")
	assert_str(item.category).is_equal("3D")
	assert_int(item.tags.size()).is_equal(2)
	assert_str(item.tag_slugs[1]).is_equal("camera")
	assert_int(item.rating).is_equal(82)
	assert_str(item.icon_url).is_equal("https://cdn.example.com/pcam.webp")
	assert_str(item.browse_url).is_equal("https://store.godotengine.org/asset/ramokz/phantom-camera/")
	assert_bool(item.verified).is_false()
	assert_bool(item.uses_ai).is_false()


func test_store_parse_items_empty() -> void:
	var p := AssetLib.Params.new()
	p.max_results = 40
	var items := AssetLib.store_parse_items({"count": "0", "hits": []}, p)
	assert_int(items.result.size()).is_equal(0)
	assert_int(items.total_items).is_equal(0)
	assert_int(items.pages).is_equal(1)


func test_store_parse_asset_previews() -> void:
	var data := AssetLib.store_parse_asset({
		"slug": "asset",
		"name": "Asset",
		"publisher": {"slug": "pub", "name": "Pub", "verified": true},
		"tags": [],
		"media": ["https://cdn.example.com/1.webp", ""],
		"video_playback_url": "https://example.com/video.mp4",
		"video_thumbnail_url": "https://cdn.example.com/video.webp",
		"body_bbcode": "[b]About[/b]",
		"source": "https://github.com/pub/asset",
	})
	
	var item := AssetLib.Item.new(data)
	assert_bool(item.verified).is_true()
	assert_str(item.body_bbcode).is_equal("[b]About[/b]")
	assert_str(item.source_url).is_equal("https://github.com/pub/asset")
	assert_str(item.category).is_equal("")
	
	assert_int(item.previews.size()).is_equal(2)
	assert_str(item.previews[0].link).is_equal("https://cdn.example.com/1.webp")
	assert_bool(item.previews[1].is_video).is_true()
	assert_str(item.previews[1].thumbnail).is_equal("https://cdn.example.com/video.webp")


func test_store_releases_and_with_release() -> void:
	var release := AssetLib.normalize_release({
		"version": "v0.12.1",
		"stable": true,
		"size": 0.849758,
		"min_godot_version": "4.4.1",
		"max_godot_version": null,
		"changes_bbcode": "[b]Fixes[/b]",
		"download_url": "https://cdn.example.com/asset.zip?signature=abc",
	})
	var data := AssetLib.store_parse_asset({
		"slug": "asset",
		"name": "Asset",
		"publisher": {"slug": "pub", "name": "Pub"},
		"media": [],
	})
	data["releases"] = [release, AssetLib.normalize_release({"version": "v0.11"})]
	data["version_string"] = "v0.12.1"
	data["download_url"] = "https://cdn.example.com/asset.zip?signature=abc"
	
	var item := AssetLib.Item.new(data)
	assert_int(item.releases.size()).is_equal(2)
	assert_str(item.releases[0].version).is_equal("v0.12.1")
	assert_str(item.releases[0].changes).is_equal("[b]Fixes[/b]")
	assert_str(item.releases[0].min_godot_version).is_equal("4.4.1")
	assert_str(item.releases[0].max_godot_version).is_equal("")
	assert_float(item.releases[0].size).is_equal(0.849758)
	assert_str(item.releases[1].version).is_equal("v0.11")
	
	var older := item.with_release(item.releases[1])
	assert_str(older.download_url).is_equal("")
	assert_str(older.version_string).is_equal("v0.11")
	assert_str(older.title).is_equal("Asset")
	assert_int(older.releases.size()).is_equal(2)


func test_list_item_click_opens_details() -> void:
	var view := auto_free(LIST_ITEM_SCENE.instantiate()) as AssetListItemView
	add_child(view)
	
	var item := AssetLib.Item.new({
		"title": "Some Asset",
		"author": "someone",
		"cost": "Free",
	})
	view.init(item, RemoteImageSrc.I.new())
	
	var pressed: Array[AssetLib.Item] = []
	view.title_pressed.connect(func(i: AssetLib.Item) -> void: pressed.append(i))
	
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	view._gui_input(click)
	
	assert_int(pressed.size()).is_equal(1)
	assert_object(pressed[0]).is_same(item)
