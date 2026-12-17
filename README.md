# anticheat_module_tests

Autowork test suite for the Blazium `anticheat` module.

## Supported Engine Branches

- `blazium_4.8`

## Running Locally

```bash
blazium --headless --editor --path . -s run_tests.gd
```

With JUnit output:

```bash
blazium --headless --editor --path . -s run_tests.gd --aw-junit=results/junit.xml
```

## Test Coverage

| Test File | Classes Covered | Key Scenarios |
|---|---|---|
| `tests/test_anticheat_singleton.gd` | `Anticheat`, `AnticheatEditorPlugin` | Singleton & editor plugin `ClassDB` registration, project settings defaults, presence of all 14 signals, graceful error handling when private agent binaries (`bzcl`/`bzsv`/`bzgb`) are absent |
| `tests/test_anticheat_player_and_ops.gd` | `Anticheat` | `bind_player` / `unbind_player` / `player_client_index`, `apply_ops_line` dispatch & signal emissions (`ops_action`, `ops_message`, `ops_global_message`, `ops_warn`, `ops_mute`, `ops_unmute`, `ops_spectate`, `ops_kill`, `ops_teleport`, `server_drop_client`), Kick/KickMsg/Timeout unbinding, headless screenshot resilience |
| `tests/test_anticheat_loopback_runtime.gd` | `Anticheat` | Client-server packet handshake loopback (`initialize`, `sv_initialize`, `sv_client_join`, `outgoing_server_packet` ↔ `submit_packet`, `outgoing_packet` ↔ `sv_on_packet`, `sv_drop_client`, `shutdown`); marked `pending` cleanly when private runtime DLLs are absent |
