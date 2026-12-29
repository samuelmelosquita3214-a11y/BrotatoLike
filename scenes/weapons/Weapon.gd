extends Node2D

const BULLET_SCENE = preload("res://scenes/weapons/Bullet.tscn")
const ProjectileRules = preload("res://scripts/logic/ProjectileRules.gd")
const TargetingRules = preload("res://scripts/logic/TargetingRules.gd")
const CombatRules = preload("res://scripts/logic/CombatRules.gd")

var fire_timer := 0.0
var target_refresh_timer := 0.0
var cached_target: Node2D = null
const TARGET_REFRESH_INTERVAL := TargetingRules.REFRESH_INTERVAL

func _process(delta: float) -> void:
	fire_timer -= delta
	target_refresh_timer -= delta
	if fire_timer <= 0.0:
		_shoot()
		fire_timer = ProjectileRules.fire_interval(float(GameState.stats.fire_rate))

func _shoot() -> void:
	if not ProjectileRules.can_spawn(get_tree().get_nodes_in_group("projectiles").size()):
		return
	if TargetingRules.should_refresh(target_refresh_timer, cached_target != null, _is_target_usable(cached_target), cached_target != null and is_instance_valid(cached_target) and cached_target.get("is_dead") == true):
		cached_target = _nearest_enemy()
		target_refresh_timer = TARGET_REFRESH_INTERVAL
	var target := cached_target
	if target == null:
		return
	var bullet := BULLET_SCENE.instantiate()
	get_tree().current_scene.add_child(bullet)
	bullet.global_position = global_position
	var critical := CombatRules.roll_critical(float(GameState.stats.critical_chance))
	var shot_damage := CombatRules.damage_for_hit(int(GameState.stats.damage), critical)
	bullet.setup(
		(target.global_position - global_position).normalized(),
		float(GameState.stats.bullet_speed),
		shot_damage,
		critical
	)

func _is_target_usable(candidate: Node2D) -> bool:
	if candidate == null or not is_instance_valid(candidate):
		return false
	if candidate.is_in_group("enemies"):
		return candidate.get("is_dead") != true
	return true


func _nearest_enemy() -> Node2D:
	var enemies := get_tree().get_nodes_in_group("enemies")
	var nearest: Node2D = null
	var nearest_dist := INF
	for e in enemies:
		var d := global_position.distance_squared_to(e.global_position)
		if d < nearest_dist:
			nearest_dist = d
			nearest = e
	return nearest
