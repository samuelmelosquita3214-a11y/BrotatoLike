extends RefCounted
## Pure target-cache policy for the automatic weapon.

const REFRESH_INTERVAL := 0.18


static func should_refresh(timer: float, has_target: bool, target_valid: bool, target_dead: bool) -> bool:
	if timer <= 0.0:
		return true
	return has_target and (not target_valid or target_dead)
