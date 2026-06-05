extends AutoworkTest

const TestEnv = preload("res://tests/support/test_env.gd")

const DEFAULT_ASYNC_TIMEOUT_MSEC := 5000
const ASYNC_POLL_INTERVAL_MSEC := 10
const FLOAT_EPSILON := 0.0001
const EMBED_DISPATCH_SETTING := "gdk/runtime/embed_dispatch"
const INITIALIZE_ON_STARTUP_SETTING := "gdk/runtime/initialize_on_startup"
const AUTO_ADD_PRIMARY_USER_SETTING := "gdk/runtime/auto_add_primary_user"


func _before_all() -> void:
	before_all()


func _after_all() -> void:
	after_all()


func _before_each() -> void:
	before_each()


func _after_each() -> void:
	after_each()


func before_all() -> void:
	pass


func after_all() -> void:
	pass


func before_each() -> void:
	reset_runtime()


func after_each() -> void:
	reset_runtime()


func get_class_constant(target_class: String, constant_name: String) -> int:
	if not ClassDB.class_exists(target_class):
		return -1
	return ClassDB.class_get_integer_constant(target_class, constant_name)


func get_gdk() -> Object:
	if Engine.has_singleton("GDK"):
		return Engine.get_singleton("GDK")
	return null


func reset_runtime() -> void:
	var gdk: Object = get_gdk()
	if gdk != null:
		gdk.shutdown()


func initialize_runtime() -> Variant:
	var gdk: Object = get_gdk()
	if gdk == null:
		return null
	reset_runtime()
	return gdk.initialize()


func pending_unless_runtime_available() -> bool:
	if get_gdk() == null:
		pending("GDK singleton is not available in this build")
		return true
	var gdk: Object = get_gdk()
	if not gdk.is_available():
		pending("GDK runtime is not available (stub build or GDK not linked)")
		return true
	return false


func get_embed_dispatch_enabled() -> bool:
	return bool(ProjectSettings.get_setting(EMBED_DISPATCH_SETTING, true))


func set_embed_dispatch_enabled(enabled: bool) -> void:
	ProjectSettings.set_setting(EMBED_DISPATCH_SETTING, enabled)


func get_setting_default(setting_name: String):
	if ProjectSettings.property_can_revert(setting_name):
		return ProjectSettings.property_get_revert(setting_name)
	return null


func track_signal(async_signal: Signal) -> Dictionary:
	var state := {
		"completed": false,
		"result": null,
	}
	if typeof(async_signal) != TYPE_SIGNAL:
		return state
	async_signal.connect(
		func(result):
			state["completed"] = true
			state["result"] = result,
		CONNECT_ONE_SHOT)
	return state


func await_completion_state(state: Dictionary, timeout_msec: int = DEFAULT_ASYNC_TIMEOUT_MSEC) -> Variant:
	var gdk: Object = get_gdk()
	var main_loop: MainLoop = Engine.get_main_loop()
	var started_msec := Time.get_ticks_msec()
	while not bool(state.get("completed", false)):
		if gdk != null:
			gdk.dispatch()
		if Time.get_ticks_msec() - started_msec >= timeout_msec:
			return null
		if main_loop != null and main_loop.has_signal("process_frame"):
			await main_loop.process_frame
		else:
			OS.delay_msec(ASYNC_POLL_INTERVAL_MSEC)

	if gdk != null:
		gdk.dispatch()
	return state.get("result")


func await_completion(async_signal: Variant, timeout_msec: int = DEFAULT_ASYNC_TIMEOUT_MSEC) -> Variant:
	if typeof(async_signal) != TYPE_SIGNAL:
		return null
	return await await_completion_state(track_signal(async_signal), timeout_msec)


func await_completion_state_no_dispatch(state: Dictionary, timeout_msec: int = DEFAULT_ASYNC_TIMEOUT_MSEC) -> Variant:
	var main_loop: MainLoop = Engine.get_main_loop()
	if main_loop == null or not main_loop.has_signal("process_frame"):
		return null

	var started_msec := Time.get_ticks_msec()
	while not bool(state.get("completed", false)):
		if Time.get_ticks_msec() - started_msec >= timeout_msec:
			return null
		await main_loop.process_frame

	return state.get("result")


func await_completion_no_dispatch(async_signal: Variant, timeout_msec: int = DEFAULT_ASYNC_TIMEOUT_MSEC) -> Variant:
	if typeof(async_signal) != TYPE_SIGNAL:
		return null
	return await await_completion_state_no_dispatch(track_signal(async_signal), timeout_msec)


func advance_process_frames(frame_count: int) -> bool:
	var main_loop: MainLoop = Engine.get_main_loop()
	if main_loop == null or not main_loop.has_signal("process_frame"):
		return false
	for _frame_index: int in range(frame_count):
		await main_loop.process_frame
	return true


