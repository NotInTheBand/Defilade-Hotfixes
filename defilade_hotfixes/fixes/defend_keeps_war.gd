extends RefCounted
# Stays with the Defend battle's own file until the battle has been written, so that the player's war isn't replaced.

const LABEL := "Defend battles leave your saved war alone"
const ABOUT := "Without this, leaving a Defend battle replaces your saved Frontlines war with that battle. Newer versions of the game do this themselves, and then this does nothing."
const NEEDS := {
	"res://scripts/core/campaign_save.gd": ["path", "PATH"],
	"res://scripts/modes/front_defend.gd": ["on", "_set_save", "SAVE"],
	"res://scripts/core/load_slices.gd": ["active"],
	"res://scripts/core/game.gd": ["campaign"],
}
# From 0.1.275 on, the game picks the right file itself.
const REPAIRED := {"res://scripts/core/campaign_save.gd": ["file_of/1"]}

var war
var _kept: WeakRef      # the war we have given its file
var _was := ""          # what we hold back


func look(game) -> void:
	var defend: Script = load("res://scripts/modes/front_defend.gd")
	var campaign = game.get("campaign")
	# Not during a pause: a saved battle would hold our value, and somebody may load it without the mod.
	if defend.get("on") != true or not is_instance_valid(campaign) or game.get_tree().paused:
		return
	var noted := str(defend.get("_set_save"))
	var save: Script = load("res://scripts/core/campaign_save.gd")
	if noted == "" or noted == save.get_script_constant_map()["PATH"] or save.get("path") != noted:
		return
	# Held back until the battle is written.
	_was = noted
	defend.set("_set_save", "")
	if _kept == null or _kept.get_ref() != campaign:
		_kept = weakref(campaign)
		war.keep(campaign, noted)


func rest() -> void:
	# Not while the next battle loads: the one before may not be written yet.
	if _was == "" or load("res://scripts/core/load_slices.gd").get("active") == true:
		return
	var defend: Script = load("res://scripts/modes/front_defend.gd")
	if defend.get("on") == true and defend.get("_set_save") == "":
		defend.set("_set_save", _was)
	_was = ""
