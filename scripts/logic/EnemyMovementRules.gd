extends RefCounted
## Pure steering helpers for lightweight enemy crowd separation.

static func steering_velocity(
		to_target: Vector2,
		separation_offsets: Array[Vector2],
		move_speed: float
) -> Vector2:
	var target_direction := to_target.normalized()
	var separation := Vector2.ZERO
	for offset in separation_offsets:
		var distance := offset.length()
		if distance > 0.001:
			separation += offset / maxf(distance * distance, 1.0)

	if separation.length_squared() > 0.000001:
		var blended_direction := (target_direction + separation.normalized() * 0.85).normalized()
		return blended_direction * maxf(move_speed, 0.0)
	return target_direction * maxf(move_speed, 0.0)
