extends GdUnitTestSuite

## Unit tests for UpdateManifest parsing/validation.


func test_parse_json_accepts_valid_manifest() -> void:
	var json: String = '{"version":"1.2.3","url":"https://example.com/game-setup.exe","notes":"Fixes"}'
	var result: Dictionary = UpdateManifest.parse_json(json)

	assert_bool(bool(result.get("ok", false))).is_true()
	assert_str(str(result.get("version", ""))).is_equal("1.2.3")
	assert_str(str(result.get("url", ""))).is_equal("https://example.com/game-setup.exe")
	assert_str(str(result.get("notes", ""))).is_equal("Fixes")


func test_parse_json_rejects_invalid_json() -> void:
	var result: Dictionary = UpdateManifest.parse_json("{not json")

	assert_bool(bool(result.get("ok", false))).is_false()


func test_from_dict_requires_version_and_url() -> void:
	var missing_version: Dictionary = UpdateManifest.from_dict({"url": "https://example.com/a.exe"})
	var missing_url: Dictionary = UpdateManifest.from_dict({"version": "1.0.0"})

	assert_bool(bool(missing_version.get("ok", false))).is_false()
	assert_bool(bool(missing_url.get("ok", false))).is_false()


func test_from_dict_rejects_invalid_version() -> void:
	var result: Dictionary = UpdateManifest.from_dict({"version": "1.x", "url": "https://example.com/a.exe"})

	assert_bool(bool(result.get("ok", false))).is_false()


func test_from_dict_rejects_non_http_url() -> void:
	var result: Dictionary = UpdateManifest.from_dict({"version": "1.0.0", "url": "ftp://example.com/a.exe"})

	assert_bool(bool(result.get("ok", false))).is_false()


func test_from_dict_normalizes_version() -> void:
	var result: Dictionary = UpdateManifest.from_dict({"version": "v2.0.0", "url": "https://example.com/a.exe"})

	assert_bool(bool(result.get("ok", false))).is_true()
	assert_str(str(result.get("version", ""))).is_equal("2.0.0")
