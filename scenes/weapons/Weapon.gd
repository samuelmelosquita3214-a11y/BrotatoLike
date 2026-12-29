extends Node2D

const BULLET_SCENE = preload("res://scenes/weapons/Bullet.tscn")
const ProjectileRules = preload("res://scripts/logic/ProjectileRules.gd")

var fire_timer := 0.0
var target_refresh_timer := 0.0
var cached_target: Node2D = null
const TARGET_REFRESH_INTERVAL := 0.18

func _process(delta: float) -> void:
	fire_timer -= delta
	target_refresh_timer -= delta
	if fire_timer <= 0.0:
		_shoot()
		fire_timer = ProjectileRules.fire_interval(float(GameState.stats.fire_rate))

func _shoot() -> void:
	if not ProjectileRules.can_spawn(get_tree().get_nodes_in_group("projectiles").size()):
		return
	if target_refresh_timer <= 0.0 or not _is_target_usable(cached_target):
		cached_target = _nearest_enemy()
		target_refresh_timer = TARGET_REFRESH_INTERVAL
	var target := cached_target
	if target == null:
		return
	var bullet := BULLET_SCENE.instantiate()
	get_tree().current_scene.add_child(bullet)
	bullet.global_position = global_position
	bullet.setup(
		(target.global_position - global_position).normalized(),
		float(GameState.stats.bullet_speed),
		int(GameState.stats.damage)
	)

func _is_target_usable(candidate: Node2D) -> bool:
	if candidate == null or not is_instance_valid(candidate):
		return false
	if candidate.is_in_group("enemies") and "is_dead" in candidate:
		return not candidate.is_dead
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
