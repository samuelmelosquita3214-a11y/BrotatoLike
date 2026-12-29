extends RefCounted
## Pure projectile budget and fire cadence rules.

const MAX_LIVE_PROJECTILES := 80
const MIN_FIRE_RATE := 0.25
const MAX_FIRE_RATE := 8.0


static func can_spawn(active_projectiles: int) -> bool:
	return active_projectiles < MAX_LIVE_PROJECTILES


static func fire_interval(fire_rate: float) -> float:
	return 1.0 / clampf(fire_rate, MIN_FIRE_RATE, MAX_FIRE_RATE)
