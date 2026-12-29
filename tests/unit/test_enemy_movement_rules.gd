extends "res://tests/TestCase.gd"

const EnemyMovementRules = preload("res://scripts/logic/EnemyMovementRules.gd")

func test_enemy_moves_toward_player_without_neighbours() -> void:
	var velocity := EnemyMovementRules.steering_velocity(Vector2.RIGHT * 100.0, [], 80.0)
	assert_almost_eq(velocity.x, 80.0)
	assert_almost_eq(velocity.y, 0.0)

func test_enemy_velocity_respects_speed_limit() -> void:
	var velocity := EnemyMovementRules.steering_velocity(Vector2(1.0, 1.0), [], 50.0)
	assert_almost_eq(velocity.length(), 50.0)

func test_enemy_separates_from_nearby_enemy() -> void:
	var offsets: Array[Vector2] = [Vector2.LEFT * 10.0]
	var velocity := EnemyMovementRules.steering_velocity(Vector2.RIGHT * 100.0, offsets, 80.0)
	assert_true(velocity.y < 0.0, "neighbour to the left pushes this enemy away")
	assert_almost_eq(velocity.length(), 80.0)

func test_symmetric_neighbours_do_not_create_lateral_bias() -> void:
	var offsets: Array[Vector2] = [Vector2.LEFT * 20.0, Vector2.RIGHT * 20.0]
	var velocity := EnemyMovementRules.steering_velocity(Vector2.UP * 100.0, offsets, 80.0)
	assert_almost_eq(velocity.x, 0.0)
	assert_almost_eq(velocity.y, -80.0)

func test_zero_speed_produces_zero_velocity() -> void:
	var offsets: Array[Vector2] = [Vector2.LEFT * 10.0]
	var velocity := EnemyMovementRules.steering_velocity(Vector2.RIGHT, offsets, 0.0)
	assert_eq(velocity, Vector2.ZERO)

func test_zero_target_and_no_neighbours_produces_zero_velocity() -> void:
	var velocity := EnemyMovementRules.steering_velocity(Vector2.ZERO, [], 80.0)
	assert_eq(velocity, Vector2.ZERO)
