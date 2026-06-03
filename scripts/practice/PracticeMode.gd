extends Node3D

const PlayerScene := preload("res://scenes/characters/Player.tscn")
const HUDScene := preload("res://scenes/ui/HUD.tscn")
const MapBuilderScript := preload("res://scripts/world/MapBuilder.gd")

var player: Player
var hud: HUD
var score := 0
var targets: Array[StaticBody3D] = []
var target_material_hit := Color("#75ff57")

func _ready() -> void:
	randomize()
	_build_arena()
	_spawn_player()
	_spawn_targets()
	_build_ui()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause_game"):
		_back_to_menu()

func _process(_delta: float) -> void:
	# Practice mode gives the player fast/infinite ammo so young testers can focus on aiming.
	if player and is_instance_valid(player):
		var weapon := player.current_weapon()
		player.ammo_by_weapon[weapon.display_name] = weapon.ammo_capacity

func _build_arena() -> void:
	var map := MapBuilderScript.new()
	map.name = "PracticeArena"
	add_child(map)
	map.build_map("Yellow Arena")
	var sun := DirectionalLight3D.new()
	sun.light_energy = 2.1
	sun.rotation_degrees = Vector3(-50, -25, 0)
	add_child(sun)
	var env_node := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#b8f4ff")
	env.ambient_light_energy = 0.7
	env_node.environment = env
	add_child(env_node)

func _spawn_player() -> void:
	player = PlayerScene.instantiate()
	player.display_name = "Practice Player"
	add_child(player)
	player.global_position = Vector3(0, 0.2, 12)

func _spawn_targets() -> void:
	for i in 9:
		var target := StaticBody3D.new()
		target.name = "Target_%d" % i
		target.add_to_group("practice_targets")
		target.position = Vector3(-10 + (i % 3) * 10, 1.2, -6 - int(i / 3) * 4)
		add_child(target)
		var mesh := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(1.2, 2.0, 0.5)
		mesh.mesh = box
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("#ff79d7")
		mat.emission_enabled = true
		mat.emission = Color("#7b4dff")
		mat.emission_energy_multiplier = 0.25
		mesh.material_override = mat
		target.add_child(mesh)
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = box.size
		collision.shape = shape
		target.add_child(collision)
		targets.append(target)

func _build_ui() -> void:
	hud = HUDScene.instantiate()
	add_child(hud)
	hud.show_message("Practice: hit the pink targets! ESC returns to menu.")
	player.health_changed.connect(hud.set_health)
	player.weapon_changed.connect(hud.set_weapon)
	hud.set_health(player.health, player.max_health)
	hud.set_scores({"Targets Hit": score}, 999)
	var back := Button.new()
	back.text = "Back to Main Menu"
	back.position = Vector2(520, 660)
	back.custom_minimum_size = Vector2(240, 44)
	back.pressed.connect(_back_to_menu)
	hud.add_child(back)

func _physics_process(_delta: float) -> void:
	# Detect target hits by checking if any practice target has been queued by ray impacts.
	# Combatant ray hits show visual pops already; here we award points when a target is close to a fresh pop.
	for target in targets:
		if target and is_instance_valid(target) and target.global_position.distance_to(player.muzzle.global_position) < 0.01:
			pass
	_check_target_rays()

func _check_target_rays() -> void:
	if not Input.is_action_just_pressed("shoot") or not player:
		return
	var start := player.muzzle.global_position
	var end := start + player.aim_forward * 80.0
	var query := PhysicsRayQueryParameters3D.create(start, end)
	query.exclude = [player]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit and hit.collider is StaticBody3D and hit.collider.is_in_group("practice_targets"):
		_score_target(hit.collider)

func _score_target(target: StaticBody3D) -> void:
	score += 1
	hud.set_scores({"Targets Hit": score}, 999)
	hud.show_message("Target hit! Score: %d" % score)
	var mesh := target.get_child(0) as MeshInstance3D
	if mesh:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = target_material_hit
		mesh.material_override = mat
	var tween := create_tween()
	tween.tween_property(target, "scale", Vector3(1.2, 1.2, 1.2), 0.08)
	tween.tween_property(target, "scale", Vector3.ONE, 0.16)

func _back_to_menu() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn")
