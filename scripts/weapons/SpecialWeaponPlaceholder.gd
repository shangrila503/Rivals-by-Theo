extends RefCounted
class_name SpecialWeaponPlaceholder

# Base placeholder for future Rivals special guns. Version 1 keeps these as exciting UI
# teasers so the playable prototype stays simple and reliable.
var display_name := "Special Gun"
var description := "Coming Soon"
var icon_color := Color.WHITE

func _init(p_name: String, p_description: String, p_color: Color) -> void:
	display_name = p_name
	description = p_description
	icon_color = p_color
