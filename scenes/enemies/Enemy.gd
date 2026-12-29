extends CharacterBody2D

@export var speed := 80.0
@export var health := 30
@export var damage := 10
@export var xp_value := 5
@export var gold_value := 2

var body_color := Color(0.85, 0.18, 0.18)
var body_radius := 14.0
var player: Node2D = null
var contact_timer := 0.0
var is_dead := false
var hit_flash_timer := 0.0
var separation_refresh_timer := 0.0
var cached_separation_offsets: Array[Vector2] = []
const CONTACT_RATE := 0.5
const SEPARATION_REFRESH_INTERVAL := 0.12

const EnemyScaling = preload("res://scripts/logic/EnemyScaling.gd")
const EnemyMovementRules = preload("res://scripts/logic/EnemyMovementRules.gd")
const EnemyDamageRules = preload("res://scripts/logic/EnemyDamageRules.gd")
const SEPARATION_RADIUS := 38.0

func setup_type(type: String, wave: int) -> void:
	var base := {"speed": speed, "health": health, "damage": damage, "xp_value": xp_value, "gold_value": gold_value}
	var s := EnemyScaling.stats_for(type, wave, base)
	speed = s.speed
	health = s.health
	damage = s.damage
	xp_value = s.xp_value
	gold_value = s.gold_value
	match type:
		"speeder":
			body_color = Color(0.95, 0.55, 0.10)
			body_radius = 10.0
		"tank":
			body_color = Color(0.45, 0.10, 0.70)
			body_radius = 20.0
	var shape_node := get_node_or_null("CollisionShape2D")
	if shape_node and shape_node.shape is CircleShape2D:
		shape_node.shape = shape_node.shape.duplicate()
		(shape_node.shape as CircleShape2D).radius = body_radius
	queue_redraw()

func _ready() -> void:
	add_to_group("enemies")
	player = get_tree().get_first_node_in_group("player")

func _physics_process(delta: float) -> void:
	if player == null or not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("player") as Node2D
		if player == null:
			velocity = Vector2.ZERO
			return

	if hit_flash_timer > 0.0:
		hit_flash_timer = maxf(0.0, hit_flash_timer - delta)
		if hit_flash_timer == 0.0:
			queue_redraw()
	separation_refresh_timer -= delta
	if separation_refresh_timer <= 0.0:
		_refresh_separation_offsets()
		separation_refresh_timer = SEPARATION_REFRESH_INTERVAL

	velocity = EnemyMovementRules.steering_velocity(
		player.global_position - global_position,
		cached_separation_offsets,
		speed
	)
	move_and_slide()

	contact_timer -= delta
	if contact_timer <= 0.0:
		for i in range(get_slide_collision_count()):
			var col := get_slide_collision(i)
			if col and col.get_collider() and col.get_collider().is_in_group("player"):
				col.get_collider().take_damage(damage)
				contact_timer = CONTACT_RATE
				break

func _refresh_separation_offsets() -> void:
	cached_separation_offsets.clear()
	var separation_radius_squared := SEPARATION_RADIUS * SEPARATION_RADIUS
	for other in get_tree().get_nodes_in_group("enemies"):
		if other == self or not is_instance_valid(other):
			continue
		var other_node := other as Node2D
		if other_node == null:
			continue
		var offset: Vector2 = global_position - other_node.global_position
		if offset.length_squared() < separation_radius_squared:
			cached_separation_offsets.append(offset)


func _draw() -> void:
	var current_color := Color.WHITE if hit_flash_timer > 0.0 else body_color
	draw_circle(Vector2.ZERO, body_radius, current_color)
	draw_arc(Vector2.ZERO, body_radius, 0.0, TAU, 32, current_color.darkened(0.45), 2.5)
	var ex := body_radius * 0.36
	var ey := -body_radius * 0.29
	var er := body_radius * 0.22
	draw_circle(Vector2(-ex, ey), er, Color.WHITE)
	draw_circle(Vector2(ex, ey), er, Color.WHITE)
	draw_circle(Vector2(-ex, ey), er * 0.5, Color.BLACK)
	draw_circle(Vector2(ex, ey), er * 0.5, Color.BLACK)

func take_damage(amount: int) -> void:
	if not EnemyDamageRules.can_receive_damage(is_dead):
		return
	health = EnemyDamageRules.remaining_health(health, amount)
	hit_flash_timer = 0.09
	queue_redraw()
	if health <= 0:
		die()


func die() -> void:
	if is_dead:
		return
	is_dead = true
	GameState.add_xp(xp_value)
	GameState.add_gold(gold_value)
	queue_free()
