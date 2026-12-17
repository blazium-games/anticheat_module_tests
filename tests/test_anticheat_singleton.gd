extends AutoworkTest


func _after_each() -> void:
	if Engine.has_singleton("Anticheat"):
		var ac := Engine.get_singleton("Anticheat")
		if ac.is_initialized() or ac.is_server_initialized():
			ac.shutdown()


func test_singleton_and_class_registration() -> void:
	assert_true(ClassDB.class_exists("Anticheat"), "Anticheat class should be registered")
	assert_true(Engine.has_singleton("Anticheat"), "Anticheat singleton should be registered")
	var ac := Engine.get_singleton("Anticheat")
	assert_not_null(ac)

	if Engine.is_editor_hint() or ClassDB.class_exists("EditorPlugin"):
		assert_true(ClassDB.class_exists("AnticheatEditorPlugin"), "AnticheatEditorPlugin should be registered in editor builds")


func test_project_settings_defaults() -> void:
	assert_true(ProjectSettings.has_setting("anticheat/require_agent"))
	assert_true(ProjectSettings.has_setting("anticheat/ops/mode"))
	assert_true(ProjectSettings.has_setting("anticheat/ops/address"))
	assert_true(ProjectSettings.has_setting("anticheat/ops/port"))
	assert_true(ProjectSettings.has_setting("anticheat/ops/timeout_s"))
	assert_true(ProjectSettings.has_setting("anticheat/export/bin_dir"))
	assert_true(ProjectSettings.has_setting("anticheat/verify_runtime_signature"))


func test_all_signals_exist_on_singleton() -> void:
	var ac := Engine.get_singleton("Anticheat")
	var expected_signals := [
		"outgoing_packet",
		"outgoing_server_packet",
		"server_drop_client",
		"screenshot_ready",
		"ops_action",
		"ops_message",
		"ops_global_message",
		"ops_warn",
		"ops_mute",
		"ops_unmute",
		"ops_spectate",
		"ops_kill",
		"ops_teleport",
		"ops_screenshot_request",
	]
	for sig in expected_signals:
		assert_has_signal(ac, sig, "Anticheat should expose signal '%s'" % sig)


func test_graceful_behavior_when_agent_binaries_absent() -> void:
	var ac := Engine.get_singleton("Anticheat")

	if not ac.is_available():
		assert_ne(ac.initialize(), 0, "initialize() should fail cleanly when bzcl binary is absent")
		assert_false(ac.is_initialized())
		assert_false(ac.is_enabled())
		assert_ne(ac.submit_command("screenshot"), 0, "submit_command() should return error when uninitialized")
		assert_ne(ac.submit_packet(PackedByteArray([1, 2, 3])), 0, "submit_packet() should return error when uninitialized")

	if not ac.get_server_available():
		assert_ne(ac.sv_initialize(), 0, "sv_initialize() should fail cleanly when bzsv/bzgb binaries are absent")
		assert_false(ac.is_server_initialized())
		assert_ne(ac.ops_connect(), 0, "ops_connect() should fail cleanly without server runtime")
		assert_false(ac.is_ops_connected())
		assert_ne(ac.sv_client_join(0), 0, "sv_client_join() should fail cleanly when server is uninitialized")
		assert_ne(ac.sv_on_packet(0, PackedByteArray([4, 5])), 0, "sv_on_packet() should fail cleanly when server is uninitialized")
		assert_ne(ac.gb_send(PackedByteArray([10])), 0, "gb_send() should fail cleanly when ops is not connected")

	# tick() and shutdown() must always be safe no-ops when uninitialized.
	ac.tick(0)
	ac.shutdown()
	assert_false(ac.is_initialized())
	assert_false(ac.is_server_initialized())
