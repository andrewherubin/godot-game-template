class_name VersionUtils
extends RefCounted
## Semantic version helpers for update checks.
## Supports simple "MAJOR.MINOR.PATCH" versions (optional leading "v").


static func normalize(version: String) -> String:
	var v: String = version.strip_edges()
	if v.begins_with("v") or v.begins_with("V"):
		v = v.substr(1)
	return v


static func parse(version: String) -> Dictionary:
	var v: String = normalize(version)
	var parts: PackedStringArray = v.split(".")
	if parts.size() != 3:
		return {"ok": false, "error": "Version must be MAJOR.MINOR.PATCH"}

	var numbers: Array[int] = []
	for part in parts:
		if not part.is_valid_int():
			return {"ok": false, "error": "Version parts must be integers"}
		var n: int = int(part)
		if n < 0:
			return {"ok": false, "error": "Version parts must be non-negative"}
		numbers.append(n)

	return {
		"ok": true,
		"major": numbers[0],
		"minor": numbers[1],
		"patch": numbers[2],
	}


static func is_valid(version: String) -> bool:
	return bool(parse(version).get("ok", false))


static func compare(a: String, b: String) -> int:
	## Returns -1 if a < b, 0 if equal, 1 if a > b.
	## Invalid versions are treated as 0.0.0.
	var pa: Dictionary = parse(a)
	var pb: Dictionary = parse(b)
	var av: Array[int] = [
		int(pa.get("major", 0)),
		int(pa.get("minor", 0)),
		int(pa.get("patch", 0)),
	]
	var bv: Array[int] = [
		int(pb.get("major", 0)),
		int(pb.get("minor", 0)),
		int(pb.get("patch", 0)),
	]
	for i in range(3):
		if av[i] < bv[i]:
			return -1
		if av[i] > bv[i]:
			return 1
	return 0


static func is_newer(candidate: String, current: String) -> bool:
	return compare(candidate, current) > 0
