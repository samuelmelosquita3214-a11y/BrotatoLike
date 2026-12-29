extends "res://tests/TestCase.gd"

const EnemyDamageRules = preload("res://scripts/logic/EnemyDamageRules.gd")

func test_living_enemy_can_receive_damage() -> void:
	assert_true(EnemyDamageRules.can_receive_damage(false))

func test_defeated_enemy_cannot_receive_damage_again() -> void:
	assert_false(EnemyDamageRules.can_receive_damage(true))

func test_damage_reduces_health() -> void:
	assert_eq(EnemyDamageRules.remaining_health(30, 12), 18)

func test_damage_never_leaves_negative_health() -> void:
	assert_eq(EnemyDamageRules.remaining_health(10, 50), 0)

func test_negative_damage_is_ignored() -> void:
	assert_eq(EnemyDamageRules.remaining_health(10, -5), 10)

func test_zero_health_stays_zero() -> void:
	assert_eq(EnemyDamageRules.remaining_health(0, 10), 0)
