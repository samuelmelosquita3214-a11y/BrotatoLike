extends "res://tests/TestCase.gd"

const TargetingRules = preload("res://scripts/logic/TargetingRules.gd")


func test_target_cache_waits_until_refresh_interval() -> void:
	assert_false(TargetingRules.should_refresh(0.1, true, true, false))


func test_target_cache_refreshes_when_timer_expires() -> void:
	assert_true(TargetingRules.should_refresh(0.0, true, true, false))


func test_target_cache_refreshes_when_target_is_invalid() -> void:
	assert_true(TargetingRules.should_refresh(0.1, true, false, false))


func test_target_cache_refreshes_when_target_is_dead() -> void:
	assert_true(TargetingRules.should_refresh(0.1, true, true, true))


func test_empty_target_cache_waits_for_timer() -> void:
	assert_false(TargetingRules.should_refresh(0.1, false, false, false))


func test_empty_target_cache_refreshes_after_timer() -> void:
	assert_true(TargetingRules.should_refresh(0.0, false, false, false))
