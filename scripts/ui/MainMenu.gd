extends Control

var bg_blocks: Array[ColorRect] = []
var menu_panel: PanelContainer

func _ready() -> void:
	_build_menu()

func _process(delta: float) -> void:
	for i in bg_blocks.size():
		var block := bg_blocks[i]
		block.rotation += delta * (0.12 + i * 0.01)
		block.position.y += sin(Time.get_ticks_msec() / 700.0 + i) * delta * 8.0

func _build_menu() -> void:
	var bg := ColorRect.new()
	bg.color = Color("#171129")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	for i in 20:
		var block := ColorRect.new()
		block.color = [Color("#ffe84a"), Color("#7b4dff"), Color("#35d7ff"), Color("#ffffff")].pick_random()
		block.color.a = 0.22
		block.size = Vector2(randf_range(50, 150), randf_range(50, 150))
		block.position = Vector2(randf_range(-50, 1200), randf_range(-50, 700))
		block.pivot_offset = block.size / 2.0
		add_child(block)
		bg_blocks.append(block)
	menu_panel = PanelContainer.new()
	menu_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	menu_panel.size = Vector2(500, 620)
	menu_panel.position = Vector2(-250, -310)
	add_child(menu_panel)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 12)
	menu_panel.add_child(box)
	var title := Label.new()
	title.text = "RIVALS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 76)
	title.add_theme_color_override("font_color", Color("#ffe84a"))
	box.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "Blocky Battle Prototype"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 22)
	subtitle.add_theme_color_override("font_color", Color("#b8f4ff"))
	box.add_child(subtitle)
	_add_button(box, "New Game", _new_game)
	_add_button(box, "Continue Game", _continue_game)
	_add_button(box, "Shooting Practice", _practice)
	_add_button(box, "Options", _options)
	_add_button(box, "Customisation ✨", _customisation)
	_add_button(box, "Quit", _quit)

func _add_button(parent: VBoxContainer, text: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(360, 48)
	button.add_theme_font_size_override("font_size", 22)
	button.pressed.connect(callback)
	parent.add_child(button)

func _new_game() -> void:
	SaveSystem.clear_match()
	get_tree().change_scene_to_file("res://scenes/world/GameWorld.tscn")

func _continue_game() -> void:
	get_tree().change_scene_to_file("res://scenes/world/GameWorld.tscn")

func _practice() -> void:
	get_tree().change_scene_to_file("res://scenes/practice/PracticeMode.tscn")

func _options() -> void:
	_show_options()

func _customisation() -> void:
	_show_coming_soon()

func _quit() -> void:
	get_tree().quit()

func _clear_panel() -> VBoxContainer:
	for child in menu_panel.get_children():
		child.queue_free()
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 14)
	menu_panel.add_child(box)
	return box

func _show_options() -> void:
	var box := _clear_panel()
	var title := Label.new()
	title.text = "Options"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 44)
	box.add_child(title)
	_add_slider(box, "Mouse Sensitivity", "mouse_sensitivity", 0.05, 0.45)
	_add_slider(box, "Music Volume", "music_volume", 0.0, 1.0)
	_add_slider(box, "SFX Volume", "sfx_volume", 0.0, 1.0)
	_add_button(box, "Back", _build_menu_reset)

func _add_slider(parent: VBoxContainer, label_text: String, key: String, min_value: float, max_value: float) -> void:
	var label := Label.new()
	label.text = "%s: %.2f" % [label_text, SaveSystem.data[key]]
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(label)
	var slider := HSlider.new()
	slider.min_value = min_value
	slider.max_value = max_value
	slider.step = 0.01
	slider.value = SaveSystem.data[key]
	slider.custom_minimum_size = Vector2(360, 32)
	slider.value_changed.connect(func(value: float) -> void:
		label.text = "%s: %.2f" % [label_text, value]
		SaveSystem.set_option(key, value)
	)
	parent.add_child(slider)

func _show_coming_soon() -> void:
	var box := _clear_panel()
	var title := Label.new()
	title.text = "Customisation"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 38)
	box.add_child(title)
	for item in ["Weapon Wraps", "Gun Charms", "Skin Case 1", "Skin Case 2", "Skin Case 3", "Special Gun Cases"]:
		var badge := Button.new()
		badge.text = "%s — Coming Soon!" % item
		badge.disabled = true
		badge.custom_minimum_size = Vector2(390, 44)
		box.add_child(badge)
	_add_button(box, "Back", _build_menu_reset)

func _build_menu_reset() -> void:
	for child in get_children():
		child.queue_free()
	bg_blocks.clear()
	_build_menu()
