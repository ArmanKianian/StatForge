extends Node

@onready var stats = $".."

func _ready() -> void:
	print("Registered stats: ", stats.get_stat_ids())
	print("------")
	print("health: " ,stats.get_stat_value("health"))
	print("mana: " ,stats.get_stat_value(&"mana"))
	print("strength: " ,stats.get_stat_value(&"strength"))
	print("------")

	stats.modify_stat(&"health", -25.0)
	stats.modify_stat("mana", -5.0)
	stats.modify_stat(&"strength", +1.0)

	print("health: " ,stats.get_stat_value(&"health"))
	print("mana: " ,stats.get_stat_value(&"mana"))
	print("strength: " ,stats.get_stat_value("strength"))
