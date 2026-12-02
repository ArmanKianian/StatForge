extends Node

@onready var stats = $StatForge

var tests_passed: int = 0
var tests_failed: int = 0
var initialized_events: Array = []
var changed_events: Array = []


func _ready() -> void:
	stats.stat_initialized.connect(_on_stat_initialized)
	stats.stat_changed.connect(_on_stat_changed)

	print("\n================================")
	print("       STATFORGE API TESTS")
	print("================================")

	await get_tree().process_frame

	test_initialization()
	test_has_stat()
	test_get_stat_value()
	test_set_stat_value()
	test_modify_stat()
	test_reset_stat()
	test_reset_all_stats()
	test_get_stat_ids()
	test_get_stat_definition()
	test_signals()
	test_invalid_stat_operations()
	test_reinitialize()

	print_results()


func check(condition: bool, test_name: String) -> void:
	if condition:
		tests_passed += 1
		print("[PASS] ", test_name)
	else:
		tests_failed += 1
		push_error("[FAIL] " + test_name)


func test_initialization() -> void:
	print("\n--- Initialization ---")

	check(stats.has_stat(&"health"), "Health is initialized")
	check(stats.has_stat(&"mana"), "Mana is initialized")
	check(stats.has_stat(&"strength"), "Strength is initialized")

	check(
		is_equal_approx(stats.get_stat_value(&"health"), 100.0),
		"Health has correct initial value"
	)
	check(
		is_equal_approx(stats.get_stat_value(&"mana"), 50.0),
		"Mana has correct initial value"
	)
	check(
		is_equal_approx(stats.get_stat_value(&"strength"), 10.0),
		"Strength has correct initial value"
	)


func test_has_stat() -> void:
	print("\n--- has_stat() ---")

	check(stats.has_stat(&"health"), "Finds existing stat")
	check(not stats.has_stat(&"unknown"), "Rejects nonexistent stat")


func test_get_stat_value() -> void:
	print("\n--- get_stat_value() ---")

	check(
		is_equal_approx(stats.get_stat_value(&"health"), 100.0),
		"Gets current health"
	)


func test_set_stat_value() -> void:
	print("\n--- set_stat_value() ---")

	check(stats.set_stat_value(&"health", 80.0), "Sets health successfully")
	check(
		is_equal_approx(stats.get_stat_value(&"health"), 80.0),
		"Health updates correctly"
	)

	stats.set_stat_value(&"health", 999.0)
	check(
		is_equal_approx(stats.get_stat_value(&"health"), 150.0),
		"Maximum value clamping works"
	)

	stats.set_stat_value(&"health", -50.0)
	check(
		is_equal_approx(stats.get_stat_value(&"health"), 0.0),
		"Minimum value clamping works"
	)

	var previous_value: float = stats.get_stat_value(&"health")
	check(not stats.set_stat_value(&"unknown", 50.0), "Rejects unknown stat")
	check(
		is_equal_approx(stats.get_stat_value(&"health"), previous_value),
		"Unknown stat does not modify existing stats"
	)


func test_modify_stat() -> void:
	print("\n--- modify_stat() ---")

	stats.set_stat_value(&"health", 100.0)

	check(stats.modify_stat(&"health", -30.0), "Modifies health")
	check(
		is_equal_approx(stats.get_stat_value(&"health"), 70.0),
		"Negative modification works"
	)

	check(stats.modify_stat(&"health", 20.0), "Modifies health again")
	check(
		is_equal_approx(stats.get_stat_value(&"health"), 90.0),
		"Positive modification works"
	)

	check(not stats.modify_stat(&"unknown", 10.0), "Rejects unknown stat")


func test_reset_stat() -> void:
	print("\n--- reset_stat() ---")

	stats.set_stat_value(&"health", 25.0)

	check(stats.reset_stat(&"health"), "Resets health")
	check(
		is_equal_approx(stats.get_stat_value(&"health"), 100.0),
		"Health returns to initial value"
	)

	check(not stats.reset_stat(&"unknown"), "Rejects unknown stat")


