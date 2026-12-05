class_name GodotNewsTests
extends GdUnitTestSuite

const RSS_FIXTURE := """<?xml version="1.0" encoding="utf-8"?>
<rss version="2.0" xmlns:dc="http://purl.org/dc/elements/1.1/"><channel>
<title>Godot Engine Official</title>
<item>
<title>Release candidate: Godot 4.8 RC 2</title>
<link>https://godotengine.org/article/release-candidate-godot-4-8-rc-2/</link>
<summary>Race to the finish!</summary>
<description>&lt;p&gt;Long form text&lt;/p&gt;</description>
<category>Pre-release</category>
<dc:creator>Thaddeus Crews</dc:creator>
<pubDate>Fri, 04 Dec 2026 12:00:00 +0000</pubDate>
<image>https://godotengine.org/storage/blog/covers/rc2.jpg</image>
</item>
<item>
<title>Godot Showreel 2026</title>
<link>https://godotengine.org/article/godot-showreel-2026/</link>
<description>&lt;p&gt;The 2026 showreel is out &amp;amp; it is great.&lt;/p&gt;</description>
<dc:creator>Emi</dc:creator>
<pubDate>Thu, 19 Nov 2026 18:00:00 +0000</pubDate>
</item>
</channel></rss>"""


func test_parse_rss() -> void:
	var articles := GodotNewsControl.parse_rss(RSS_FIXTURE.to_utf8_buffer())
	assert_int(articles.size()).is_equal(2)

	var first := articles[0]
	assert_str(first.get("title", "") as String).is_equal("Release candidate: Godot 4.8 RC 2")
	assert_str(first.get("link", "") as String).is_equal(
		"https://godotengine.org/article/release-candidate-godot-4-8-rc-2/"
	)
	assert_str(first.get("summary", "") as String).is_equal("Race to the finish!")
	assert_str(first.get("category", "") as String).is_equal("Pre-release")
	assert_str(first.get("author", "") as String).is_equal("Thaddeus Crews")
	assert_str(first.get("date", "") as String).is_equal("04 Dec 2026")
	assert_str(first.get("image", "") as String).is_equal(
		"https://godotengine.org/storage/blog/covers/rc2.jpg"
	)


func test_parse_rss_falls_back_to_description() -> void:
	var articles := GodotNewsControl.parse_rss(RSS_FIXTURE.to_utf8_buffer())
	var second := articles[1]
	assert_str(second.get("summary", "") as String).is_equal("The 2026 showreel is out & it is great.")


func test_parse_rss_with_empty_buffer() -> void:
	assert_array(GodotNewsControl.parse_rss(PackedByteArray())).is_empty()


func test_strip_html() -> void:
	assert_str(
		GodotNewsControl.strip_html("<p>Hello <strong>world</strong></p>\n<p>Bye</p>")
	).is_equal("Hello world Bye")
	assert_str(
		GodotNewsControl.strip_html("It&#39;s a &quot;test&quot; &amp; more")
	).is_equal("It's a \"test\" & more")
	assert_str(GodotNewsControl.strip_html("Caf&#233;")).is_equal("Café")


func test_format_date() -> void:
	assert_str(GodotNewsControl.format_date("Fri, 04 Dec 2026 12:00:00 +0000")).is_equal("04 Dec 2026")
	assert_str(GodotNewsControl.format_date("not a date")).is_equal("not a date")
