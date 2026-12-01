@tool
extends EditorPlugin

const STAT_FORGE_SCRIPT = preload("res://addons/stat_forge/scripts/stat_forge.gd")
const STAT_FORGE_ICON = preload("res://addons/stat_forge/icons/stat_forge.svg")

func _enter_tree() -> void:
	add_custom_type(
		"StatForge",
		"Node",
		STAT_FORGE_SCRIPT,
		STAT_FORGE_ICON
	)


func _exit_tree() -> void:
	remove_custom_type("StatForge")
