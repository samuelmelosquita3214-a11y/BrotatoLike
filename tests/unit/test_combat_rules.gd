extends "res://tests/TestCase.gd"

const CombatRules = preload("res://scripts/logic/CombatRules.gd")


func test_critical_chance_is_clamped_to_zero() -> void:
	assert_eq(CombatRules.normalized_chance(-0.5), 0.0)


func test_critical_chance_is_clamped_to_maximum() -> void:
	assert_eq(CombatRules.normalized_chance(1.0), CombatRules.MAX_CHANCE)


func test_seeded_critical_rolls_are_deterministic() -> void:
	var a := RandomNumberGenerator.new()
	a.seed = 321
	var b := RandomNumberGenerator.new()
	b.seed = 321
	for i in range(20):
		assert_eq(CombatRules.roll_critical(0.35, a), CombatRules.roll_critical(0.35, b))


func test_zero_chance_never_critically_hits() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in range(100):
		assert_false(CombatRules.roll_critical(0.0, rng))


func test_normal_hit_keeps_base_damage() -> void:
	assert_eq(CombatRules.damage_for_hit(20, false), 20)


func test_critical_hit_applies_multiplier() -> void:
	assert_eq(CombatRules.damage_for_hit(20, true), 35)


func test_negative_damage_never_becomes_positive() -> void:
	assert_eq(CombatRules.damage_for_hit(-10, true), 0)
	assert_eq(CombatRules.damage_for_hit(-10, false), 0)


func test_seeded_roll_does_not_depend_on_global_random_state() -> void:
	seed(99)
	randf()
	var expected_next := randf()
	seed(99)
	randf()
	var rng := RandomNumberGenerator.new()
	rng.seed = 123
	CombatRules.roll_critical(0.5, rng)
	assert_eq(randf(), expected_next)
