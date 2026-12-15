# Handover: firmware 2.4.3 + 2.4.4 – Bluetooth off by default, more free RAM, security fixes, better receiver

Branch **`bt-off-memory`**, based on `main` at 2.4.2 (`45771d4`). **Not merged.** Merge only after the device tests below.
The branch now holds two versions: **2.4.3** (Bluetooth/RAM, first part of this note) and **2.4.4** (security + receiver,
see "2.4.4" further down). The firmware on the branch is 2.4.4.

## Start here (state on 15 Dec 2026, 11:50)

- **Code:** branch `bt-off-memory` (this file is only on that branch, not on `main`). Firmware 2.4.4.
- **CI:** green – tests and ESP32-S3 build pass (run 49519561673, commit `6f82cb5`). Firmware files are in the run's
  artifact **MicArray-firmware** (kept until 15 Mar 2027):
  <https://github.com/OutFoxD/Mic-Array/actions/runs/49519561673>. Newer commits on the branch have their own runs.
- **Not yet on the device.** Nothing in 2.4.3/2.4.4 has run on real hardware. Next step is the device test
  ("Test on the device" and "Device test for 2.4.4" below).
- **How to flash this branch:** the public web tool (protofox.at/micarray) installs `main`, not this branch. Instead:
  - USB: `esptool.py --chip esp32s3 --port <port> write_flash 0x10000 MicArray.ino.bin` (from the artifact; bootloader
    and partitions are unchanged since 2.4.2, settings and calibration stay), or the four parts at 0x0 / 0x8000 /
    0xE000 / 0x10000 for a clean install.
  - Wi-Fi: device web interface → Firmware → `MicArray.ino.bin`.
  - Or Arduino IDE / `arduino-cli` from the branch (see README "Build").
- **Two changes the user will notice:** Bluetooth is off by default; the setup code changes once with 2.4.4 (read it with
  `CODE` over USB or in the web tool, reprint the label).
- **Open:** device test → merge into `main` → rebuild the public web tool from the Project-Portfolio repo. Review items
  5–13 (table at the end) are still open; 5–9 are firmware-only and can be done without the device.

## Why

On 2.4.2 the setup Wi-Fi ("MicArray-XXXX") appeared, but the phone failed at once with "Connection failure" and never
reached the page. Two possible causes were suspected: (1) too little internal RAM, (2) the station search making the
hotspot unreachable right after boot. The test on the device settled it as **memory**:

| Bluetooth | Free internal RAM (Diagnose → System → Arbeitsspeicher) |
|---|---|
| on | 0 kB |
| off | 82 kB |

"Automatisch" (Bluetooth only without a saved Wi-Fi, added in 2.4.1) could not help: without a saved Wi-Fi is exactly when
the setup hotspot needs the RAM. Cause (2) was therefore **not** worked on (see "Not done").

## What changed

### 1. Bluetooth off by default

- `bleMode`: `0` off (default), `2` on. The value `1` ("automatisch") no longer exists.
- Migration on load (`settings.cpp`): stored `blemode=2` stays on; `blemode=1` and the old pre-2.4.1 key `ble` become off.
- `set ble=…`: `0`, `1`, `aus`, `auto`, `false`, … → off; `2`, `an`, `immer`, `true`, `on`, `ja` → on.
  An old web page (2.4.1–2.4.2) that sends `1` for "automatisch" therefore switches it off, which is the safe direction.
- `bleWanted()` is now simply `BLE_ENABLE && mode == 2`.
- Web UI: choices "aus (empfohlen)" / "an – Einrichtungs-WLAN und WLAN können abbrechen". Switching on asks first, with a
  warning about RAM and the setup Wi-Fi. The page still handles older firmware (≤ 2.4.0 on/off, 2.4.1–2.4.2 with "automatisch").
- Diagnose: new hint when less than `LOW_HEAP_KB` (24 kB) internal RAM is free; with Bluetooth running it says that
  Bluetooth takes almost all of it and to switch it off.

### 2. Memory optimisations (internal RAM)

