extends Combatant
class_name Bot

var target: Combatant = null
var wander_target := Vector3.ZERO
var decision_timer := 0.0
var hide_timer := 0.0
var easy_accuracy := 0.82

func _ready() -> void:
	if display_name == "Rival":
		display_name = "Bot"
	set_team_color(team_color)
	super._ready()
	move_speed = 5.2
	wander_target = global_position

func _physics_process(delta: float) -> void:
	if is_eliminated:
		super._physics_process(delta)
		return
	decision_timer -= delta
	hide_timer -= delta
	if decision_timer <= 0.0:
		decision_timer = randf_range(0.35, 0.8)
		_choose_target_and_goal()
	var goal := wander_target
	if hide_timer > 0.0 and world and world.has_method("get_random_cover"):
		goal = world.get_random_cover()
	elif target and is_instance_valid(target) and not target.is_eliminated:
		var distance := global_position.distance_to(target.global_position)
		if distance > 12.0:
			goal = target.global_position
		else:
			goal = global_position + (global_position - target.global_position).normalized() * 4.0
			_try_bot_shoot(distance)
	var direction := (goal - global_position)
	direction.y = 0
	if direction.length() > 0.5:
		direction = direction.normalized()
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed
		rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), delta * 6.0)
	else:
		velocity.x = move_toward(velocity.x, 0, move_speed)
		velocity.z = move_toward(velocity.z, 0, move_speed)
	super._physics_process(delta)

func _choose_target_and_goal() -> void:
	target = _nearest_enemy()
	if randf() < 0.18:
		hide_timer = randf_range(1.0, 2.3)
	if world and world.has_method("get_random_arena_point"):
		wander_target = world.get_random_arena_point()

func _nearest_enemy() -> Combatant:
	var best: Combatant = null
	var best_dist := INF
	for combatant in get_tree().get_nodes_in_group("combatants"):
		if combatant == self or not (combatant is Combatant) or combatant.is_eliminated:
			continue
		var dist := global_position.distance_to(combatant.global_position)
		if dist < best_dist:
			best_dist = dist
			best = combatant
	return best

func _try_bot_shoot(distance: float) -> void:
	if not target or not is_instance_valid(target):
		return
	var to_target := (target.global_position + Vector3.UP * 1.2 - muzzle.global_position).normalized()
	var miss := Vector3(randf_range(-0.22, 0.22), randf_range(-0.08, 0.08), randf_range(-0.22, 0.22)) * (1.0 - easy_accuracy)
	try_shoot((to_target + miss).normalized(), self)
