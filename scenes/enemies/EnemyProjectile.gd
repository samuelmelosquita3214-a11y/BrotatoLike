extends Area2D

const ProjectileRules = preload("res://scripts/logic/ProjectileRules.gd")

const MAX_ENEMY_PROJECTILES := 24
const PROJECTILE_LIFETIME := 3.2

var direction := Vector2.RIGHT
var speed := 220.0
var damage := 6
var lifetime := PROJECTILE_LIFETIME


func _ready() -> void:
	add_to_group("enemy_projectiles")
	monitoring = false
	monitorable = false


func setup(dir: Vector2, projectile_speed: float, hit_damage: int) -> void:
	direction = dir.normalized()
	speed = maxf(0.0, projectile_speed)
	damage = maxi(1, hit_damage)


func _physics_process(delta: float) -> void:
	lifetime -= delta
	if ProjectileRules.is_expired(lifetime):
		queue_free()
		return

	var next_position := ProjectileRules.next_position(global_position, direction, speed, delta)
	var query := PhysicsRayQueryParameters2D.create(global_position, next_position)
	query.collision_mask = collision_mask
	query.collide_with_areas = false
	query.collide_with_bodies = true

	var excluded: Array[RID] = [get_rid()]
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy is CollisionObject2D and is_instance_valid(enemy):
			excluded.append(enemy.get_rid())
	query.exclude = excluded

	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var collider := hit.get("collider") as Node
		if collider != null and collider.is_in_group("player") and collider.has_method("take_damage"):
			collider.call("take_damage", damage)
		queue_free()
		return

	global_position = next_position
	if _is_outside_viewport():
		queue_free()


func _is_outside_viewport() -> bool:
	var rect := get_viewport().get_visible_rect()
	var margin := 32.0
	return (
		global_position.x < rect.position.x - margin
		or global_position.y < rect.position.y - margin
		or global_position.x > rect.end.x + margin
		or global_position.y > rect.end.y + margin
	)


func _draw() -> void:
	draw_circle(Vector2.ZERO, 5.0, Color(0.25, 0.85, 1.0))
	draw_arc(Vector2.ZERO, 6.5, 0.0, TAU, 16, Color(0.65, 0.95, 1.0), 1.5)
