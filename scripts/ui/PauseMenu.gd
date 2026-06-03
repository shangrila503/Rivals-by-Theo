extends CanvasLayer
class_name PauseMenu

signal continue_pressed
signal retry_pressed
signal menu_pressed

func _ready() -> void:
	visible = false
	_build()

func _build() -> void:
	var overlay := ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.45)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(overlay)
	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.size = Vector2(360, 330)
	panel.position = Vector2(-180, -165)
	add_child(panel)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)
	var title := Label.new()
	title.text = "Paused"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 44)
	box.add_child(title)
	_add_button(box, "Continue", func() -> void: continue_pressed.emit())
	_add_button(box, "Retry Match", func() -> void: retry_pressed.emit())
	_add_button(box, "Back to Main Menu", func() -> void: menu_pressed.emit())

func _add_button(parent: VBoxContainer, text: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(260, 48)
	button.pressed.connect(callback)
	parent.add_child(button)
