extends Control
## Lightweight left-side virtual joystick. It does not consume UI clicks.

const TouchInputRules = preload("res://scripts/logic/TouchInputRules.gd")
const JOYSTICK_RADIUS := 74.0

var active_touch_id: int = -1
var touch_origin: Vector2 = Vector2.ZERO
var touch_position: Vector2 = Vector2.ZERO


func _ready() -> void:
	add_to_group("touch_controls")
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_PAUSABLE


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return

	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			if active_touch_id == -1 and touch.position.x <= size.x * 0.55:
				active_touch_id = touch.index
				touch_origin = touch.position
				touch_position = touch.position
				queue_redraw()
		elif touch.index == active_touch_id:
			_reset_stick()
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if drag.index == active_touch_id:
			touch_position = drag.position
			queue_redraw()


func reset_input_state() -> void:
	_reset_stick()


func get_movement_vector() -> Vector2:
	if active_touch_id == -1:
		return Vector2.ZERO
	return TouchInputRules.vector_from_offset(
		touch_position - touch_origin,
		JOYSTICK_RADIUS
	)


func _reset_stick() -> void:
	active_touch_id = -1
	touch_origin = Vector2.ZERO
	touch_position = Vector2.ZERO
	queue_redraw()


func _draw() -> void:
	if active_touch_id == -1:
		return
	var offset: Vector2 = (touch_position - touch_origin).limit_length(JOYSTICK_RADIUS)
	draw_circle(touch_origin, JOYSTICK_RADIUS, Color(0.08, 0.10, 0.13, 0.48))
	draw_arc(touch_origin, JOYSTICK_RADIUS, 0.0, TAU, 48, Color(0.80, 0.86, 0.92, 0.78), 3.0)
	draw_circle(touch_origin + offset, 27.0, Color(0.30, 0.78, 0.95, 0.82))
	draw_arc(touch_origin + offset, 27.0, 0.0, TAU, 32, Color(0.92, 0.97, 1.0, 0.95), 2.0)
