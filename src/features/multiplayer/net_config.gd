class_name NetConfig
extends RefCounted
## Pure helpers for multiplayer host/join configuration.
## Tailscale is used as "LAN over the internet": players connect using the host's
## Tailscale IP (100.x.y.z) and the game port, just like a LAN address.

const DEFAULT_PORT: int = 7000
const MAX_PORT: int = 65535
const MAX_CLIENTS: int = 8


static func normalize_address(address: String) -> String:
	return address.strip_edges()


static func is_valid_port(port: int) -> bool:
	return port > 0 and port <= MAX_PORT


static func parse_port(port_text: String) -> Dictionary:
	var text: String = port_text.strip_edges()
	if not text.is_valid_int():
		return {"ok": false, "error": "Port must be a number"}
	var port: int = int(text)
	if not is_valid_port(port):
		return {"ok": false, "error": "Port must be between 1 and %s" % MAX_PORT}
	return {"ok": true, "port": port}


static func validate_join(address: String, port: int) -> Dictionary:
	var clean_address: String = normalize_address(address)
	if clean_address.is_empty():
		return {"ok": false, "error": "Host address is required"}
	if not is_valid_port(port):
		return {"ok": false, "error": "Port must be between 1 and %s" % MAX_PORT}
	return {"ok": true, "address": clean_address, "port": port}


static func validate_host(port: int, max_clients: int = MAX_CLIENTS) -> Dictionary:
	if not is_valid_port(port):
		return {"ok": false, "error": "Port must be between 1 and %s" % MAX_PORT}
	if max_clients < 1:
		return {"ok": false, "error": "Max clients must be at least 1"}
	return {"ok": true, "port": port, "max_clients": max_clients}


static func make_connection_hint(address: String, port: int) -> String:
	var clean: String = normalize_address(address)
	if clean.is_empty():
		clean = "<host-tailscale-ip>"
	return "%s:%s" % [clean, port]
