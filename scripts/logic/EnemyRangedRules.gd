extends RefCounted
## Pure movement and firing rules for ranged enemies.

const PREFERRED_DISTANCE := 220.0
const MIN_DISTANCE := 165.0
const MAX_DISTANCE := 275.0
const ATTACK_RANGE := 420.0
const MIN_ATTACK_RANGE := 120.0
const ATTACK_COOLDOWN := 2.4


static func movement_direction(to_player: Vector2) -> Vector2:
	var distance_squared := to_player.length_squared()
	if distance_squared > MAX_DISTANCE * MAX_DISTANCE:
		return to_player.normalized()
	if distance_squared < MIN_DISTANCE * MIN_DISTANCE:
		return -to_player.normalized()
	return Vector2.ZERO


static func can_fire(distance: float, cooldown: float) -> bool:
	return cooldown <= 0.0 and distance >= MIN_ATTACK_RANGE and distance <= ATTACK_RANGE


static func cooldown_after_shot() -> float:
	return ATTACK_COOLDOWN
