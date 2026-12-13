extends CanvasLayer

const FADE_TIME := 0.25

var screen := ColorRect.new()
var options := VBoxContainer.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 100
	screen.color = Color.BLACK
	screen.modulate.a = 0
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(screen)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.add_child(center)
	center.add_child(options)
	options.add_theme_constant_override("separation", 20)
	options.hide()


func show_result(won: bool) -> void:
	get_tree().paused = true
	var title := Label.new()
	title.text = "you won" if won else "you died"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 112)
	options.add_child(title)
	if not won:
		_add_button("restart", _change_scene.bind(true))
	_add_button("back to menu", _change_scene.bind(false))

	await _fade(1.0)
	options.show()
	options.get_child(1).grab_focus()


func _add_button(text: String, action: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(360, 68)
	button.add_theme_font_size_override("font_size", 40)
	button.pressed.connect(action)
	options.add_child(button)


func _change_scene(restart: bool) -> void:
	options.hide()
	var tree := get_tree()
	if restart:
		tree.reload_current_scene()
	else:
		tree.change_scene_to_file("res://scenes/menu.tscn")
	await tree.scene_changed
	await _fade(0.0)
	tree.paused = false
	queue_free()


func _fade(alpha: float) -> void:
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(screen, "modulate:a", alpha, FADE_TIME)
	await tween.finished
