extends Node

@onready var stats = $".."

func _ready() -> void:
	print(stats.get_stat_value(&"health"))

	stats.modify_stat(&"health", -25.0)

	print(stats.get_stat_value(&"health"))
