extends Control
## Simple update UI panel.
## Wire this to an UpdateService node (assign update_service_path or place as sibling).

@export var update_service_path: NodePath

@onready var _status_label: Label = %StatusLabel
@onready var _check_button: Button = %CheckButton
@onready var _open_button: Button = %OpenUpdateButton

var _service: UpdateService


func _ready() -> void:
	_open_button.visible = false
	_check_button.pressed.connect(_on_check_pressed)
	_open_button.pressed.connect(_on_open_pressed)
	_resolve_service()
	_set_status("Updates: not checked")


func _resolve_service() -> void:
	if update_service_path != NodePath(""):
		var node: Node = get_node_or_null(update_service_path)
		if node is UpdateService:
			_bind_service(node as UpdateService)
			return
	# Fallback: look for a sibling named UpdateService
	var sibling: Node = get_parent().get_node_or_null("UpdateService") if get_parent() else null
	if sibling is UpdateService:
		_bind_service(sibling as UpdateService)


func _bind_service(service: UpdateService) -> void:
	_service = service
	_service.check_started.connect(func() -> void: _set_status("Checking for updates..."))
	_service.up_to_date.connect(func(v: String) -> void: _set_status("Up to date (%s)" % v))
	_service.check_failed.connect(func(reason: String) -> void: _set_status("Update check failed: %s" % reason))
	_service.update_available.connect(_on_update_available)


func _on_check_pressed() -> void:
	if _service == null:
		_resolve_service()
	if _service == null:
		_set_status("Update service not configured")
		return
	_open_button.visible = false
	_service.check_for_updates()


func _on_update_available(current_version: String, latest_version: String, manifest: Dictionary) -> void:
	var notes: String = str(manifest.get("notes", ""))
	var text: String = "Update available: %s -> %s" % [current_version, latest_version]
	if not notes.is_empty():
		text += "\n%s" % notes
	_set_status(text)
	_open_button.visible = true


func _on_open_pressed() -> void:
	if _service == null:
		return
	var err: Error = _service.open_update_url()
	if err != OK:
		_set_status("Could not open update URL")


func _set_status(text: String) -> void:
	_status_label.text = text
