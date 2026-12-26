extends RefCounted
# Whoever joins somebody else's Frontlines match gets the host's war written over their own when they leave it or
# close the game. We give such a war a file of its own.

const LABEL := "Matches you join leave your saved war alone"
const ABOUT := "Without this, leaving somebody else's Frontlines match replaces your own saved war with theirs. Changes nothing for the others in the match. Newer versions of the game do this themselves, and then this does nothing."
const FILE := "user://campaigns/joined.json"
const NEEDS := {
	"res://scripts/core/campaign_save.gd": ["path", "PATH"],
	"res://scripts/modes/front_defend.gd": ["on", "_set_save", "SAVE"],
	"res://scripts/core/net.gd": ["puppet/0"],
	"res://scripts/core/solo_split.gd": ["joined/0"],
	"res://scripts/core/game.gd": ["campaign"],
}
# From 0.1.275 on, the game picks the right file itself.
const REPAIRED := {"res://scripts/core/campaign_save.gd": ["file_of/1"]}

var war


func look(game) -> void:
	var campaign = game.get("campaign")
	if not is_instance_valid(campaign):
		return
	var save: Script = load("res://scripts/core/campaign_save.gd")
	if save.get("path") != save.get_script_constant_map()["PATH"]:
		return
	# A battle of one's own can run in a second program, which the window joins like a match.
	if load("res://scripts/core/net.gd").call("puppet") == true \
			and load("res://scripts/core/solo_split.gd").call("joined") != true:
		war.keep(campaign, FILE)


func rest() -> void:
	pass
