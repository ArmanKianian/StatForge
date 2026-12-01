extends Node

@onready var stats = $".."


func _ready() -> void:
	print("\n========== STATFORGE DEMO ==========")

	print("\n--- INITIAL VALUES ---")
	print("Registered stats: ", stats.get_stat_ids())
	print("Health: ", stats.get_stat_value(&"health"))
	print("Mana: ", stats.get_stat_value(&"mana"))
	print("Strength: ", stats.get_stat_value(&"strength"))

	print("\n--- MODIFY VALUES ---")
	stats.modify_stat(&"health", -25.0)
	stats.modify_stat("mana", -5.0)
	stats.modify_stat(&"strength", 1.0)

	print("Health: ", stats.get_stat_value(&"health"))
	print("Mana: ", stats.get_stat_value(&"mana"))
	print("Strength: ", stats.get_stat_value(&"strength"))

	print("\n--- TEST MAXIMUM CLAMPING ---")
	stats.set_stat_value(&"health", 9999.0)
	print("Health after setting 9999: ", stats.get_stat_value(&"health"))

	print("\n--- TEST MINIMUM CLAMPING ---")
	stats.set_stat_value(&"mana", -9999.0)
	print("Mana after setting -9999: ", stats.get_stat_value(&"mana"))

	print("\n--- RESET ---")
	stats.reset_all_stats()

	print("Health: ", stats.get_stat_value(&"health"))
	print("Mana: ", stats.get_stat_value(&"mana"))
	print("Strength: ", stats.get_stat_value(&"strength"))

	print("\n========== DEMO COMPLETE ==========")
