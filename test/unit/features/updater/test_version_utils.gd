extends GdUnitTestSuite

## Unit tests for VersionUtils.


func test_normalize_strips_v_prefix() -> void:
	assert_str(VersionUtils.normalize("v1.2.3")).is_equal("1.2.3")
	assert_str(VersionUtils.normalize("V1.2.3")).is_equal("1.2.3")


func test_parse_accepts_semver() -> void:
	var result: Dictionary = VersionUtils.parse("1.2.3")

	assert_bool(bool(result.get("ok", false))).is_true()
	assert_int(int(result.get("major", -1))).is_equal(1)
	assert_int(int(result.get("minor", -1))).is_equal(2)
	assert_int(int(result.get("patch", -1))).is_equal(3)


func test_parse_rejects_invalid_versions() -> void:
	assert_bool(VersionUtils.is_valid("1.2")).is_false()
	assert_bool(VersionUtils.is_valid("1.2.x")).is_false()
	assert_bool(VersionUtils.is_valid("")).is_false()
	assert_bool(VersionUtils.is_valid("1.2.3.4")).is_false()


func test_compare_orders_versions() -> void:
	assert_int(VersionUtils.compare("1.2.3", "1.2.3")).is_equal(0)
	assert_int(VersionUtils.compare("1.2.4", "1.2.3")).is_equal(1)
	assert_int(VersionUtils.compare("1.2.3", "1.2.4")).is_equal(-1)
	assert_int(VersionUtils.compare("2.0.0", "1.9.9")).is_equal(1)
	assert_int(VersionUtils.compare("1.10.0", "1.2.0")).is_equal(1)


func test_is_newer() -> void:
	assert_bool(VersionUtils.is_newer("1.0.1", "1.0.0")).is_true()
	assert_bool(VersionUtils.is_newer("1.0.0", "1.0.0")).is_false()
	assert_bool(VersionUtils.is_newer("0.9.9", "1.0.0")).is_false()
	assert_bool(VersionUtils.is_newer("v2.0.0", "1.9.9")).is_true()
