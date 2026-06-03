extends Combatant
class_name Player

var yaw := 0.0
var pitch := -0.22
var mouse_sensitivity := 0.18
var camera_distance := 6.0
var aim_camera_distance := 3.8
var camera_height := 2.2
var aim_forward := Vector3.FORWARD

@onready var camera_pivot: Node3D = Node3D.new()
@onready var camera: Camera3D = Camera3D.new()

func _ready() -> void:
	display_name = "Player"
	set_team_color(CharacterColors.default_player_color())
	super._ready()
	mouse_sensitivity = float(SaveSystem.data.mouse_sensitivity)
	_build_camera()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var last_weapon := str(SaveSystem.data.last_weapon)
	for i in weapons.size():
		if weapons[i].display_name == last_weapon:
			select_weapon(i)

func _unhandled_input(event: InputEvent) -> void:
	if is_eliminated:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= event.relative.x * mouse_sensitivity * 0.01
		pitch = clampf(pitch - event.relative.y * mouse_sensitivity * 0.01, -0.85, 0.35)
	if event.is_action_pressed("weapon_1"):
		select_weapon(0)
		SaveSystem.set_option("last_weapon", current_weapon().display_name)
	elif event.is_action_pressed("weapon_2"):
		select_weapon(1)
		SaveSystem.set_option("last_weapon", current_weapon().display_name)
	elif event.is_action_pressed("weapon_3"):
		select_weapon(2)
		SaveSystem.set_option("last_weapon", current_weapon().display_name)
	elif event.is_action_pressed("reload"):
		reload()

func _physics_process(delta: float) -> void:
	_update_camera(delta)
	if is_eliminated:
		super._physics_process(delta)
		return
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var basis := Basis(Vector3.UP, yaw)
	var forward := -basis.z
	var right := basis.x
	var move_dir := (right * input_dir.x + forward * -input_dir.y).normalized()
	var speed := sprint_speed if Input.is_action_pressed("sprint") else move_speed
	velocity.x = move_dir.x * speed
	velocity.z = move_dir.z * speed
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
	if move_dir.length() > 0.1:
		rotation.y = lerp_angle(rotation.y, atan2(-move_dir.x, -move_dir.z), delta * 12.0)
	if Input.is_action_pressed("shoot"):
		try_shoot(aim_forward, self)
	super._physics_process(delta)

func _build_camera() -> void:
	camera_pivot.name = "CameraPivot"
	add_child(camera_pivot)
	camera_pivot.position = Vector3(0, camera_height, 0)
	camera.name = "ThirdPersonCamera"
	camera.current = true
	camera.fov = 70.0
	camera_pivot.add_child(camera)

func _update_camera(delta: float) -> void:
	camera_pivot.global_position = global_position + Vector3.UP * camera_height
	camera_pivot.rotation = Vector3(pitch, yaw, 0)
	var desired_distance := aim_camera_distance if Input.is_action_pressed("aim") else camera_distance
	camera.position = camera.position.lerp(Vector3(0, 0, desired_distance), delta * 10.0)
	camera.fov = lerpf(camera.fov, 55.0 if Input.is_action_pressed("aim") else 70.0, delta * 9.0)
	aim_forward = -camera.global_transform.basis.z.normalized()
