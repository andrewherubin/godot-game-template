extends GdUnitTestSuite

## Unit tests for NetConfig.


func test_normalize_address_trims_whitespace() -> void:
	assert_str(NetConfig.normalize_address("  100.1.2.3  ")).is_equal("100.1.2.3")


func test_is_valid_port() -> void:
	assert_bool(NetConfig.is_valid_port(1)).is_true()
	assert_bool(NetConfig.is_valid_port(7000)).is_true()
	assert_bool(NetConfig.is_valid_port(65535)).is_true()
	assert_bool(NetConfig.is_valid_port(0)).is_false()
	assert_bool(NetConfig.is_valid_port(65536)).is_false()


func test_parse_port_accepts_valid_number() -> void:
	var result: Dictionary = NetConfig.parse_port("7000")

	assert_bool(bool(result.get("ok", false))).is_true()
	assert_int(int(result.get("port", 0))).is_equal(7000)


func test_parse_port_rejects_invalid_input() -> void:
	assert_bool(bool(NetConfig.parse_port("abc").get("ok", false))).is_false()
	assert_bool(bool(NetConfig.parse_port("0").get("ok", false))).is_false()
	assert_bool(bool(NetConfig.parse_port("-1").get("ok", false))).is_false()


func test_validate_join_requires_address() -> void:
	var result: Dictionary = NetConfig.validate_join("   ", 7000)

	assert_bool(bool(result.get("ok", false))).is_false()


func test_validate_join_accepts_tailscale_ip() -> void:
	var result: Dictionary = NetConfig.validate_join("100.101.102.103", 7000)

	assert_bool(bool(result.get("ok", false))).is_true()
	assert_str(str(result.get("address", ""))).is_equal("100.101.102.103")
	assert_int(int(result.get("port", 0))).is_equal(7000)


func test_validate_host_rejects_bad_port() -> void:
	var result: Dictionary = NetConfig.validate_host(0)

	assert_bool(bool(result.get("ok", false))).is_false()


func test_make_connection_hint() -> void:
	assert_str(NetConfig.make_connection_hint("100.1.2.3", 7000)).is_equal("100.1.2.3:7000")
	assert_str(NetConfig.make_connection_hint("", 7000)).is_equal("<host-tailscale-ip>:7000")
