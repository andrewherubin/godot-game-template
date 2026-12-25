extends GdUnitTestSuite

## Unit tests for main scene logic.


func test_build_welcome_message_uses_app_name() -> void:
	var main_script: GDScript = load("res://src/main/main.gd")
	var main_node: Node2D = main_script.new()

	var message: String = main_node.build_welcome_message("My Game")

	assert_str(message).is_equal("Welcome to My Game")
	main_node.free()


func test_build_welcome_message_falls_back_when_name_is_blank() -> void:
	var main_script: GDScript = load("res://src/main/main.gd")
	var main_node: Node2D = main_script.new()

	var message: String = main_node.build_welcome_message("   ")

	assert_str(message).is_equal("Welcome!")
	main_node.free()
