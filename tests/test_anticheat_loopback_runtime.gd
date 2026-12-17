extends AutoworkTest


func _after_each() -> void:
	if Engine.has_singleton("Anticheat"):
		var ac := Engine.get_singleton("Anticheat")
		ac.unbind_player(0)
		ac.shutdown()


func test_client_server_packet_handshake_loopback_when_runtime_present() -> void:
	var ac := Engine.get_singleton("Anticheat")
	if not ac.is_available() or not ac.get_server_available():
		assert_false(ac.is_initialized())
		assert_false(ac.is_server_initialized())
		pending("Anticheat private runtime binaries (bzcl/bzsv/bzgb) are not present next to executable")
		return

	assert_eq(ac.initialize(), 0, "Client runtime should initialize when available")
	assert_true(ac.is_initialized())
	assert_eq(ac.sv_initialize(), 0, "Server runtime should initialize when available")
	assert_true(ac.is_server_initialized())

	var stats := {"c2s": 0, "s2c": 0}
	var on_c2s := func(blob: PackedByteArray) -> void:
		stats["c2s"] += 1
		ac.sv_on_packet(0, blob)
	var on_s2c := func(_slot: int, blob: PackedByteArray) -> void:
		stats["s2c"] += 1
		ac.submit_packet(blob)

	ac.outgoing_packet.connect(on_c2s)
	ac.outgoing_server_packet.connect(on_s2c)

	ac.bind_player(0, "loopback_player")
	assert_eq(ac.sv_client_join(0), 0)
	for _i in range(5):
		ac.tick(0)

	assert_gt(stats["s2c"] + stats["c2s"], 0, "Handshake loopback should exchange at least one integrity packet")

	ac.outgoing_packet.disconnect(on_c2s)
	ac.outgoing_server_packet.disconnect(on_s2c)
	ac.sv_drop_client(0, "test_complete")
	ac.shutdown()
	assert_false(ac.is_initialized())
	assert_false(ac.is_server_initialized())
