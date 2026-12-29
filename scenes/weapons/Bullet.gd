extends Area2D

const ProjectileRules = preload("res://scripts/logic/ProjectileRules.gd")

var direction := Vector2.RIGHT
var speed := 400.0
var damage := 15
var lifetime := 3.0
var is_critical := false


func _ready() -> void:
	add_to_group("projectiles")
	# The projectile uses a swept physics query, preventing fast bullets from
	# skipping thin collision shapes between physics frames.
	monitoring = false
	monitorable = false


func setup(dir: Vector2, spd: float, dmg: int, critical: bool = false) -> void:
	direction = dir.normalized()
	speed = maxf(0.0, spd)
	damage = maxi(0, dmg)
	is_critical = critical
	queue_redraw()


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
	var player := get_tree().get_first_node_in_group("player") as CollisionObject2D
	if player != null:
		excluded.append(player.get_rid())
	query.exclude = excluded

	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var collider := hit.get("collider") as Node
		if collider != null and collider.is_in_group("enemies") and collider.has_method("take_damage"):
			collider.call("take_damage", damage)
		queue_free()
		return

	global_position = next_position
	if _is_outside_viewport():
		queue_free()


func _is_outside_viewport() -> bool:
	var rect := get_viewport().get_visible_rect()
	var margin := 48.0
	return (
		global_position.x < rect.position.x - margin
		or global_position.y < rect.position.y - margin
		or global_position.x > rect.end.x + margin
		or global_position.y > rect.end.y + margin
	)

func _draw() -> void:
	draw_circle(Vector2.ZERO, 5.0 if not is_critical else 6.5, Color(1.0, 0.9, 0.1) if not is_critical else Color(1.0, 0.25, 0.12))
