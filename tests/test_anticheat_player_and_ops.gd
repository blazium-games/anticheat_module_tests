extends AutoworkTest


func _after_each() -> void:
	if Engine.has_singleton("Anticheat"):
		var ac := Engine.get_singleton("Anticheat")
		for slot in [0, 1, 2, 3, 4, 5, 7]:
			ac.unbind_player(slot)


func test_bind_and_unbind_player_mapping() -> void:
	var ac := Engine.get_singleton("Anticheat")
	assert_eq(ac.player_client_index("player_alpha"), -1)

	ac.bind_player(3, "player_alpha")
	assert_eq(ac.player_client_index("player_alpha"), 3)

	ac.bind_player(5, "player_beta")
	assert_eq(ac.player_client_index("player_beta"), 5)

	ac.unbind_player(3)
	assert_eq(ac.player_client_index("player_alpha"), -1)
	assert_eq(ac.player_client_index("player_beta"), 5)


func test_apply_ops_line_emits_all_ops_signals_and_kicks_bound_players() -> void:
	var ac := Engine.get_singleton("Anticheat")
	watch_signals(ac)

	# Malformed JSON still emits ops_action and must not crash.
	ac.apply_ops_line("{not valid json")
	assert_signal_emit_count(ac, "ops_action", 1)

	# Message & GlobalMessage
	ac.apply_ops_line("{\"event\":\"Message\",\"player_id\":\"bob\",\"pairs\":{\"text\":\"hello bob\"}}")
	assert_signal_emitted_with_parameters(ac, "ops_message", ["bob", "hello bob"])

	ac.apply_ops_line("{\"event\":\"GlobalMessage\",\"pairs\":{\"text\":\"server restart\"}}")
	assert_signal_emitted_with_parameters(ac, "ops_global_message", ["server restart"])

	# Warn, Mute, Unmute, Spectate, Kill, Teleport, Note
	ac.apply_ops_line("{\"event\":\"Warn\",\"player_id\":\"bob\",\"pairs\":{\"text\":\"watch out\"}}")
	assert_signal_emitted_with_parameters(ac, "ops_warn", ["bob", "watch out"])

	ac.apply_ops_line("{\"event\":\"Mute\",\"player_id\":\"bob\",\"pairs\":{\"text\":\"muted\",\"until_unix\":12345}}")
	assert_signal_emitted_with_parameters(ac, "ops_mute", ["bob", "muted", 12345])

	ac.apply_ops_line("{\"event\":\"Unmute\",\"player_id\":\"bob\"}")
	assert_signal_emitted_with_parameters(ac, "ops_unmute", ["bob"])

	ac.apply_ops_line("{\"event\":\"Spectate\",\"player_id\":\"bob\",\"pairs\":{\"text\":\"spec\",\"until_unix\":67890}}")
	assert_signal_emitted_with_parameters(ac, "ops_spectate", ["bob", "spec", 67890])

	ac.apply_ops_line("{\"event\":\"Kill\",\"player_id\":\"bob\"}")
	assert_signal_emitted_with_parameters(ac, "ops_kill", ["bob"])

	ac.apply_ops_line("{\"event\":\"Teleport\",\"player_id\":\"bob\",\"pairs\":{\"region\":\"arena\",\"x\":1.5,\"y\":2.5,\"z\":3.5}}")
	assert_signal_emitted_with_parameters(ac, "ops_teleport", ["bob", "arena", 1.5, 2.5, 3.5])

	# Note is audit-only (emits ops_action without throwing).
	ac.apply_ops_line("{\"event\":\"Note\",\"player_id\":\"bob\",\"pairs\":{\"text\":\"audit flag\"}}")

	# Kick / KickMsg / Timeout against bound players unbind them and emit server_drop_client.
	ac.bind_player(2, "alice")
	ac.apply_ops_line("{\"event\":\"Kick\",\"player_id\":\"unmapped_user\"}")
	assert_eq(ac.player_client_index("alice"), 2, "Unmapped kick should not affect bound players")

	ac.apply_ops_line("{\"event\":\"Kick\",\"player_id\":\"alice\",\"pairs\":{\"reason\":\"integrity\"}}")
	assert_eq(ac.player_client_index("alice"), -1, "Kick should unbind player slot")
	assert_signal_emitted_with_parameters(ac, "server_drop_client", [2, "integrity"])

	ac.bind_player(4, "charlie")
	ac.apply_ops_line("{\"event\":\"KickMsg\",\"player_id\":\"charlie\",\"pairs\":{\"text\":\"goodbye\"}}")
	assert_eq(ac.player_client_index("charlie"), -1)
	assert_signal_emitted_with_parameters(ac, "ops_warn", ["charlie", "goodbye"])
	assert_signal_emitted_with_parameters(ac, "server_drop_client", [4, "goodbye"])

	ac.bind_player(7, "dana")
	ac.apply_ops_line("{\"event\":\"Timeout\",\"player_id\":\"dana\",\"pairs\":{\"reason\":\"cooldown\"}}")
	assert_eq(ac.player_client_index("dana"), -1)
	assert_signal_emitted_with_parameters(ac, "server_drop_client", [7, "cooldown"])


func test_apply_ops_line_screenshot_headless_does_not_crash() -> void:
	var ac := Engine.get_singleton("Anticheat")
	var seen: Array = []
	var cb := func(ev: String, pid: String, data: Dictionary) -> void:
		seen.append(ev)
	ac.ops_action.connect(cb)
	ac.apply_ops_line("{\"event\":\"Screenshot\",\"player_id\":\"bob\"}")
	ac.apply_ops_line("{\"event\":\"ScreenshotBack\",\"player_id\":\"bob\"}")
	ac.ops_action.disconnect(cb)
	assert_eq(seen.size(), 2)
