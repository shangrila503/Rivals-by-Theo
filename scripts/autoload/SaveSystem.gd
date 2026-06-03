extends Node

const SAVE_PATH := "user://rivals_save.json"

var data := {
	"last_weapon": "Pistol",
	"mouse_sensitivity": 0.18,
	"music_volume": 0.7,
	"sfx_volume": 0.8,
	"last_map": "Neon Blocks",
	"last_scores": {},
	"has_match": false
}

func _ready() -> void:
	load_game()

func save_game() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data, "\t"))

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not file:
		return
	var parsed = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		for key in parsed.keys():
			data[key] = parsed[key]

func set_option(key: String, value: Variant) -> void:
	data[key] = value
	save_game()

func save_match(map_name: String, scores: Dictionary) -> void:
	data.last_map = map_name
	data.last_scores = scores
	data.has_match = true
	save_game()

func clear_match() -> void:
	data.has_match = false
	data.last_scores = {}
	save_game()
