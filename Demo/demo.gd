extends Node

@onready var player_stats = $PlayerStats
@onready var enemy_stats = $EnemyStats


func _ready() -> void:
	print("\n========== INDEPENDENCE TEST ==========")

	print("Player health: ", player_stats.get_stat_value(&"health"))
	print("Enemy health: ", enemy_stats.get_stat_value(&"health"))

	# Damage the player.
	player_stats.modify_stat(&"health", -30.0)

	print("\nAfter damaging player:")
	print("Player health: ", player_stats.get_stat_value(&"health"))
	print("Enemy health: ", enemy_stats.get_stat_value(&"health"))

	assert(
		is_equal_approx(player_stats.get_stat_value(&"health"), 70.0),
		"Player health should be 70!"
	)
	assert(
		is_equal_approx(enemy_stats.get_stat_value(&"health"), 200.0),
		"Enemy health should still be 200!"
	)

	# Now damage the enemy.
	enemy_stats.modify_stat(&"health", -50.0)

	print("\nAfter damaging enemy:")
	print("Player health: ", player_stats.get_stat_value(&"health"))
	print("Enemy health: ", enemy_stats.get_stat_value(&"health"))

	assert(
		is_equal_approx(player_stats.get_stat_value(&"health"), 70.0),
		"Player health should still be 70!"
	)
	assert(
		is_equal_approx(enemy_stats.get_stat_value(&"health"), 150.0),
		"Enemy health should be 150!"
	)

	print("\nSUCCESS: StatForge instances are independent!")