| What | Before | Now | Internal RAM saved |
|---|---|---|---|
| Web server response buffers (`web.cpp`, 5 static buffers) | 9.7 kB `.bss` | one 4 kB buffer in PSRAM (`TextBuf`) | ~9.7 kB |
| USB/COM response + `DIAG` text buffers (`link_usb.cpp`) | 8 kB `.bss` | shared 4 kB buffer in PSRAM | ~8 kB |
| USB/COM command line buffers (2 × 1100 B) | `.bss` | PSRAM | ~2.2 kB |
| `apiApplySettings` work buffer | 1 kB `.bss` | short-lived in PSRAM | ~1 kB |
| Audio work buffers `b0`, `b1`, `outBuf` (`audio.cpp`) | 7.5 kB internal heap | PSRAM (internal only as fallback) | ~7.5 kB |
| I²S DMA buffers (`I2S_DMA_BLOCKS`) | 8 × 2.5 kB × 2 buses | 6 × 2.5 kB × 2 buses | ~10 kB |
| JSON replies over HTTP | copied into a `String` (up to 4 kB) | sent straight from the buffer (`send_P`) | up to 4 kB peak |
| `DiagView` per diagnostics request | ~1.5 kB internal heap | PSRAM | ~1.5 kB peak |

**About 38 kB permanently, plus ~5 kB at peaks.** The static part is confirmed by the compiler (CI build of this branch):
"Global variables use" went from **82,448 bytes (2.4.2) to 61,368 bytes**, i.e. −21 kB. The other ~17 kB (audio work
buffers, DMA) are allocated at runtime and still have to be read on the device.

The DMA reduction is the only change with a trade-off: the audio task now has 100 ms of slack instead of 160 ms before
blocks are lost (e.g. while flash is written). Losses are now counted (see below), so this can be checked.

### 3. Diagnostics (to tune further from real numbers)

- `sys.heap_block_kb`: largest free internal block (Wi-Fi needs blocks of a few kB).
- `stacks`: per running task, configured size and the lowest free stack since boot (`uxTaskGetStackHighWaterMark`).
  Stack sizes now live in `config.h` (`STACK_CAPTURE`, `STACK_NET`, …) instead of being spread over the files.
- `audio.bus[].overruns`: DMA blocks lost because the audio task read too late (I²S `on_recv_q_ovf` callback). Counting
  starts once the task reads steadily, because the buffers fill on purpose during the 120 ms mic start-up. A hint
  appears if any are lost.
- The Diagnose tab shows these under System ("Arbeitsspeicher", "Stack frei") and next to the I²S buses; `DIAG` prints them too.

### 4. Tests

- Host simulator: BLE scenarios now switch Bluetooth on explicitly; new scenarios `bluetooth_ab_werk_aus` (default off,
  migration of old values), `speicher_knapp` (low-memory hint, stack list), `audio_task_haengt_kurz` (a 300 ms stall loses
  blocks and they are reported; none without a stall). The I²S mock now uses the configured DMA depth and fires the
  overflow callback. 37 scenarios, all pass.
- Unit test `settings_test.cpp`: new `ble` value mapping.
- Browser tests: `bluetooth_einschalten_warnt` (choices, default off, warning before switching on, sends `ble=2`),
  `bluetooth_automatisch_alt` (2.4.2 firmware still shows "automatisch"). All pass.
- Simulator fix (pre-existing flake): a run could end after a command line was *read* but before it was *executed*, so
  `einstellungen_wirken_ohne_neustart` failed now and then on GitHub (also on 2.4.1). A line now only counts as done once
  the firmware polls for input again.
- CI on this branch: tests and the ESP32-S3 build pass (Arduino-ESP32 3.3.13). Flash the firmware artifact of the newest run on this branch.

Files: `MicArray/{config.h, settings.*, MicArray.ino, link_ble.cpp, api.cpp, audio.*, web.cpp, link_usb.cpp, shared.h}`,
the `xTaskCreate` lines in `calib/leds/link_ws/storage.cpp`, `web/ui.html` (+ generated `web_ui.h`, `webtool/index.html`,
`empfaenger/einstellungen.html`), tests, README, ANLEITUNG.

## Test on the device

