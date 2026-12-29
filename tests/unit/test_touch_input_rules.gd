extends "res://tests/TestCase.gd"

const TouchInputRules = preload("res://scripts/logic/TouchInputRules.gd")


func test_zero_or_negative_radius_returns_zero() -> void:
	assert_eq(TouchInputRules.vector_from_offset(Vector2(20.0, 0.0), 0.0), Vector2.ZERO)
	assert_eq(TouchInputRules.vector_from_offset(Vector2(20.0, 0.0), -10.0), Vector2.ZERO)


func test_deadzone_suppresses_small_motion() -> void:
	assert_eq(TouchInputRules.vector_from_offset(Vector2(10.0, 0.0), 100.0), Vector2.ZERO)


func test_inside_radius_preserves_analog_magnitude() -> void:
	var result: Vector2 = TouchInputRules.vector_from_offset(Vector2(50.0, 0.0), 100.0)
	assert_almost_eq(result.x, 0.5)
	assert_almost_eq(result.y, 0.0)


func test_outside_radius_is_clamped_to_unit_length() -> void:
	var result: Vector2 = TouchInputRules.vector_from_offset(Vector2(300.0, 400.0), 100.0)
	assert_almost_eq(result.length(), 1.0)
	assert_almost_eq(result.x, 0.6)
	assert_almost_eq(result.y, 0.8)


func test_diagonal_input_remains_normalized_when_beyond_radius() -> void:
	var result: Vector2 = TouchInputRules.vector_from_offset(Vector2(100.0, 100.0), 50.0)
	assert_almost_eq(result.length(), 1.0)
