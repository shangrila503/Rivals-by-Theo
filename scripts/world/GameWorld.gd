extends Node3D

const PlayerScene := preload("res://scenes/characters/Player.tscn")
const BotScene := preload("res://scenes/characters/Bot.tscn")
const HUDScene := preload("res://scenes/ui/HUD.tscn")
const PauseScene := preload("res://scenes/ui/PauseMenu.tscn")
const ResultScene := preload("res://scenes/ui/ResultScreen.tscn")
const MapBuilderScript := preload("res://scripts/world/MapBuilder.gd")

const SCORE_TO_WIN := 10
const MAPS := ["Neon Blocks", "Purple Yard", "Yellow Arena"]

var map_name := "Neon Blocks"
var map_builder: MapBuilder
var player: Player
var bots: Array[Bot] = []
var hud: HUD
var pause_menu: PauseMenu
var result_screen: ResultScreen
var match_over := false

func _ready() -> void:
	randomize()
	map_name = str(SaveSystem.data.last_map) if bool(SaveSystem.data.has_match) else MAPS.pick_random()
	_build_world()
	_spawn_combatants()
	_build_ui()
	_update_scores()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause_game") and not match_over:
		_set_paused(not get_tree().paused)

func _build_world() -> void:
	map_builder = MapBuilderScript.new()
	map_builder.name = "MapBuilder"
	add_child(map_builder)
	map_builder.build_map(map_name)
	var sun := DirectionalLight3D.new()
	sun.name = "SunLight"
	sun.light_energy = 2.0
	sun.rotation_degrees = Vector3(-55, 35, 0)
	add_child(sun)
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#8ee6ff")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = 0.55
	world_env.environment = env
	add_child(world_env)

func _spawn_combatants() -> void:
	player = PlayerScene.instantiate()
	player.world = self
	add_child(player)
	player.global_position = get_random_spawn()
	player.eliminated.connect(_on_eliminated)
	for i in 4:
		var bot: Bot = BotScene.instantiate()
		bot.display_name = "Bot %d" % (i + 1)
		bot.team_color = CharacterColors.random_color()
		bot.world = self
		add_child(bot)
		bot.global_position = get_random_spawn()
		bot.select_weapon(randi_range(0, 2))
		bot.eliminated.connect(_on_eliminated)
		bots.append(bot)

func _build_ui() -> void:
	hud = HUDScene.instantiate()
	add_child(hud)
	hud.show_message("Map: %s" % map_name)
	player.health_changed.connect(hud.set_health)
	player.weapon_changed.connect(hud.set_weapon)
	hud.set_health(player.health, player.max_health)
	hud.set_weapon(player.current_weapon().display_name, player.ammo_by_weapon[player.current_weapon().display_name], player.current_weapon().ammo_capacity)
	pause_menu = PauseScene.instantiate()
	add_child(pause_menu)
	pause_menu.continue_pressed.connect(func() -> void: _set_paused(false))
	pause_menu.retry_pressed.connect(_retry)
	pause_menu.menu_pressed.connect(_main_menu)
	result_screen = ResultScene.instantiate()
	add_child(result_screen)
	result_screen.play_again_pressed.connect(_retry)
	result_screen.main_menu_pressed.connect(_main_menu)

func get_random_spawn() -> Vector3:
	return map_builder.get_random_spawn()

func get_random_cover() -> Vector3:
	return map_builder.get_random_cover()

func get_random_arena_point() -> Vector3:
	return map_builder.get_random_arena_point()

func _on_eliminated(_victim: Combatant, attacker: Combatant) -> void:
	if attacker:
		hud.show_message("%s scored!" % attacker.display_name)
	_update_scores()
	_check_win()

func _update_scores() -> void:
	var scores := _score_dictionary()
	if hud:
		hud.set_scores(scores, SCORE_TO_WIN)
	SaveSystem.save_match(map_name, scores)

func _score_dictionary() -> Dictionary:
	var scores := {"Player": player.score if player else 0}
	for bot in bots:
		scores[bot.display_name] = bot.score
	return scores

func _check_win() -> void:
	for combatant in [player] + bots:
		if combatant.score >= SCORE_TO_WIN:
			_end_match(combatant == player)
			return

func _end_match(player_won: bool) -> void:
	match_over = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true
	result_screen.process_mode = Node.PROCESS_MODE_ALWAYS
	result_screen.show_result(player_won, _score_dictionary())
	SaveSystem.clear_match()

func _set_paused(paused: bool) -> void:
	get_tree().paused = paused
	pause_menu.process_mode = Node.PROCESS_MODE_ALWAYS
	pause_menu.visible = paused
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if paused else Input.MOUSE_MODE_CAPTURED

func _retry() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().reload_current_scene()

func _main_menu() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file("res://scenes/ui/MainMenu.tscn")
