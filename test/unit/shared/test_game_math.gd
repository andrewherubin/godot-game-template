extends GdUnitTestSuite

## Unit tests for GameMath.
## Keep tests deterministic and focused on one behavior each.


func test_clamp_damage_returns_zero_for_negative_values() -> void:
	var result: int = GameMath.clamp_damage(-5)

	assert_int(result).is_equal(0)


func test_clamp_damage_keeps_positive_values() -> void:
	var result: int = GameMath.clamp_damage(12)

	assert_int(result).is_equal(12)


func test_apply_damage_reduces_health() -> void:
	var result: int = GameMath.apply_damage(100, 30)

	assert_int(result).is_equal(70)


func test_apply_damage_clamps_to_zero() -> void:
	var result: int = GameMath.apply_damage(10, 999)

	assert_int(result).is_equal(0)


func test_apply_damage_ignores_negative_damage() -> void:
	var result: int = GameMath.apply_damage(50, -10)

	assert_int(result).is_equal(50)


func test_health_percent_returns_expected_ratio() -> void:
	var result: float = GameMath.health_percent(25, 100)

	assert_float(result).is_equal(0.25)


func test_health_percent_returns_zero_when_max_health_is_zero() -> void:
	var result: float = GameMath.health_percent(25, 0)

	assert_float(result).is_equal(0.0)


func test_health_percent_clamps_current_health() -> void:
	var result: float = GameMath.health_percent(150, 100)

	assert_float(result).is_equal(1.0)
