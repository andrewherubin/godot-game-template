class_name NetSession
extends Node
## Minimal host/join multiplayer session using ENet.
##
## Intended usage with Tailscale:
## - Host runs the game and clicks Host (or starts a dedicated host).
## - Host shares their Tailscale IP (100.x.y.z) with players.
## - Players enter that IP + port and click Join.
## Tailscale provides LAN-like connectivity; the game still uses a normal host.

signal hosted(port: int)
signal joined(address: String, port: int)
signal disconnected(reason: String)
signal peer_connected(peer_id: int)
signal peer_disconnected(peer_id: int)
signal session_error(reason: String)

@export var default_port: int = NetConfig.DEFAULT_PORT
@export var max_clients: int = NetConfig.MAX_CLIENTS

var _peer: ENetMultiplayerPeer


func _ready() -> void:
	multiplayer.peer_connected.connect(func(id: int) -> void: peer_connected.emit(id))
	multiplayer.peer_disconnected.connect(func(id: int) -> void: peer_disconnected.emit(id))
	multiplayer.connected_to_server.connect(func() -> void: joined.emit(_last_address, _last_port))
	multiplayer.connection_failed.connect(func() -> void: _on_connection_failed())
	multiplayer.server_disconnected.connect(func() -> void: _on_server_disconnected())

var _last_address: String = ""
var _last_port: int = NetConfig.DEFAULT_PORT


func host(port: int = default_port) -> Dictionary:
	var validation: Dictionary = NetConfig.validate_host(port, max_clients)
	if not bool(validation.get("ok", false)):
		var reason: String = str(validation.get("error", "Invalid host config"))
		session_error.emit(reason)
		return validation

	_close_peer()
	_peer = ENetMultiplayerPeer.new()
	var err: Error = _peer.create_server(port, max_clients)
	if err != OK:
		_peer = null
		var reason: String = "Failed to host on port %s (error %s)" % [port, err]
		session_error.emit(reason)
		return {"ok": false, "error": reason}

	multiplayer.multiplayer_peer = _peer
	_last_address = "127.0.0.1"
	_last_port = port
	hosted.emit(port)
	return {"ok": true, "port": port}


func join(address: String, port: int = default_port) -> Dictionary:
	var validation: Dictionary = NetConfig.validate_join(address, port)
	if not bool(validation.get("ok", false)):
		var reason: String = str(validation.get("error", "Invalid join config"))
		session_error.emit(reason)
		return validation

	var clean_address: String = str(validation.get("address", ""))
	_close_peer()
	_peer = ENetMultiplayerPeer.new()
	var err: Error = _peer.create_client(clean_address, port)
	if err != OK:
		_peer = null
		var reason: String = "Failed to join %s:%s (error %s)" % [clean_address, port, err]
		session_error.emit(reason)
		return {"ok": false, "error": reason}

	multiplayer.multiplayer_peer = _peer
	_last_address = clean_address
	_last_port = port
	return {"ok": true, "address": clean_address, "port": port}


func disconnect_session(reason: String = "Disconnected") -> void:
	_close_peer()
	disconnected.emit(reason)


func is_active() -> bool:
	return multiplayer.multiplayer_peer != null and multiplayer.multiplayer_peer.get_connection_status() != MultiplayerPeer.CONNECTION_DISCONNECTED


func is_hosting() -> bool:
	return is_active() and multiplayer.is_server()


func get_status_text() -> String:
	if not is_active():
		return "Offline"
	if is_hosting():
		return "Hosting on port %s" % _last_port
	return "Connected to %s" % NetConfig.make_connection_hint(_last_address, _last_port)


func _close_peer() -> void:
	if multiplayer.multiplayer_peer != null:
		multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = null
	_peer = null


func _on_connection_failed() -> void:
	_close_peer()
	session_error.emit("Connection failed")
	disconnected.emit("Connection failed")


func _on_server_disconnected() -> void:
	_close_peer()
	disconnected.emit("Host disconnected")
