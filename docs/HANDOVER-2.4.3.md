# Handover: firmware 2.4.3 – Bluetooth off by default, more free RAM

Branch **`bt-off-memory`**, based on `main` at 2.4.2 (`45771d4`). **Not merged.** Merge only after the device test below.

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

## Merge

After the device test: merge `bt-off-memory` into `main` (version is already 2.4.3 in `config.h`, README and the
generated UI files).
