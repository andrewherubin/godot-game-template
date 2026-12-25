class_name GameMath
extends RefCounted
## Small reusable math/helpers.
##
## Keep pure logic here so it is easy to test.

static func clamp_damage(amount: int) -> int:
	return maxi(amount, 0)


static func apply_damage(current_health: int, amount: int, max_health: int = 2147483647) -> int:
	var safe_health: int = clampi(current_health, 0, max_health)
	var safe_damage: int = clamp_damage(amount)
	return maxi(safe_health - safe_damage, 0)


static func health_percent(current_health: int, max_health: int) -> float:
	if max_health <= 0:
		return 0.0
	var clamped_health: int = clampi(current_health, 0, max_health)
	return float(clamped_health) / float(max_health)
