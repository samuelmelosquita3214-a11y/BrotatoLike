extends RefCounted
## Pure damage rules shared by player combat and headless tests.

static func can_receive_hit(is_dead: bool, invulnerability_remaining: float) -> bool:
	return not is_dead and invulnerability_remaining <= 0.0


static func damage_after_armor(incoming_damage: int, armor: int) -> int:
	return maxi(1, incoming_damage - maxi(0, armor))