1. Flash this branch (firmware artifact of the branch's CI run, or build locally).
2. **Bluetooth off (default):** Diagnose → System. Note "Arbeitsspeicher" and "größter Block". Expected well above the
   82 kB from 2.4.2, roughly 110–120 kB.
3. **Setup Wi-Fi:** phone joins "MicArray-XXXX" and the page opens. This was the original bug.
4. **Load test:** 10 min recording with Wi-Fi streaming, web page open, diagnostics refreshed a few times. Then check:
   - "verloren" next to I2S0/I2S1 stays 0. If not: set `I2S_DMA_BLOCKS` back to 8 (or 7).
   - "Stack frei": note the minimum per task.
5. Optional: Bluetooth on, check free RAM and whether the setup Wi-Fi now works with it too.

## Not done (on purpose)

- **Delaying the hotspot until the first station search is done** (cause 2 / option b). The memory test explained the
  failure, so it was left out. Revisit only if joining still fails at the first try with enough free RAM.
- **Shrinking task stacks:** without measurements that risks stack overflows. Next step once the numbers from step 4 are
  in: anything with more than ~1.5 kB free after the load test can shrink in `config.h`.
- **Task stacks in PSRAM:** not safe here: tasks that write flash (NVS, OTA, web upload) must not have their stack in PSRAM.
- **`heap_caps_malloc_extmem_enable()`** (send more of the libraries' `malloc` calls to PSRAM): possible further gain, but
  it changes where library code allocates and can't be checked in the simulator. Only with a device at hand.
- The public web tool at protofox.at is built from the Project-Portfolio repo; this branch does not update it.

## 2.4.4: security fixes and receiver (review items 1–4 and 11)

### Random setup code (item 1)
- `setupCode()` (`settings.cpp`) no longer computes the code from the MAC. It is 8 random digits, created **once** the
  first time the radio starts (`radioMode()` in `link_ws.cpp` calls it right after Wi-Fi starts, so `esp_random()`
  delivers true random numbers), stored in its own NVS namespace `ident` (a factory reset clears only `cfg`, so the code
  and the printed label stay valid). Generation is mutex-protected; if the settings store is blocked by the start guard,
  the code is kept in RAM only for that boot.
- Display paths use `setupCodeShown()`, which never generates: `@info.setup_code` is `""` until the radio has run once
  (e.g. Wi-Fi failed or safe mode), `CODE` then says so, and the web tool shows no QR label instead of an open-Wi-Fi QR.
- **Effect on the existing device: the code changes once with the update.** Read the new one over USB (`CODE`, web tool
  → System, or the console line "Neuer Einrichtungscode: …") and reprint the label. If no own admin password is set,
  the admin password changes too.

### CSRF protection (item 2)
- `web.cpp`: `POST /api/settings`, `/api/cmd`, `/api/del` and `/update` need the header `X-MicArray` (any value), else
  403. `collectHeaders()` is called so the server reads it. Auth still comes first (401 without a password on the LAN;
  no password via the setup Wi-Fi as before). GET requests are unchanged.
- `web/ui.html`: every `POST` from the device page sends `X-MicArray: 1` (`http()` and the firmware upload XHR).

### Receiver (items 3 and 4)
- `empfaenger.py` refactored: `WsSession` (one connection) and `Recordings` (open files) hold the logic, `run_ws` only
  wires them to `websockets`, which makes them testable without a network.
- Audio is accepted only after `hello`; with `--token` only with the right token (before, skipping `hello` bypassed it).
- Next to each WAV a `<name>.json`: source, device, name, firmware, mic angles/radius, boot/session, `file_start_frame`,
  start/end time, duration, every calibration with `applied_from_sample_in_file`, and every gap (`at_s`, `missing_s`,
  `filled`). Written atomically, updated on gaps/calibration and on close.
- Gaps up to 10 min (`MAX_FILL_S`) are filled with silence (was 60 s) and logged; longer ones are only listed.
- Two recordings in the same second no longer overwrite each other (`_2` suffix). New option `--host`.

### CI (item 11)
- Libraries pinned: `Adafruit NeoPixel@1.16.0`, `WebSockets@2.7.2`.
- The test job fails if the generated UI files (`web_ui.h`, `webtool/`, `empfaenger/einstellungen.html`) are not committed.
- `test/receiver_test.py` runs in `run_all.sh`; CI installs `websockets`, so there it also tests a real WebSocket round trip.

### Tests added
- Simulator: the web server mock now executes real requests against the firmware's routes (`HTTP POST /api/cmd?c=… hdr`
  in `SIM_CMDS`, answers as `@http {…}`); scenario `web_schutz_gegen_fremde_seiten` (403 without header on LAN and
  setup Wi-Fi, 200 with it, 401 without password, upload refused/accepted) and `einrichtungscode_zufaellig` (random, same
  everywhere, stable across reboot and factory reset, different per device, none without radio). 39 scenarios.
- Browser: `geraeteseite_sendet_x_micarray` (device page in HTTP mode sends the header on all four POSTs).
- `receiver_test.py`: hello/token gate, WAV/JSON contents, gap filling incl. the 32-bit frame wrap, calibration before
  and during a recording, no overwriting, WebSocket round trip (when `websockets` is installed).

### Device test for 2.4.4 (in addition to the 2.4.3 steps)
1. After flashing: USB → `CODE` (or web tool → System) shows a new 8-digit code; the setup Wi-Fi accepts only that one.
2. Reboot and factory reset: the code stays the same.
3. Web interface over Wi-Fi: change a setting, run a command, upload firmware – all still work (the page sends the header).
4. Receiver: record with a short Wi-Fi interruption; the `.json` next to the WAV lists the gap and the calibration.

## Code review (15 Dec 2026): proposals

Whole codebase read and checked with `g++ -Wall -Wextra -Wshadow` (clean), clang-tidy (bugprone/analyzer: no real
findings) and ruff (two trivial ones). Nothing below was tried on the device. Status is updated as items get done.

| # | Area | Problem | Proposed fix | Status |
|---|---|---|---|---|
| 1 | Security | The setup code (setup Wi-Fi password and default admin password) is computed from the MAC with code that is public in this repo. The hotspot broadcasts the MAC as its BSSID, so anyone nearby can compute the code, join the setup Wi-Fi (open 5 min after every power-on) and, if the admin password was never changed, log in on the LAN and flash firmware (OTA). | Random code, generated once while the radio runs (true random numbers), stored in its own NVS namespace (survives factory reset). | **done in 2.4.4** |
| 2 | Security | No CSRF protection: a website open in the same browser can POST settings (e.g. point `ws_url` at another server) or upload firmware; the browser adds cached Basic-auth credentials. | Require a custom header (`X-MicArray`) on every changing request; cross-site forms can't set it and cross-site `fetch` needs a CORS preflight the device never grants. | **done in 2.4.4** |
| 3 | Security | `empfaenger.py ws` accepts audio before (or without) the `hello` message, so `--token` can be bypassed and anyone on the LAN can write files. | Drop audio until a `hello` (with a valid token, if set) has arrived. | **done in 2.4.4** |
| 4 | Recordings | The receiver only prints the calibration (incl. `applied_from_frame`: from which frame mics 2/4 are time-corrected), doesn't fill gaps > 60 s (timeline gets shorter), and doesn't log gaps. | JSON next to each WAV (device, firmware, mic geometry, calibration, start time, gaps); fill gaps up to 10 min, log every gap. | **done in 2.4.4** |
| 5 | Recordings | `AudioLog::read` skips ahead silently when an output is > 45 s behind (Wi-Fi, USB, BLE, SD). | Count skipped frames per output, show them in the diagnostics and status. | open |
| 6 | Recordings | The calibration is written to flash during the first recording (after the clap). With 2.4.3's 100 ms DMA slack a slow flash erase could drop a block. | Store it when the recording stops (or confirm with the overrun counter that it never drops). | open |
| 7 | Robustness | The crash counter resets only after 10 min uptime and survives deep sleep, so rare crashes spread over many short sessions end in safe mode. | Also reset it on a clean sleep after ≥ 2 min uptime. | open |
| 8 | Robustness | Web and USB settings changes share one backup copy of the settings without a lock; a failed change from one side can roll back the other. | Mutex around apply + finish. | open |
| 9 | Robustness | WebSocket commands from the server are matched by substring: any message containing `"start"` starts a recording. | Parse the `cmd` / `type` field. | open |
| 10 | Memory | Task stacks are sized by guess. | Trim from the new "Stack frei" numbers after a long recording (est. 10–15 kB). | open (needs device numbers) |
| 11 | Build | CI installs the newest NeoPixel/WebSockets libraries; no check that generated UI files are committed. | Pin `Adafruit NeoPixel@1.16.0`, `WebSockets@2.7.2`; `build_ui.py` + `git diff --exit-code` in CI. | **done in 2.4.4** |
| 12 | Hardware | The ESP is powered from the battery node of the TP4056 while charging, so the charger may never see "full" and keeps the cells at 4.2 V for hours on USB power (ages them). | Load-sharing P-MOSFET + Schottky, or a charger with power path. | open |
| 13 | Project | Several pucks can't be aligned: the firmware sends no shared timestamp. | Wi-Fi TSF or NTP time in the `rec`/status messages, drift estimate in the receiver; then the laptop pipeline (DoA/beamforming, diarization, Whisper). | open |

Smaller notes: the BLE stream starts at "now", not at the start of the recording; `statusJson` for BLE uses a 200-byte
buffer that long file names nearly fill; ruff: unused `import sys` in `empfaenger.py`.

## Merge

After the device test: merge `bt-off-memory` into `main` (version is already 2.4.3 in `config.h`, README and the
generated UI files).
