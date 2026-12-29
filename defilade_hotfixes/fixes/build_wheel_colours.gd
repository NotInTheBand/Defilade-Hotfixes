extends RefCounted
# The wheel for building can come up as a black disc with black words. We give each colour that is plain black the one
# it is meant to have. A colour that isn't black is left alone, so another mod can do the same or choose its own.

const LABEL := "The build wheel has its colours"
const ABOUT := "Without this, the wheel for building (key B in some battles) can be a black disc with black words on it. Only colours are changed. Switched off, the colours stay until you restart the game."
const WHEEL := "res://scripts/ui/build_ring.gd"
const LOOK := "res://scripts/ui/hud_look.gd"
const PAPER := "res://scripts/ui/dossier.gd"
const NEEDS := {
	WHEEL: ["_look_cols", "COL_BACK", "COL_EDGE_HOT", "COL_CURRENT", "COL_COST", "COL_TRAIN", "COL_TEXT", "COL_TEXT_DIM", "COL_NOTE",
		"COL_TEXT_POOR", "COL_TRAIN_HELD", "COL_COST_POOR"],
	LOOK: ["SMOKE", "GOLD"],
	PAPER: ["INK", "DIM", "MUTE", "WARN"],
}
# What each colour is for -> where the right one is, its name there, and how solid it is (-1: as it is there).
const RIGHT := {
	"COL_BACK": [LOOK, "SMOKE", -1.0], "COL_EDGE_HOT": [LOOK, "GOLD", 0.95], "COL_CURRENT": [LOOK, "GOLD", 0.85],
	"COL_COST": [LOOK, "GOLD", -1.0], "COL_TRAIN": [LOOK, "GOLD", -1.0], "COL_TEXT": [PAPER, "INK", -1.0],
	"COL_TEXT_DIM": [PAPER, "DIM", -1.0], "COL_NOTE": [PAPER, "DIM", -1.0], "COL_TEXT_POOR": [PAPER, "MUTE", -1.0],
	"COL_TRAIN_HELD": [PAPER, "MUTE", -1.0], "COL_COST_POOR": [PAPER, "WARN", -1.0],
}

var war
var _done := false       # once is enough, because the colours stay until the game closes


func look(_game) -> void:
	if not _done:
		_done = _mend()


func rest() -> void:
	pass


# true once no colour is plain black any more.
func _mend() -> bool:
	var wheel: Script = load(WHEEL)
	var colours = wheel.get("_look_cols")
	if not colours is Dictionary or colours.is_read_only():
		return true
	var all := true
	for part in RIGHT:
		var key = wheel.get(part)
		if not _is_black(colours.get(key)):
			continue
		var right = load(RIGHT[part][0]).get(RIGHT[part][1])
		if not right is Color or _is_black(right):
			all = false
			continue
		colours[key] = right if RIGHT[part][2] < 0.0 else Color(right, RIGHT[part][2])
	return all


static func _is_black(c) -> bool:
	return c is Color and c.r == 0.0 and c.g == 0.0 and c.b == 0.0
