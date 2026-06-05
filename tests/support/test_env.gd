class_name XboxTestEnv
extends RefCounted

const LIVE_TESTS_ENV := "LIVE_TESTS"
const LIVE_WRITE_TESTS_ENV := "LIVE_WRITE_TESTS"
const DEFAULT_SETTLE_MSEC := 30000
const DEFAULT_POLL_INTERVAL_MSEC := 250

static var _cached_run_id := ""


static func live_tests_enabled() -> bool:
	return OS.get_environment(LIVE_TESTS_ENV) == "1"


static func live_write_tests_enabled() -> bool:
	if not live_tests_enabled():
		return false
	return OS.get_environment(LIVE_WRITE_TESTS_ENV) == "1"


static func unique_run_id() -> String:
	if not _cached_run_id.is_empty():
		return _cached_run_id

	var dt := Time.get_datetime_dict_from_system()
	var stamp := "%04d%02d%02d%02d%02d%02d" % [
		int(dt.get("year", 0)),
		int(dt.get("month", 0)),
		int(dt.get("day", 0)),
		int(dt.get("hour", 0)),
		int(dt.get("minute", 0)),
		int(dt.get("second", 0)),
	]
	var suffix := "%04x" % (randi() & 0xFFFF)
	_cached_run_id = "xboxfleet-" + stamp + "-" + suffix
	return _cached_run_id


static func poll_until(pollable: Callable, total_msec: int = DEFAULT_SETTLE_MSEC, interval_msec: int = DEFAULT_POLL_INTERVAL_MSEC) -> Variant:
	if not pollable.is_valid():
		return null

	var step_msec := interval_msec if interval_msec > 0 else DEFAULT_POLL_INTERVAL_MSEC
	var tree := Engine.get_main_loop() as SceneTree
	var started_msec := Time.get_ticks_msec()

	while true:
		var value: Variant = pollable.call()
		if _poll_value_is_present(value):
			return value
		if Time.get_ticks_msec() - started_msec >= total_msec:
			return null
		if tree != null:
			await tree.create_timer(float(step_msec) / 1000.0).timeout
		else:
			OS.delay_msec(step_msec)

	return null


static func _poll_value_is_present(value: Variant) -> bool:
	if value == null:
		return false
	match typeof(value):
		TYPE_BOOL:
			return bool(value)
		TYPE_STRING, TYPE_STRING_NAME:
			return not str(value).is_empty()
		TYPE_ARRAY, TYPE_PACKED_STRING_ARRAY, TYPE_PACKED_BYTE_ARRAY, \
		TYPE_PACKED_INT32_ARRAY, TYPE_PACKED_INT64_ARRAY, \
		TYPE_PACKED_FLOAT32_ARRAY, TYPE_PACKED_FLOAT64_ARRAY, \
		TYPE_PACKED_VECTOR2_ARRAY, TYPE_PACKED_VECTOR3_ARRAY, \
		TYPE_PACKED_COLOR_ARRAY:
			return value.size() > 0
		TYPE_DICTIONARY:
			return not value.is_empty()
		_:
			return true
