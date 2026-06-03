extends CanvasLayer
class_name HUD

var health_label: Label
var weapon_label: Label
var scoreboard: Label
var message_label: Label
var special_box: HBoxContainer

func _ready() -> void:
	_build()

func _build() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	health_label = Label.new()
	health_label.position = Vector2(24, 24)
	health_label.add_theme_font_size_override("font_size", 24)
	root.add_child(health_label)
	weapon_label = Label.new()
	weapon_label.position = Vector2(24, 58)
	weapon_label.add_theme_font_size_override("font_size", 22)
	root.add_child(weapon_label)
	scoreboard = Label.new()
	scoreboard.position = Vector2(1010, 24)
	scoreboard.custom_minimum_size = Vector2(250, 220)
	scoreboard.add_theme_font_size_override("font_size", 19)
	root.add_child(scoreboard)
	message_label = Label.new()
	message_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	message_label.position.y = 20
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.add_theme_font_size_override("font_size", 28)
	message_label.add_theme_color_override("font_color", Color("#ffe84a"))
	root.add_child(message_label)
	special_box = HBoxContainer.new()
	special_box.position = Vector2(24, 660)
	special_box.add_theme_constant_override("separation", 8)
	root.add_child(special_box)
	for item in ["💧 Water", "🔥 Fire", "⚡ Electric"]:
		var label := Label.new()
		label.text = "%s: Soon" % item
		label.add_theme_font_size_override("font_size", 18)
		special_box.add_child(label)

func set_health(current: int, maximum: int) -> void:
	health_label.text = "Health: %d / %d" % [current, maximum]

func set_weapon(name: String, ammo: int, capacity: int) -> void:
	weapon_label.text = "Weapon: %s   Ammo: %d / %d" % [name, ammo, capacity]

func set_scores(scores: Dictionary, goal: int) -> void:
	var lines := ["First to %d" % goal, "SCOREBOARD"]
	for name in scores.keys():
		lines.append("%s: %s" % [name, scores[name]])
	scoreboard.text = "\n".join(lines)

func show_message(text: String) -> void:
	message_label.text = text
	await get_tree().create_timer(2.0).timeout
	if is_instance_valid(message_label) and message_label.text == text:
		message_label.text = ""
