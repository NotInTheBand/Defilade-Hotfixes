extends Node
# Fixes faults of the game while it runs. No file of the game is changed.
# Each file in `fixes` is one fix with its own switch in the F9 menu. A fix looks like this:
#
#   extends RefCounted
#   const LABEL := "Short name"
#   const ABOUT := "What goes wrong without it."
#   const NEEDS := {"res://scripts/a.gd": ["some_value", "some_function/2"]}   # 2 arguments
#   var war                          # war_file.gd
#   func look(game) -> void:         # in every frame, also while the game is paused
#   func rest() -> void:             # when the game pauses, before anything can be saved, and when the fix goes off
#   func switched(yes) -> void:      # if it is there: when the player turns the fix on or off, and when the mod goes
#
# A released build of Godot skips a call that doesn't exist and says nothing. So a fix whose NEEDS aren't all there stays off,
# and the player is told: an update may have repaired the fault, or moved it.
# A fix has to do no harm once the game has repaired the fault itself. If the repair can be told by a name, the fix says so
# with a list of the same shape, and then it does nothing where the game has all of it:
#
#   const REPAIRED := {"res://scripts/a.gd": ["new_function/1"]}

var api
var fixes := {}      # id -> {fix, on, state}. state: "" not checked yet, "ready", "missing" or "repaired"
var _pause: Pause
var _to_tell := PackedStringArray()   # waits until DefiladeSE can draw messages


# The mod runs on during a pause, so it needs a node that doesn't, to hear of it.
class Pause extends Node:
	var what: Callable

	func _notification(which: int) -> void:
		if which == NOTIFICATION_PAUSED or which == NOTIFICATION_UNPAUSED:
			what.call(which == NOTIFICATION_PAUSED)


func _mod_init(the_api) -> void:
	api = the_api
	process_mode = Node.PROCESS_MODE_ALWAYS
	var war_script: GDScript = api.load_script("war_file.gd")
	if war_script == null:
		return
	var war = war_script.new()
	war.say = api.log_info
	var files := DirAccess.get_files_at(api.mod_dir.path_join("fixes"))
	files.sort()
	for file in files:
		var script: GDScript = api.load_script("fixes/" + file) if file.get_extension() == "gd" else null
		if script == null:
			continue
		var id := file.get_basename()
		var fix = script.new()
		fix.war = war
		fixes[id] = {"fix": fix, "on": false, "state": ""}
		fixes[id]["on"] = bool(api.register_setting(id, {
			"type": "bool", "label": fix.LABEL, "description": fix.ABOUT, "default": true,
			"callback": func(value): switch(id, bool(value)),
		}))
	_pause = Pause.new()
	_pause.process_mode = Node.PROCESS_MODE_PAUSABLE
	_pause.what = _paused
	add_child(_pause)


func switch(id: String, on: bool) -> void:
	if fixes.has(id):
		fixes[id]["on"] = on
		if not on:
			_rest(fixes[id])
		_switched(fixes[id], on)


func _process(_delta: float) -> void:
	_look()
	if api != null and not _to_tell.is_empty():
		_tell()


func _look() -> void:
	var game = api.get_game() if api != null else null
	if game == null:
		return
	for id in fixes:
		var it: Dictionary = fixes[id]
		if it["on"] and it["state"] == "":
			_check(id, it)
		if it["on"] and it["state"] == "ready":
			it["fix"].look(game)


# What a fix does has to be in place again as soon as the pause ends.
func _paused(yes: bool) -> void:
	if not yes:
		_look()
		return
	for id in fixes:
		_rest(fixes[id])


func _rest(it: Dictionary) -> void:
	if it["state"] == "ready":
		it["fix"].rest()


func _switched(it: Dictionary, on: bool) -> void:
	if it["fix"].has_method("switched"):
		it["fix"].switched(on)


func _check(id: String, it: Dictionary) -> void:
	var repaired: Dictionary = it["fix"].get_script().get_script_constant_map().get("REPAIRED", {})
	if not repaired.is_empty() and _missing(repaired) == "":
		it["state"] = "repaired"
		api.log_info("%s: not needed. This version of the game does it itself." % id)
		return
	var lacks := _missing(it["fix"].NEEDS)
	it["state"] = "ready" if lacks == "" else "missing"
	if lacks == "":
		api.log_info("%s: ready" % id)
		return
	api.log_warn("%s: off. %s" % [id, lacks])
	_to_tell.append(it["fix"].LABEL)


# "" if the game has everything in `needs`, otherwise the first thing it lacks.
func _missing(needs: Dictionary) -> String:
	for path in needs:
		if not ResourceLoader.exists(path):
			return "The game has no %s in this version." % path
		var script: Script = load(path)
		var have := script.get_script_constant_map()
		for method in script.get_script_method_list():
			have["%s/%d" % [method["name"], method["args"].size()]] = true
		for property in script.get_script_property_list() + script.get_property_list():
			have[str(property["name"])] = true
		for need in needs[path]:
			if not have.has(need):
				return "%s has no %s in this version of the game." % [path, need]
	return ""


# DefiladeSE loads the mods before the menu that draws messages, and drops a message that comes too early.
func _tell() -> void:
	var se = api.get_se()
	if not api.has_method("notify") or DisplayServer.get_name() == "headless" \
			or (se.has_signal("toast_requested") and se.get_signal_connection_list("toast_requested").is_empty()):
		return
	api.notify("Defilade has changed, so this fix is off: %s. Look for a newer version of Defilade Hotfixes."
			% ", ".join(_to_tell), "warn", 12.0)
	_to_tell.clear()


func _mod_unload() -> void:
	for id in fixes:
		_rest(fixes[id])
		_switched(fixes[id], false)
	fixes.clear()
	if is_instance_valid(_pause):
		_pause.queue_free()
	_pause = null
	api = null


func _notification(what: int) -> void:
	if what == NOTIFICATION_EXIT_TREE:
		_mod_unload()
