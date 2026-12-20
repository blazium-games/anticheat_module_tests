# anticheat_module_tests

<p align="center"><img src=".github/readme/card.png" width="100%" alt="Anticheat module tests for Blazium Engine"></p>

**Anticheat:** Loads first-party anticheat runtimes that sit next to the executable, checks their ed25519 signatures and forwards ticks.

Main classes: `Anticheat`.

## Watch it run

<a href="https://github.com/blazium-games/blazium-assets/blob/main/Marketing/Videos/modules/module-anticheat-walkthrough.mp4"><img src=".github/readme/results.png" width="100%" alt="The Anticheat tests running on Blazium 0.9.83"></a>

Recorded on 2026-12-19 with the released Blazium 0.9.83 editor for Windows (Godot 4.8 line): **8 tests, 64 checks, none failing.** [Watch the walkthrough](https://github.com/blazium-games/blazium-assets/blob/main/Marketing/Videos/modules/module-anticheat-walkthrough.mp4) (27 s). It shows the test files, the code of one test and the real run, with nothing typed by hand.

Run the same tests yourself from this folder. The [Blazium CLI](https://blazium.app/download/cli) downloads the exact editor version and gives you its path, so you test on the same build as the recording:

```bash
blazium-cli install 0.9.83
"$(blazium-cli editors path 0.9.83)" --headless --editor --path . -s run_tests.gd
```

In PowerShell:

```powershell
blazium-cli install 0.9.83
& (blazium-cli editors path 0.9.83) --headless --editor --path . -s run_tests.gd
```

To try another build, install it by version number (`blazium-cli install <version>`) and pass that number to `editors path`. `blazium-cli editors` lists what you have installed.

`--editor` is needed because the module registers editor-only classes.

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
