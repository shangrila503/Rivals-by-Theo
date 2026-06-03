extends Node3D
class_name MapScene

const MapBuilderScript := preload("res://scripts/world/MapBuilder.gd")

@export var map_name := "Neon Blocks"

func _ready() -> void:
	var builder: MapBuilder = MapBuilderScript.new()
	builder.name = "MapBuilder"
	add_child(builder)
	builder.build_map(map_name)
