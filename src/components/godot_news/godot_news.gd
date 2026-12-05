class_name GodotNewsControl
extends VBoxContainer

const RSS_URL := "https://godotengine.org/rss.xml"
const MONTHS := ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]

@export var _item_scene: PackedScene

@onready var _items := %Items as VBoxContainer
@onready var _status_label := %StatusLabel as Label
@onready var _refresh_button := %RefreshButton as Button

var _images_src: RemoteImageSrc.I
var _http_request: HTTPRequest
var _fetching := false
var _loaded := false


func _init() -> void:
	_http_request = HTTPRequest.new()
	add_child(_http_request)


func init(images_src: RemoteImageSrc.I) -> void:
	_images_src = images_src
	if is_visible_in_tree() and not _loaded:
		_async_load()


func _ready() -> void:
	add_theme_constant_override("separation", 10 * Config.EDSCALE)
	_refresh_button.pressed.connect(_async_load)
	visibility_changed.connect(func() -> void:
		if is_visible_in_tree() and not _loaded:
			_async_load()
	)


func _notification(what: int) -> void:
	if NOTIFICATION_THEME_CHANGED == what:
		(%ScrollContainer as ScrollContainer).add_theme_stylebox_override(
			"panel", get_theme_stylebox("panel", "Tree")
		)


func _async_load() -> void:
	if _fetching or _http_request == null:
		return
	_fetching = true
	_refresh_button.disabled = true
	_set_status(tr("Loading news..."))

	var headers := PackedStringArray([Config.AGENT_HEADER])
	_http_request.request(RSS_URL, headers, HTTPClient.METHOD_GET)
	var response: Array = await _http_request.request_completed

	_fetching = false
	_refresh_button.disabled = false

	var result := response[0] as int
	var code := response[1] as int
	if result != HTTPRequest.RESULT_SUCCESS or code != HTTPClient.RESPONSE_OK:
		_set_status(tr("Failed to load the news feed."))
		return

	var articles := parse_rss(response[3] as PackedByteArray)
	if articles.is_empty():
		_set_status(tr("No news articles found."))
		return

	_fill(articles)
	_loaded = true
	_status_label.hide()


func _fill(articles: Array[Dictionary]) -> void:
	for child in _items.get_children():
		_items.remove_child(child)
		child.queue_free()
	if _item_scene == null:
		return
	for article in articles:
		var item_view := _item_scene.instantiate() as GodotNewsItemView
		_items.add_child(item_view)
		item_view.init(article, _images_src)


func _set_status(text: String) -> void:
	_status_label.show()
	_status_label.text = text


static func parse_rss(buffer: PackedByteArray) -> Array[Dictionary]:
	var articles: Array[Dictionary] = []
	if buffer.is_empty():
		return articles
	var document := XML.parse_buffer(buffer)
	if document == null or document.root == null:
		return articles
	for node: XMLNode in exml.smart(document.root).iter_children_recursive():
		if node.name != "item":
			continue
		var article := parse_item(node)
		if (article.get("title", "") as String).is_empty():
			continue
		if (article.get("link", "") as String).is_empty():
			continue
		articles.append(article)
	return articles


static func parse_item(node: XMLNode) -> Dictionary:
	var smart := exml.smart(node)
	var summary := strip_html(_child_text(smart, "summary"))
	if summary.is_empty():
		summary = strip_html(_child_text(smart, "description")).left(240).strip_edges()

	var author := _child_text(smart, "dc:creator")
	if author.is_empty():
		author = _child_text(smart, "author")

	return {
		"title": strip_html(_child_text(smart, "title")),
		"link": _child_text(smart, "link"),
		"summary": summary,
		"category": strip_html(_child_text(smart, "category")),
		"author": strip_html(author),
		"date": format_date(_child_text(smart, "pubDate")),
		"image": _child_text(smart, "image"),
	}


static func _child_text(smart: exml.XMLNodeSmart, name: String) -> String:
	var child := smart.find_smart_child_recursive(exml.Filters.by_name(name))
	if child == null:
		return ""
	return (child.o.content as String).strip_edges()


static func format_date(rfc822: String) -> String:
	var parts := rfc822.strip_edges().split(" ", false)
	if parts.size() >= 4 and MONTHS.find(parts[2]) != -1:
		return "%s %s %s" % [parts[1], parts[2], parts[3]]
	return rfc822.strip_edges()


static func strip_html(html: String) -> String:
	var tags := RegEx.new()
	tags.compile("<[^>]+>")
	var text := tags.sub(html, " ", true)
	text = text.replace("&nbsp;", " ")
	text = text.replace("&amp;", "&")
	text = text.replace("&lt;", "<")
	text = text.replace("&gt;", ">")
	text = text.replace("&quot;", "\"")
	text = text.replace("&#39;", "'")
	text = text.replace("&apos;", "'")

	var numeric := RegEx.new()
	numeric.compile("&#(\\d+);")
	for match: RegExMatch in numeric.search_all(text):
		text = text.replace(match.get_string(), String.chr(int(match.get_string(1))))

	text = text.replace("\n", " ").replace("\r", " ").replace("\t", " ")
	while text.contains("  "):
		text = text.replace("  ", " ")
	return text.strip_edges()
