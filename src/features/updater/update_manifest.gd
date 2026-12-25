class_name UpdateManifest
extends RefCounted
## Parses and validates an update manifest (JSON dictionary).
##
## Expected shape:
## {
##   "version": "1.2.3",
##   "url": "https://example.com/MyGame-Setup.exe",
##   "notes": "Bug fixes",            (optional)
##   "sha256": "<hex>",               (optional)
##   "min_supported_version": "1.0.0" (optional)
## }

const REQUIRED_KEYS: Array[String] = ["version", "url"]


static func from_dict(data: Variant) -> Dictionary:
	if typeof(data) != TYPE_DICTIONARY:
		return {"ok": false, "error": "Manifest must be a JSON object"}

	var dict: Dictionary = data
	for key in REQUIRED_KEYS:
		if not dict.has(key):
			return {"ok": false, "error": "Manifest missing required key: %s" % key}

	var version: String = str(dict.get("version", ""))
	if not VersionUtils.is_valid(version):
		return {"ok": false, "error": "Manifest version is invalid: %s" % version}

	var url: String = str(dict.get("url", "")).strip_edges()
	if url.is_empty():
		return {"ok": false, "error": "Manifest url is empty"}
	if not (url.begins_with("https://") or url.begins_with("http://")):
		return {"ok": false, "error": "Manifest url must be http(s)"}

	var min_supported: String = str(dict.get("min_supported_version", "0.0.0"))
	if not VersionUtils.is_valid(min_supported):
		return {"ok": false, "error": "Manifest min_supported_version is invalid: %s" % min_supported}

	return {
		"ok": true,
		"version": VersionUtils.normalize(version),
		"url": url,
		"notes": str(dict.get("notes", "")),
		"sha256": str(dict.get("sha256", "")).strip_edges().to_lower(),
		"min_supported_version": VersionUtils.normalize(min_supported),
	}


static func parse_json(json_text: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(json_text)
	if parsed == null:
		return {"ok": false, "error": "Manifest is not valid JSON"}
	return from_dict(parsed)
