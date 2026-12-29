extends "res://tests/TestCase.gd"

const RangedRules = preload("res://scripts/logic/EnemyRangedRules.gd")


func test_moves_toward_player_when_too_far() -> void:
	assert_eq(RangedRules.movement_direction(Vector2(400.0, 0.0)), Vector2.RIGHT)


func test_moves_away_when_player_is_too_close() -> void:
	assert_eq(RangedRules.movement_direction(Vector2(100.0, 0.0)), Vector2.LEFT)


func test_holds_position_inside_preferred_band() -> void:
	assert_eq(RangedRules.movement_direction(Vector2(220.0, 0.0)), Vector2.ZERO)


func test_fires_only_inside_attack_range_and_after_cooldown() -> void:
	assert_true(RangedRules.can_fire(220.0, 0.0))
	assert_false(RangedRules.can_fire(220.0, 0.1))
	assert_false(RangedRules.can_fire(500.0, 0.0))
	assert_false(RangedRules.can_fire(100.0, 0.0))


func test_attack_cooldown_is_bounded_and_readable() -> void:
	assert_almost_eq(RangedRules.cooldown_after_shot(), 2.4)
