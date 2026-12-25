class_name UpdateService
extends Node
## Checks a remote JSON manifest for updates and exposes the result to UI.
##
## This node handles the network request. Parsing/decision logic lives in
## VersionUtils/UpdateManifest so it can be unit tested.

signal check_started
signal update_available(current_version: String, latest_version: String, manifest: Dictionary)
signal up_to_date(current_version: String)
signal check_failed(reason: String)

@export var manifest_url: String = ""
@export var current_version: String = ""

var _http: HTTPRequest
var _last_manifest: Dictionary = {}


func _ready() -> void:
	_http = HTTPRequest.new()
	_http.name = "UpdateHTTPRequest"
	add_child(_http)
	_http.request_completed.connect(_on_request_completed)

	if current_version.strip_edges().is_empty():
		current_version = _get_project_version()


func check_for_updates() -> void:
	if manifest_url.strip_edges().is_empty():
		check_failed.emit("Manifest URL is not configured")
		return
	check_started.emit()
	var err: Error = _http.request(manifest_url)
	if err != OK:
		check_failed.emit("Failed to start update check (error %s)" % err)


func get_last_manifest() -> Dictionary:
	return _last_manifest.duplicate(true)


func open_update_url() -> Error:
	var url: String = str(_last_manifest.get("url", ""))
	if url.is_empty():
		return ERR_DOES_NOT_EXIST
	return OS.shell_open(url)


func evaluate_manifest(manifest: Dictionary) -> Dictionary:
	## Pure decision helper (testable via a service instance).
	var latest: String = str(manifest.get("version", "0.0.0"))
	if VersionUtils.is_newer(latest, current_version):
		return {"status": "update_available", "latest": latest}
	return {"status": "up_to_date", "latest": latest}


func _on_request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS:
		check_failed.emit("Network error (result %s)" % result)
		return
	if response_code < 200 or response_code >= 300:
		check_failed.emit("Update server returned HTTP %s" % response_code)
		return

	var text: String = body.get_string_from_utf8()
	var manifest_result: Dictionary = UpdateManifest.parse_json(text)
	if not bool(manifest_result.get("ok", false)):
		check_failed.emit(str(manifest_result.get("error", "Invalid manifest")))
		return

	_last_manifest = manifest_result
	var decision: Dictionary = evaluate_manifest(manifest_result)
	if str(decision.get("status", "")) == "update_available":
		update_available.emit(current_version, str(decision.get("latest", "")), _last_manifest)
	else:
		up_to_date.emit(current_version)


func _get_project_version() -> String:
	return str(ProjectSettings.get_setting("application/config/version", "0.0.0"))
