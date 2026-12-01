extends Node

signal stat_changed(stat_id: StringName, old_value: float, new_value: float)
signal stat_initialized(stat_id: StringName, initial_value: float)

@export_group("Configuration")
@export var stat_definitions: Array[StatDefinition] = []

var _stats: Dictionary = {}
var _definitions: Dictionary = {}


func _enter_tree() -> void:
	initialize()


func initialize() -> void:
	_stats.clear()
	_definitions.clear()

	for definition in stat_definitions:
		if definition == null:
			continue

		if definition.stat_id.is_empty():
			push_warning("StatForge: Found a stat with an empty ID.")
			continue

		if _definitions.has(definition.stat_id):
			push_warning(
				"StatForge (%s): Duplicate stat ID: %s"
				% [get_path(), definition.stat_id]
			)
			continue

		_definitions[definition.stat_id] = definition
		_stats[definition.stat_id] = definition.get_initial_value()

		stat_initialized.emit(
			definition.stat_id,
			_stats[definition.stat_id]
		)


func has_stat(stat_id: StringName) -> bool:
	return _stats.has(stat_id)


func get_stat_value(stat_id: StringName) -> float:
	if not has_stat(stat_id):
		push_warning("StatForge: Unknown stat: " + str(stat_id))
		return 0.0

	return _stats[stat_id]


func set_stat_value(stat_id: StringName, new_value: float) -> bool:
	if not has_stat(stat_id):
		push_warning("StatForge: Unknown stat: " + str(stat_id))
		return false

	var definition: StatDefinition = _definitions[stat_id]
	var valid_value: float = definition.get_valid_value(new_value)
	var old_value: float = _stats[stat_id]

	if is_equal_approx(old_value, valid_value):
		return true

	_stats[stat_id] = valid_value
	stat_changed.emit(stat_id, old_value, valid_value)

	return true


func modify_stat(stat_id: StringName, amount: float) -> bool:
	if not has_stat(stat_id):
		return false

	return set_stat_value(stat_id, get_stat_value(stat_id) + amount)


func reset_stat(stat_id: StringName) -> bool:
	if not has_stat(stat_id):
		return false

	var definition: StatDefinition = _definitions[stat_id]
	return set_stat_value(stat_id, definition.get_initial_value())


func reset_all_stats() -> void:
	for stat_id in _stats.keys():
		reset_stat(stat_id)


func get_stat_ids() -> Array[StringName]:
	var result: Array[StringName] = []

	for stat_id in _stats.keys():
		result.append(stat_id)

	return result


func get_stat_definition(stat_id: StringName) -> StatDefinition:
	return _definitions.get(stat_id) as StatDefinition
