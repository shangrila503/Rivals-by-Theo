extends CharacterBody3D
class_name Combatant

signal eliminated(victim: Combatant, attacker: Combatant)
signal health_changed(current: int, maximum: int)
signal weapon_changed(weapon_name: String, ammo: int, capacity: int)

const WeaponData = preload("res://scripts/weapons/WeaponData.gd")

var display_name := "Rival"
var team_color := Color.YELLOW
var max_health := 100
var health := 100
var move_speed := 8.0
var sprint_speed := 12.0
var jump_velocity := 9.0
var gravity := ProjectSettings.get_setting("physics/3d/default_gravity") as float
var is_eliminated := false
var score := 0
var weapons: Array[WeaponData] = WeaponData.starter_weapons()
var weapon_index := 0
var ammo_by_weapon: Dictionary = {}
var reloading := false
var last_shot_time := -99.0
var world: Node = null

@onready var body_root: Node3D = Node3D.new()
@onready var muzzle: Marker3D = Marker3D.new()
@onready var health_bar: ProgressBar = ProgressBar.new()

func _ready() -> void:
	add_to_group("combatants")
	_setup_collider()
	_build_blocky_character()
	_build_health_bar()
	for weapon in weapons:
		ammo_by_weapon[weapon.display_name] = weapon.ammo_capacity
	select_weapon(0)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	move_and_slide()
	_animate_body(delta)

func _setup_collider() -> void:
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.height = 2.2
	shape.radius = 0.55
	collision.shape = shape
	collision.position.y = 1.1
	add_child(collision)

func _build_blocky_character() -> void:
	add_child(body_root)
	body_root.name = "BlockyCharacter"
	_add_box("Body", Vector3(0, 1.25, 0), Vector3(0.8, 1.0, 0.65), team_color)
	_add_box("Head", Vector3(0, 2.1, 0), Vector3(0.62, 0.62, 0.62), team_color.lightened(0.15))
	_add_box("LeftArm", Vector3(-0.62, 1.25, 0), Vector3(0.28, 0.9, 0.28), team_color.darkened(0.08))
	_add_box("RightArm", Vector3(0.62, 1.25, 0), Vector3(0.28, 0.9, 0.28), team_color.darkened(0.08))
	_add_box("LeftLeg", Vector3(-0.25, 0.45, 0), Vector3(0.32, 0.85, 0.32), Color("#333333"))
	_add_box("RightLeg", Vector3(0.25, 0.45, 0), Vector3(0.32, 0.85, 0.32), Color("#333333"))
	var gun := _add_box("ToyBlaster", Vector3(0.88, 1.35, -0.42), Vector3(0.22, 0.18, 0.65), Color("#222222"))
	muzzle.name = "Muzzle"
	muzzle.position = Vector3(0.88, 1.35, -0.85)
	body_root.add_child(muzzle)
	gun.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON

