extends Node

@onready var stats = $".."


func _ready() -> void:
	stats.stat_changed.connect(_on_stat_changed)

	print("\n========== GAMEPLAY TEST ==========")

	# Initial stats
	print("\nPlayer spawned!")
	print("Health: ", stats.get_stat_value(&"health"))
	print("Mana: ", stats.get_stat_value(&"mana"))
	print("Strength: ", stats.get_stat_value(&"strength"))

	# Take damage
	print("\nPlayer takes 30 damage!")
	stats.modify_stat(&"health", -30.0)

	await get_tree().create_timer(1.0).timeout

	# Heal
	print("\nPlayer drinks a health potion!")
	stats.modify_stat(&"health", 20.0)

	await get_tree().create_timer(1.0).timeout

	# Spend mana
	print("\nPlayer casts a spell!")
	stats.modify_stat(&"mana", -15.0)

	await get_tree().create_timer(1.0).timeout

	# Increase strength
	print("\nPlayer equips a weapon!")
	stats.modify_stat(&"strength", 5.0)

	# Final stats
	print("\n========== FINAL STATS ==========")
	print("Health: ", stats.get_stat_value(&"health"))
	print("Mana: ", stats.get_stat_value(&"mana"))
	print("Strength: ", stats.get_stat_value(&"strength"))


func _on_stat_changed(stat_id: StringName, old_value: float, new_value: float) -> void:
	print("[STAT CHANGED] ", stat_id, ": ", old_value, " -> ", new_value)