func ensure_primary_user(timeout_msec: int = DEFAULT_ASYNC_TIMEOUT_MSEC) -> Dictionary:
	var outcome := {
		"had_existing_user": false,
		"signal": null,
		"op": null,
		"result": null,
		"user": null,
	}

	var gdk: Object = get_gdk()
	if gdk == null:
		return outcome

	var users: Object = gdk.get_users()
	if users == null:
		return outcome

	var primary_user: Variant = users.get_primary_user()
	if primary_user != null:
		outcome["had_existing_user"] = true
		outcome["user"] = primary_user
		return outcome

	var completion_signal: Variant = users.add_default_user_async()
	outcome["signal"] = completion_signal
	outcome["op"] = completion_signal
	if typeof(completion_signal) != TYPE_SIGNAL:
		return outcome

	var result: Variant = await await_completion(completion_signal, timeout_msec)
	outcome["result"] = result
	if result != null and result.ok and result.data != null:
		outcome["user"] = result.data
	else:
		outcome["user"] = users.get_primary_user()
	return outcome


func assert_result_ok(result: Variant, name: String) -> void:
	assert_true(result != null, "%s returns GDKResult" % name)
	if result == null:
		return
	assert_true(result.ok, "%s result.ok == true" % name)


func assert_result_failed(result: Variant, name: String) -> void:
	assert_true(result != null, "%s returns GDKResult" % name)
	if result == null:
		return
	assert_false(result.ok, "%s result.ok == false" % name)


func assert_result_error(result: Variant, expected_code: String, name: String) -> void:
	assert_true(result != null, "%s returns GDKResult" % name)
	if result == null:
		return
	assert_false(result.ok, "%s result.ok == false" % name)
	assert_eq(result.code, expected_code, "%s error code" % name)
	assert_true(result.message.length() > 0, "%s error message present" % name)


func assert_signal_result_error(async_signal: Variant, expected_code: String, name: String, timeout_msec: int = DEFAULT_ASYNC_TIMEOUT_MSEC) -> void:
	assert_eq(typeof(async_signal), TYPE_SIGNAL, "%s returns completion Signal" % name)
	if typeof(async_signal) != TYPE_SIGNAL:
		return
	assert_result_error(await await_completion(async_signal, timeout_msec), expected_code, name)


func instantiate_class(target_class: String):
	if not ClassDB.class_exists(target_class) or not ClassDB.can_instantiate(target_class):
		return null
	return ClassDB.instantiate(target_class)


func is_class_instance(value: Variant, target_class: String) -> bool:
	if value == null or typeof(value) != TYPE_OBJECT:
		return false
	var object_value: Object = value
	return object_value.is_class(target_class)


func assert_object_is(value: Variant, target_class: String, name: String) -> void:
	assert_true(is_class_instance(value, target_class), name)


func assert_has_method_named(obj: Object, method_name: String, test_name: String = "") -> void:
	var label := test_name if test_name else "%s.%s() exists" % [obj.get_class(), method_name]
	assert_true(obj.has_method(method_name), label)


func assert_has_signal_named(obj: Object, signal_name: String, test_name: String = "") -> void:
	var label := test_name if test_name else "%s.%s signal exists" % [obj.get_class(), signal_name]
	assert_true(obj.has_signal(signal_name), label)


func assert_dict_has_key(dictionary: Dictionary, key: String, name: String) -> void:
	assert_true(dictionary.has(key), name)


func assert_eq_approx(actual: float, expected: float, name: String, eps: float = FLOAT_EPSILON) -> void:
	if absf(actual - expected) <= eps:
		assert_true(true, "%s ≈ %s" % [name, str(expected)])
	else:
		assert_true(false, "%s expected ≈ %s, got %s" % [name, str(expected), str(actual)])


func disconnect_signal_handlers(obj: Object, signal_names: Array) -> void:
	for signal_name: String in signal_names:
		for conn: Dictionary in obj.get_signal_connection_list(signal_name):
			obj.disconnect(signal_name, conn["callable"])


func requires_live() -> bool:
	if not TestEnv.live_tests_enabled():
		pending("Tier=live_read: skipped without LIVE_TESTS=1")
		return false
	return true


func requires_live_write() -> bool:
	if not TestEnv.live_tests_enabled():
		pending("Tier=live_write: skipped without LIVE_TESTS=1")
		return false
	if not TestEnv.live_write_tests_enabled():
		pending("Tier=live_write: skipped without LIVE_WRITE_TESTS=1")
		return false
	return true


func pending_unless_live() -> bool:
	return not requires_live()


func pending_unless_live_write() -> bool:
	return not requires_live_write()


func pending_unless_package_enumeration_available(package_service: Object) -> bool:
	if package_service == null:
		pending("GDK.package service unavailable")
		return true
	var identifier_result = package_service.get_current_process_package_identifier()
	if identifier_result != null and not identifier_result.ok and str(identifier_result.code) == "package_identifier_unavailable":
		pending("Skipped: running as loose/unpackaged app (no packaged identity)")
		return true
	return false


func with_unique_id(prefix: String) -> String:
	return prefix + "-" + TestEnv.unique_run_id()
