@tool
class_name StatDefinition
extends Resource

@export_group("Identity")
@export var stat_id: StringName = &"health"
@export var display_name: String = "Health"

@export_group("Values")
@export var initial_value: float = 100.0
@export var min_value: float = 0.0
@export var max_value: float = 100.0

@export_group("Behavior")
@export var clamp_value: bool = true
@export var save_value: bool = true


func get_initial_value() -> float:
	return get_valid_value(initial_value)


func get_valid_value(value: float) -> float:
	if not clamp_value:
		return value

	var lower_limit: float = minf(min_value, max_value)
	var upper_limit: float = maxf(min_value, max_value)

	return clampf(value, lower_limit, upper_limit)
