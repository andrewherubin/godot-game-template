extends Node2D
## Main entry scene.
## Keep this thin: wire up the game and delegate to feature modules.

@onready var _label: Label = %Label


func _ready() -> void:
	_label.text = build_welcome_message(App.get_app_name())


func build_welcome_message(app_name: String) -> String:
	if app_name.strip_edges().is_empty():
		return "Welcome!"
	return "Welcome to %s" % app_name
