class_name AssetLibDetailsDescriptionLabel
extends RichTextLabel



func _ready() -> void:
	meta_clicked.connect(func(meta: Variant) -> void:
		OS.shell_open(str(meta))
	)


func configure(item: AssetLib.Item) -> void:
	clear()
	if not item.body_bbcode.is_empty():
		append_text(item.body_bbcode)
	else:
		# escape legacy description
		append_text(item.description.replace("[", "[lb]"))
	set_selection_enabled(true)
	set_context_menu_enabled(true)
