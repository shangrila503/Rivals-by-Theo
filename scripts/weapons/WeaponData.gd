extends Resource
class_name WeaponData

var display_name: String
var damage: int
var fire_rate: float
var spread_degrees: float
var ammo_capacity: int
var reload_time: float
var pellets: int
var range: float
var color: Color
var implemented: bool

func _init(
	p_name := "Pistol",
	p_damage := 25,
	p_fire_rate := 0.45,
	p_spread := 2.0,
	p_ammo := 12,
	p_reload := 1.2,
	p_pellets := 1,
	p_range := 70.0,
	p_color := Color.SKY_BLUE,
	p_implemented := true
) -> void:
	display_name = p_name
	damage = p_damage
	fire_rate = p_fire_rate
	spread_degrees = p_spread
	ammo_capacity = p_ammo
	reload_time = p_reload
	pellets = p_pellets
	range = p_range
	color = p_color
	implemented = p_implemented

static func starter_weapons() -> Array[WeaponData]:
	return [
		WeaponData.new("Pistol", 28, 0.38, 1.4, 12, 1.1, 1, 70.0, Color("#55ccff")),
		WeaponData.new("Rifle", 14, 0.12, 3.0, 30, 1.7, 1, 80.0, Color("#75ff57")),
		WeaponData.new("Shotgun", 11, 0.85, 8.0, 6, 1.8, 7, 45.0, Color("#ffcc33")),
	]

static func future_special_weapons() -> Array[WeaponData]:
	# Placeholder weapon definitions for Version 2 special guns.
	# They intentionally appear in UI only and do not have gameplay yet.
	return [
		WeaponData.new("Water Gun", 0, 0.2, 0.0, 0, 0.0, 1, 0.0, Color("#4ad8ff"), false),
		WeaponData.new("Fire Gun", 0, 0.2, 0.0, 0, 0.0, 1, 0.0, Color("#ff7033"), false),
		WeaponData.new("Electric Gun", 0, 0.2, 0.0, 0, 0.0, 1, 0.0, Color("#d46bff"), false),
	]