func _add_box(node_name: String, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var box := BoxMesh.new()
	box.size = size
	mesh_instance.mesh = box
	mesh_instance.position = pos
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.7
	mesh_instance.material_override = material
	body_root.add_child(mesh_instance)
	return mesh_instance

func _build_health_bar() -> void:
	var label := Label3D.new()
	label.name = "NameTag"
	label.text = display_name
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position = Vector3(0, 2.85, 0)
	label.modulate = Color.WHITE
	add_child(label)
	var sub_view := SubViewport.new()
	sub_view.name = "HealthViewport"
	sub_view.size = Vector2i(96, 12)
	sub_view.transparent_bg = true
	add_child(sub_view)
	health_bar.min_value = 0
	health_bar.max_value = max_health
	health_bar.value = health
	health_bar.show_percentage = false
	health_bar.size = Vector2(96, 12)
	sub_view.add_child(health_bar)
	var sprite := Sprite3D.new()
	sprite.name = "HealthBillboard"
	sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sprite.position = Vector3(0, 2.62, 0)
	sprite.pixel_size = 0.01
	sprite.texture = sub_view.get_texture()
	add_child(sprite)

func set_team_color(color: Color) -> void:
	team_color = color

func current_weapon() -> WeaponData:
	return weapons[weapon_index]

func select_weapon(index: int) -> void:
	weapon_index = clampi(index, 0, weapons.size() - 1)
	reloading = false
	var weapon := current_weapon()
	weapon_changed.emit(weapon.display_name, ammo_by_weapon.get(weapon.display_name, weapon.ammo_capacity), weapon.ammo_capacity)

func reload() -> void:
	if reloading or is_eliminated:
		return
	var weapon := current_weapon()
	if ammo_by_weapon.get(weapon.display_name, weapon.ammo_capacity) >= weapon.ammo_capacity:
		return
	reloading = true
	await get_tree().create_timer(weapon.reload_time).timeout
	if is_instance_valid(self):
		ammo_by_weapon[weapon.display_name] = weapon.ammo_capacity
		reloading = false
		weapon_changed.emit(weapon.display_name, weapon.ammo_capacity, weapon.ammo_capacity)

func try_shoot(direction: Vector3, attacker: Combatant = self) -> bool:
	if is_eliminated or reloading:
		return false
	var weapon := current_weapon()
	var now := Time.get_ticks_msec() / 1000.0
	if now - last_shot_time < weapon.fire_rate:
		return false
	var ammo := int(ammo_by_weapon.get(weapon.display_name, weapon.ammo_capacity))
	if ammo <= 0:
		reload()
		return false
	last_shot_time = now
	ammo -= 1
	ammo_by_weapon[weapon.display_name] = ammo
	weapon_changed.emit(weapon.display_name, ammo, weapon.ammo_capacity)
	_spawn_muzzle_flash(weapon.color)
	for pellet in weapon.pellets:
		_fire_single_ray(direction, weapon, attacker)
	return true

func _fire_single_ray(direction: Vector3, weapon: WeaponData, attacker: Combatant) -> void:
	var spread := deg_to_rad(weapon.spread_degrees)
	var spread_dir := direction.normalized()
	spread_dir = spread_dir.rotated(Vector3.UP, randf_range(-spread, spread))
	spread_dir = spread_dir.rotated(global_transform.basis.x.normalized(), randf_range(-spread, spread))
	var start := muzzle.global_position if is_instance_valid(muzzle) else global_position + Vector3.UP * 1.5
	var end := start + spread_dir * weapon.range
	var query := PhysicsRayQueryParameters3D.create(start, end)
	query.exclude = [self]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit:
		_spawn_hit_effect(hit.position, weapon.color)
		var target = hit.collider
		if target is Combatant:
			target.take_damage(weapon.damage, attacker)
	else:
		_spawn_hit_effect(end, weapon.color.lightened(0.25))

func take_damage(amount: int, attacker: Combatant) -> void:
	if is_eliminated:
		return
	health = maxi(health - amount, 0)
	health_bar.value = health
	health_changed.emit(health, max_health)
	if health <= 0:
		_eliminate(attacker)

func _eliminate(attacker: Combatant) -> void:
	is_eliminated = true
	visible = false
	set_physics_process(false)
	if attacker and attacker != self:
		attacker.score += 1
	_spawn_elimination_pop()
	eliminated.emit(self, attacker)
	await get_tree().create_timer(3.0).timeout
	if is_instance_valid(self):
		respawn()

func respawn() -> void:
	health = max_health
	health_bar.value = health
	is_eliminated = false
	visible = true
	set_physics_process(true)
	velocity = Vector3.ZERO
	health_changed.emit(health, max_health)
	if world and world.has_method("get_random_spawn"):
		global_position = world.get_random_spawn()

func _spawn_muzzle_flash(color: Color) -> void:
	var flash := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.12
	sphere.height = 0.24
	flash.mesh = sphere
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = 2.0
	flash.material_override = mat
	get_tree().current_scene.add_child(flash)
	flash.global_position = muzzle.global_position
	var tween := create_tween()
	tween.tween_property(flash, "scale", Vector3.ZERO, 0.12)
	tween.tween_callback(flash.queue_free)

func _spawn_hit_effect(pos: Vector3, color: Color) -> void:
	var pop := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.16
	sphere.height = 0.32
	pop.mesh = sphere
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = 1.5
	pop.material_override = mat
	get_tree().current_scene.add_child(pop)
	pop.global_position = pos
	var tween := create_tween()
	tween.tween_property(pop, "scale", Vector3(1.8, 1.8, 1.8), 0.18)
	tween.parallel().tween_property(pop, "transparency", 1.0, 0.18)
	tween.tween_callback(pop.queue_free)

func _spawn_elimination_pop() -> void:
	for i in 8:
		_spawn_hit_effect(global_position + Vector3(randf_range(-0.4, 0.4), randf_range(0.4, 2.2), randf_range(-0.4, 0.4)), team_color)

func _animate_body(delta: float) -> void:
	if not is_instance_valid(body_root):
		return
	var speed := Vector2(velocity.x, velocity.z).length()
	var wiggle := sin(Time.get_ticks_msec() / 120.0) * clampf(speed / sprint_speed, 0.0, 1.0)
	var left_arm := body_root.get_node_or_null("LeftArm")
	var right_arm := body_root.get_node_or_null("RightArm")
	var left_leg := body_root.get_node_or_null("LeftLeg")
	var right_leg := body_root.get_node_or_null("RightLeg")
	if left_arm:
		left_arm.rotation.x = wiggle * 0.45
	if right_arm:
		right_arm.rotation.x = -wiggle * 0.35
	if left_leg:
		left_leg.rotation.x = -wiggle * 0.45
	if right_leg:
		right_leg.rotation.x = wiggle * 0.45
