extends Node
## Global application service.
##
## Keep autoloads thin. Put real logic in src/shared/ or src/features/
## and call into it from here.

const APP_NAME: String = "Godot Game Template"
const APP_VERSION: String = "0.1.0"


func get_app_name() -> String:
	return APP_NAME


func get_app_version() -> String:
	return APP_VERSION


func get_version_string() -> String:
	return "%s v%s" % [APP_NAME, APP_VERSION]
