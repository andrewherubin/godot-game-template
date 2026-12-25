extends Control
## Simple host/join UI for LAN/Tailscale multiplayer.
## Tailscale tip: host shares their Tailscale IP (100.x.y.z); clients join that IP.

@export var net_session_path: NodePath

@onready var _address_input: LineEdit = %AddressInput
@onready var _port_input: LineEdit = %PortInput
@onready var _host_button: Button = %HostButton
@onready var _join_button: Button = %JoinButton
@onready var _disconnect_button: Button = %DisconnectButton
@onready var _status_label: Label = %StatusLabel

var _session: NetSession


func _ready() -> void:
	_port_input.text = str(NetConfig.DEFAULT_PORT)
	_host_button.pressed.connect(_on_host_pressed)
	_join_button.pressed.connect(_on_join_pressed)
	_disconnect_button.pressed.connect(_on_disconnect_pressed)
	_resolve_session()
	_refresh_status("Offline")


func _resolve_session() -> void:
	if net_session_path != NodePath(""):
		var node: Node = get_node_or_null(net_session_path)
		if node is NetSession:
			_bind_session(node as NetSession)
			return
	var sibling: Node = get_parent().get_node_or_null("NetSession") if get_parent() else null
	if sibling is NetSession:
		_bind_session(sibling as NetSession)


func _bind_session(session: NetSession) -> void:
	_session = session
	_session.hosted.connect(func(port: int) -> void: _refresh_status("Hosting on port %s (share your Tailscale IP)" % port))
	_session.joined.connect(func(address: String, port: int) -> void: _refresh_status("Connected to %s" % NetConfig.make_connection_hint(address, port)))
	_session.disconnected.connect(func(reason: String) -> void: _refresh_status("Offline: %s" % reason))
	_session.session_error.connect(func(reason: String) -> void: _refresh_status("Error: %s" % reason))


func _on_host_pressed() -> void:
	if not _ensure_session():
		return
	var port_result: Dictionary = NetConfig.parse_port(_port_input.text)
	if not bool(port_result.get("ok", false)):
		_refresh_status(str(port_result.get("error", "Invalid port")))
		return
	_session.host(int(port_result.get("port", NetConfig.DEFAULT_PORT)))


func _on_join_pressed() -> void:
	if not _ensure_session():
		return
	var port_result: Dictionary = NetConfig.parse_port(_port_input.text)
	if not bool(port_result.get("ok", false)):
		_refresh_status(str(port_result.get("error", "Invalid port")))
		return
	_session.join(_address_input.text, int(port_result.get("port", NetConfig.DEFAULT_PORT)))


func _on_disconnect_pressed() -> void:
	if _session == null:
		_refresh_status("Offline")
		return
	_session.disconnect_session("Disconnected by user")


func _ensure_session() -> bool:
	if _session == null:
		_resolve_session()
	if _session == null:
		_refresh_status("NetSession not configured")
		return false
	return true


func _refresh_status(text: String) -> void:
	_status_label.text = text
