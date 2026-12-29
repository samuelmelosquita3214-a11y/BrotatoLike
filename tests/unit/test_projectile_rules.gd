extends "res://tests/TestCase.gd"

const ProjectileRules = preload("res://scripts/logic/ProjectileRules.gd")


func test_projectile_budget_allows_spawn_below_limit() -> void:
	assert_true(ProjectileRules.can_spawn(79))


func test_projectile_budget_blocks_spawn_at_limit() -> void:
	assert_false(ProjectileRules.can_spawn(80))


func test_projectile_budget_blocks_spawn_above_limit() -> void:
	assert_false(ProjectileRules.can_spawn(120))


func test_fire_interval_uses_requested_rate_in_range() -> void:
	assert_almost_eq(ProjectileRules.fire_interval(2.0), 0.5)


func test_fire_rate_is_clamped_to_safe_maximum() -> void:
	assert_almost_eq(ProjectileRules.fire_interval(100.0), 0.125)


func test_fire_rate_is_clamped_to_safe_minimum() -> void:
	assert_almost_eq(ProjectileRules.fire_interval(0.0), 4.0)