func test_reset_all_stats() -> void:
	print("\n--- reset_all_stats() ---")

	stats.set_stat_value(&"health", 30.0)
	stats.set_stat_value(&"mana", 10.0)
	stats.set_stat_value(&"strength", 40.0)

	stats.reset_all_stats()

	check(
		is_equal_approx(stats.get_stat_value(&"health"), 100.0),
		"Resets health"
	)
	check(
		is_equal_approx(stats.get_stat_value(&"mana"), 50.0),
		"Resets mana"
	)
	check(
		is_equal_approx(stats.get_stat_value(&"strength"), 10.0),
		"Resets strength"
	)


func test_get_stat_ids() -> void:
	print("\n--- get_stat_ids() ---")

	var ids: Array[StringName] = stats.get_stat_ids()

	check(ids.size() == 3, "Returns all three stat IDs")
	check(ids.has(&"health"), "Contains health ID")
	check(ids.has(&"mana"), "Contains mana ID")
	check(ids.has(&"strength"), "Contains strength ID")


func test_get_stat_definition() -> void:
	print("\n--- get_stat_definition() ---")

	var health_definition: StatDefinition = stats.get_stat_definition(&"health")

	check(health_definition != null, "Returns health definition")
	check(
		health_definition.stat_id == &"health",
		"Returns the correct definition"
	)
	check(
		stats.get_stat_definition(&"unknown") == null,
		"Returns null for unknown stat"
	)


func test_signals() -> void:
	print("\n--- Signals ---")

	changed_events.clear()

	stats.set_stat_value(&"health", 75.0)

	check(changed_events.size() == 1, "stat_changed emits once")
	if changed_events.size() > 0:
		check(
			changed_events[0]["stat_id"] == &"health",
			"stat_changed sends correct stat ID"
		)
		check(
			is_equal_approx(changed_events[0]["old_value"], 100.0),
			"stat_changed sends correct old value"
		)
		check(
			is_equal_approx(changed_events[0]["new_value"], 75.0),
			"stat_changed sends correct new value"
		)

	changed_events.clear()
	stats.set_stat_value(&"health", 75.0)

	check(
		changed_events.is_empty(),
		"Does not emit stat_changed when value is unchanged"
	)


func test_invalid_stat_operations() -> void:
	print("\n--- Invalid Operations ---")

	check(
		is_equal_approx(stats.get_stat_value(&"unknown"), 0.0),
		"Unknown stat returns 0"
	)


func test_reinitialize() -> void:
	print("\n--- Reinitialization ---")

	stats.set_stat_value(&"health", 20.0)
	stats.initialize()

	check(
		is_equal_approx(stats.get_stat_value(&"health"), 100.0),
		"initialize() restores initial values"
	)
	check(
		stats.get_stat_ids().size() == 3,
		"initialize() rebuilds stat list"
	)

	check(
		initialized_events.size() == 3,
		"stat_initialized emits for each stat during reinitialization"
	)


func _on_stat_initialized(stat_id: StringName, initial_value: float) -> void:
	initialized_events.append({
		"stat_id": stat_id,
		"initial_value": initial_value
	})


func _on_stat_changed(
	stat_id: StringName,
	old_value: float,
	new_value: float
) -> void:
	changed_events.append({
		"stat_id": stat_id,
		"old_value": old_value,
		"new_value": new_value
	})


func print_results() -> void:
	print("\n================================")
	print("           TEST RESULTS")
	print("================================")
	print("Passed: ", tests_passed)
	print("Failed: ", tests_failed)
	print("Total:  ", tests_passed + tests_failed)

	if tests_failed == 0:
		print("\nALL TESTS PASSED!")
	else:
		print("\nSOME TESTS FAILED!")
	print("================================")
