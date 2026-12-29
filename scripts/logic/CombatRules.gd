extends RefCounted
## Pure critical-hit rules for weapon combat.

const DEFAULT_MULTIPLIER := 1.75
const MAX_CHANCE := 0.75


static func normalized_chance(chance: float) -> float:
	return clampf(chance, 0.0, MAX_CHANCE)


static func roll_critical(chance: float, rng: RandomNumberGenerator = null) -> bool:
	var roll := randf()
	if rng != null:
		roll = rng.randf()
	return roll < normalized_chance(chance)


static func damage_for_hit(base_damage: int, critical: bool, multiplier: float = DEFAULT_MULTIPLIER) -> int:
	var safe_damage := maxi(0, base_damage)
	if safe_damage == 0 or not critical:
		return safe_damage
	return maxi(1, roundi(float(safe_damage) * maxf(1.0, multiplier)))
