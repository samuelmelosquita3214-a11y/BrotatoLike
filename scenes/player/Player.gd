extends CharacterBody2D

signal died

const WEAPON_SCENE = preload("res://scenes/weapons/Weapon.tscn")
const PlayerDamageRules = preload("res://scripts/logic/PlayerDamageRules.gd")
const HIT_INVULNERABILITY_SECONDS := 0.70

var health: int
var flash_timer := 0.0
var invulnerability_timer := 0.0
var is_dead := false
var touch_controls: Control = null

func _ready() -> void:
	add_to_group("player")
	touch_controls = get_tree().get_first_node_in_group("touch_controls") as Control
	health = int(GameState.stats.max_health)
	var weapon := WEAPON_SCENE.instantiate()
	add_child(weapon)

func _physics_process(delta: float) -> void:
	if invulnerability_timer > 0.0:
		invulnerability_timer = maxf(0.0, invulnerability_timer - delta)
	if flash_timer > 0.0:
		flash_timer = maxf(0.0, flash_timer - delta)
		if flash_timer == 0.0:
			queue_redraw()

	var dir := Vector2(
		Input.get_axis("ui_left", "ui_right"),
		Input.get_axis("ui_up", "ui_down")
	)
	if touch_controls and touch_controls.has_method("get_movement_vector"):
		var touch_dir: Vector2 = touch_controls.call("get_movement_vector")
		if touch_dir.length_squared() > 0.0001:
			dir = touch_dir
	dir = dir.limit_length(1.0)
	velocity = dir * float(GameState.stats.speed)
	move_and_slide()

	var vp := get_viewport_rect().size
	global_position = global_position.clamp(Vector2(18, 18), vp - Vector2(18, 18))

	if flash_timer > 0.0:
		flash_timer -= delta
		if flash_timer <= 0.0:
			queue_redraw()

func _draw() -> void:
	var col := Color.RED if flash_timer > 0.0 else Color(0.35, 0.75, 0.20)
	draw_circle(Vector2.ZERO, 18.0, col)
	draw_arc(Vector2.ZERO, 18.0, 0.0, TAU, 32, col.darkened(0.45), 2.5)
	draw_circle(Vector2(-6, -5), 4.0, Color.WHITE)
	draw_circle(Vector2(6, -5), 4.0, Color.WHITE)
	draw_circle(Vector2(-6, -5), 2.0, Color.BLACK)
	draw_circle(Vector2(6, -5), 2.0, Color.BLACK)

func take_damage(amount: int) -> void:
	if not PlayerDamageRules.can_receive_hit(is_dead, invulnerability_timer):
		return
	var actual: int = PlayerDamageRules.damage_after_armor(amount, int(GameState.stats.armor))
	health = maxi(0, health - actual)
	invulnerability_timer = HIT_INVULNERABILITY_SECONDS
	GameState.health_changed.emit(health, int(GameState.stats.max_health))
	flash_timer = 0.15
	queue_redraw()
	if health <= 0:
		die()


func die() -> void:
	if is_dead:
		return
	is_dead = true
	died.emit()
