extends Node3D
class_name MapBuilder

var spawn_points: Array[Vector3] = []
var cover_points: Array[Vector3] = []
var arena_size := 32.0

func build_map(map_name: String) -> void:
	for child in get_children():
		child.queue_free()
	spawn_points.clear()
	cover_points.clear()
	match map_name:
		"Purple Yard":
			_build_purple_yard()
		"Yellow Arena":
			_build_yellow_arena()
		_:
			_build_neon_blocks()

func get_random_spawn() -> Vector3:
	return spawn_points.pick_random() if not spawn_points.is_empty() else Vector3.ZERO

func get_random_cover() -> Vector3:
	return cover_points.pick_random() if not cover_points.is_empty() else get_random_spawn()

func get_random_arena_point() -> Vector3:
	return Vector3(randf_range(-arena_size * 0.4, arena_size * 0.4), 0.2, randf_range(-arena_size * 0.4, arena_size * 0.4))

func _build_neon_blocks() -> void:
	arena_size = 34.0
	_add_floor(Color("#111111"), Color("#7b4dff"))
	_add_box("CenterPurple", Vector3(0, 1, 0), Vector3(4, 2, 4), Color("#7b4dff"))
	for pos in [Vector3(9, 0.75, 7), Vector3(-9, 0.75, -7), Vector3(8, 1.5, -9), Vector3(-8, 1.5, 9)]:
		_add_box("NeonCover", pos, Vector3(3, pos.y * 2, 3), Color("#ffe84a"))
	_spawn_defaults()

func _build_purple_yard() -> void:
	arena_size = 30.0
	_add_floor(Color("#3b235f"), Color("#f2f2f2"))
	for pos in [Vector3(0, 0.6, 0), Vector3(6, 0.6, 4), Vector3(-6, 0.6, -4), Vector3(0, 1.2, 9)]:
		_add_box("PurpleCrate", pos, Vector3(3.2, pos.y * 2, 3.2), Color("#9c65ff"))
	_add_box("WhiteBridge", Vector3(0, 2.3, -7), Vector3(12, 0.8, 3), Color("#ffffff"))
	_spawn_defaults()

func _build_yellow_arena() -> void:
	arena_size = 36.0
	_add_floor(Color("#ffe84a"), Color("#262626"))
	for pos in [Vector3(0, 1, 0), Vector3(10, 1, 0), Vector3(-10, 1, 0), Vector3(0, 1, 10), Vector3(0, 1, -10)]:
		_add_box("GreyBlock", pos, Vector3(3, 2, 3), Color("#555555"))
	_add_box("PurpleTower", Vector3(11, 2, 11), Vector3(3, 4, 3), Color("#7b4dff"))
	_add_box("PurpleTower", Vector3(-11, 2, -11), Vector3(3, 4, 3), Color("#7b4dff"))
	_spawn_defaults()

func _add_floor(floor_color: Color, wall_color: Color) -> void:
	_add_box("Floor", Vector3(0, -0.1, 0), Vector3(arena_size, 0.2, arena_size), floor_color)
	var wall_h := 3.0
	_add_box("NorthWall", Vector3(0, wall_h / 2, -arena_size / 2), Vector3(arena_size, wall_h, 1.0), wall_color)
	_add_box("SouthWall", Vector3(0, wall_h / 2, arena_size / 2), Vector3(arena_size, wall_h, 1.0), wall_color)
	_add_box("EastWall", Vector3(arena_size / 2, wall_h / 2, 0), Vector3(1.0, wall_h, arena_size), wall_color)
	_add_box("WestWall", Vector3(-arena_size / 2, wall_h / 2, 0), Vector3(1.0, wall_h, arena_size), wall_color)

func _add_box(node_name: String, pos: Vector3, size: Vector3, color: Color) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = pos
	add_child(body)
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.65
	mesh.material_override = mat
	body.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	if node_name != "Floor" and not node_name.contains("Wall"):
		cover_points.append(pos + Vector3(size.x * 0.7, 0.2, 0))
		cover_points.append(pos + Vector3(-size.x * 0.7, 0.2, 0))
	return body

func _spawn_defaults() -> void:
	var s := arena_size * 0.32
	spawn_points = [Vector3(-s, 0.2, -s), Vector3(s, 0.2, s), Vector3(-s, 0.2, s), Vector3(s, 0.2, -s), Vector3(0, 0.2, s), Vector3(0, 0.2, -s)]
