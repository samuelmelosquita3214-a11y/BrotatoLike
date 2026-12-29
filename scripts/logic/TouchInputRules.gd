extends RefCounted
## Pure touch-stick math shared by the mobile controller and headless tests.

const DEFAULT_DEADZONE_RATIO := 0.18


## Converts a drag offset into a normalized movement vector.
## Values outside the stick radius are clamped to unit length.
static func vector_from_offset(
	offset: Vector2,
	radius: float,
	deadzone_ratio: float = DEFAULT_DEADZONE_RATIO
) -> Vector2:
	if radius <= 0.0:
		return Vector2.ZERO
	var value: Vector2 = offset / radius
	var magnitude: float = value.length()
	if magnitude <= clampf(deadzone_ratio, 0.0, 0.95):
		return Vector2.ZERO
	if magnitude > 1.0:
		value /= magnitude
	return value
