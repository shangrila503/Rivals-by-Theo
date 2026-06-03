extends CanvasLayer
class_name ResultScreen

signal play_again_pressed
signal main_menu_pressed

var title: Label
var scores: Label

func _ready() -> void:
	visible = false
	_build()

func _build() -> void:
	var overlay := ColorRect.new()
	overlay.color = Color("#171129")
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(overlay)
	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.size = Vector2(520, 430)
	panel.position = Vector2(-260, -215)
	add_child(panel)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 16)
	panel.add_child(box)
	title = Label.new()
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 58)
	box.add_child(title)
	scores = Label.new()
	scores.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	scores.add_theme_font_size_override("font_size", 20)
	box.add_child(scores)
	_add_button(box, "Play Again", func() -> void: play_again_pressed.emit())
	_add_button(box, "Back to Main Menu", func() -> void: main_menu_pressed.emit())

func show_result(player_won: bool, score_data: Dictionary) -> void:
	visible = true
	title.text = "Victory!" if player_won else "Defeat!"
	title.add_theme_color_override("font_color", Color("#ffe84a") if player_won else Color("#ff79d7"))
	var lines := []
	for name in score_data.keys():
		lines.append("%s: %s" % [name, score_data[name]])
	scores.text = "Final Scores\n" + "\n".join(lines)

func _add_button(parent: VBoxContainer, text: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(320, 50)
	button.pressed.connect(callback)
	parent.add_child(button)
