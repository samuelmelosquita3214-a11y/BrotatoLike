extends "res://tests/TestCase.gd"

const PlayerDamageRules = preload("res://scripts/logic/PlayerDamageRules.gd")


func test_dead_player_cannot_receive_more_hits() -> void:
	assert_false(PlayerDamageRules.can_receive_hit(true, 0.0))


func test_invulnerability_window_blocks_repeated_contact_hits() -> void:
	assert_false(PlayerDamageRules.can_receive_hit(false, 0.35))


func test_player_can_be_hit_after_invulnerability_expires() -> void:
	assert_true(PlayerDamageRules.can_receive_hit(false, 0.0))


func test_armor_reduces_incoming_damage() -> void:
	assert_eq(PlayerDamageRules.damage_after_armor(12, 5), 7)


func test_armor_never_makes_damage_zero() -> void:
	assert_eq(PlayerDamageRules.damage_after_armor(4, 20), 1)


func test_negative_armor_is_treated_as_zero() -> void:
	assert_eq(PlayerDamageRules.damage_after_armor(8, -4), 8)
