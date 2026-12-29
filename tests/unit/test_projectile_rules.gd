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


func test_projectile_next_position_uses_speed_and_delta() -> void:
	assert_eq(ProjectileRules.next_position(Vector2.ZERO, Vector2.RIGHT, 400.0, 0.5), Vector2(200.0, 0.0))


func test_projectile_next_position_ignores_negative_speed() -> void:
	assert_eq(ProjectileRules.next_position(Vector2(2.0, 3.0), Vector2.RIGHT, -10.0, 1.0), Vector2(2.0, 3.0))


func test_projectile_next_position_ignores_negative_delta() -> void:
	assert_eq(ProjectileRules.next_position(Vector2(2.0, 3.0), Vector2.DOWN, 10.0, -1.0), Vector2(2.0, 3.0))


func test_projectile_lifetime_expires_at_zero() -> void:
	assert_true(ProjectileRules.is_expired(0.0))


func test_projectile_lifetime_remains_active_above_zero() -> void:
	assert_false(ProjectileRules.is_expired(0.01))
