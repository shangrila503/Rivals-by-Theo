extends RefCounted
class_name CharacterColors

static var PALETTE := {
	"Yellow": Color("#ffe84a"),
	"Red": Color("#ff4b4b"),
	"Light orange": Color("#ffb35c"),
	"Dark yellow": Color("#d8a400"),
	"Pink": Color("#ff79d7"),
	"Green": Color("#48e060"),
	"Dark green": Color("#187a3a"),
	"Light green": Color("#a8ff73"),
	"Blue": Color("#3688ff"),
	"Light blue": Color("#72dcff"),
	"Dark blue": Color("#2446b8"),
}

static func random_color() -> Color:
	return PALETTE.values().pick_random()

static func default_player_color() -> Color:
	return PALETTE["Yellow"]
