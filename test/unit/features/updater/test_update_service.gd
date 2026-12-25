extends GdUnitTestSuite

## Unit tests for UpdateService decision logic.


func test_evaluate_manifest_detects_newer_version() -> void:
	var service: UpdateService = UpdateService.new()
	service.current_version = "1.0.0"

	var decision: Dictionary = service.evaluate_manifest({"version": "1.1.0"})

	assert_str(str(decision.get("status", ""))).is_equal("update_available")
	assert_str(str(decision.get("latest", ""))).is_equal("1.1.0")
	service.free()


func test_evaluate_manifest_reports_up_to_date() -> void:
	var service: UpdateService = UpdateService.new()
	service.current_version = "1.0.0"

	var decision: Dictionary = service.evaluate_manifest({"version": "1.0.0"})

	assert_str(str(decision.get("status", ""))).is_equal("up_to_date")
	service.free()


func test_evaluate_manifest_treats_older_as_up_to_date() -> void:
	var service: UpdateService = UpdateService.new()
	service.current_version = "2.0.0"

	var decision: Dictionary = service.evaluate_manifest({"version": "1.9.9"})

	assert_str(str(decision.get("status", ""))).is_equal("up_to_date")
	service.free()
