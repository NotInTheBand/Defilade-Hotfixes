extends RefCounted
# Gives a war that isn't the player's own another file until it is gone, so that the player's file stays untouched.

const SAVE := "res://scripts/core/campaign_save.gd"
const DEFEND := "res://scripts/modes/front_defend.gd"

var say: Callable


# From here on `file` belongs to this war. Once the war is gone, the player's own file is back.
# This works without the mod, too: the mod can be switched off or unloaded meanwhile, also while the game closes.
func keep(campaign: Node, file: String) -> void:
	var save: Script = load(SAVE)
	var defend: Script = load(DEFEND)
	save.set("path", file)
	var its_name := campaign.name
	var done := [false]
	var log_it := say
	var back := func(renamed: bool) -> void:
		# Goes on as soon as the war is written, because the next one may open at once.
		if done[0] or (renamed and campaign_name(campaign) == its_name):
			return
		done[0] = true
		if save.get("path") != file:
			return
		if defend.get("on") == true:
			# The next battle is a Defend battle again, so it gets its own file back.
			save.set("path", defend.get_script_constant_map()["SAVE"])
			defend.set("_set_save", save.get("path"))
		else:
			save.set("path", save.get_script_constant_map()["PATH"])
		if log_it.is_valid():
			log_it.call("The battle was written to %s. The saved war is untouched." % file.get_file())
	campaign.renamed.connect(back.bind(true))
	campaign.tree_exited.connect(back.bind(false))


static func campaign_name(campaign) -> StringName:
	return campaign.name if is_instance_valid(campaign) else &""
