extends RefCounted
## Pure enemy damage and defeat-state rules.

static func can_receive_damage(is_dead: bool) -> bool:
	return not is_dead


static func remaining_health(current_health: int, incoming_damage: int) -> int:
	return maxi(0, current_health - maxi(0, incoming_damage))
