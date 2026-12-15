Status: fertig (15 Dec 2026, 18:45 – branch `claude/project-thread-82qba0` = 2.6.1 (`claude/project-thread-u5nwty`) + 2.6.0 release notes (`claude/project-thread-6m4wd9`), all tests 0 Fehler; waiting for the user's go to release 2.6.1)

# Handover 2.6 – two chats in parallel

State on 15 Dec 2026, 14:55. Written by chat 1 for chat 2. **Chat 2: read this file, `CLAUDE.md`, `DESIGN.md` and
`README.md` (Architecture, Interfaces, Tests) first.**

## Where things stand

- **2.5.0 is live** on protofox.at/micarray (Project-Portfolio commit `225342c`, firmware fingerprint `5a0aa522e`), built
  from Mic-Array `main` at `2cc658f`. The user runs 2.5.0 on the board.
- On the device it works: USB connection, device menu, Wi-Fi (`ptse-fox`, 10.165.86.197), short clips (3 clips recorded
  and listed). It shows **"Kein Mikrofon liefert Ton"** (level −150 dBFS = every mic delivers exactly 0) – not yet
  investigated, the user hasn't sent the Diagnose tab yet. Don't change firmware for this without the Diagnose output.
- Tests on `main`: `sh test/run_all.sh` → 52 simulator scenarios, unit tests, receiver: all pass;
  `python3 test/webserial/run.py` → 46 browser scenarios pass. Mic-Array CI ("Test and build") green.

- **15 Dec, 16:55:** chat 2's T1, T2a, T2b are done on `fw-2.6` (see `docs/STATUS-CHAT2.md`). T3 checked on branch
  `claude/project-thread-1n76qb` (= `fw-2.6` + T3 notes): review items 5–9 all still open, proposals in
  `STATUS-CHAT2.md`, waiting for the user. UI work of chat 1 not started yet.
- **15 Dec, 16:58:** user: chat 2 is closed; this chat does both ("1c 2a 3c"): UI 2.6 first, then review items
  9, 8, 7, 5 (6 waits for a device number). Work on branch `claude/project-thread-1n76qb` (contains `fw-2.6`), PR to `main`.

- **15 Dec, 17:05:** user: "source den ui umbau aus" – the UI rework goes to its own chat (new chat 1, owns the UI files and
  the release as in "Who does what"). This chat becomes chat 2 again (firmware: review items 9, 8, 7, 5) on branch
  `claude/project-thread-1n76qb`; it writes to `docs/STATUS-CHAT2.md`. New chat 1: start your branch from
  `claude/project-thread-1n76qb` (it holds all of `fw-2.6`), merge it again later for items 9–5.

- **15 Dec, 17:30 (new chat 1):** UI plan points 1–6 done on branch **`claude/project-thread-6m4wd9`** (from
  `claude/project-thread-1n76qb`), then chat 2's review items 9, 8, 7, 5 merged in (`d63de4d`). On top: status page shows
  „Aufnahme hat Lücken (x s)“ when `status.skip_s > 0`; a settings answer with `error` but no `key` (the new settings lock)
  is shown as its text. `FW_VERSION` 2.6.0, changelog, README (interfaces, versions, tests), ANLEITUNG, DESIGN.md (two new
  rows: switch + slider, `.state` line). Tests: `sh test/run_all.sh` → 62 scenarios, ALLES OK; `python3
  test/webserial/run.py` → 59 scenarios incl. the real ESP Web Tools 10.5.2, 0 Fehler (15 new: forget device ×3,
  switches, switch + slider, Wi-Fi card ×5, recordings in parts ×2, „Letzte 15 s“ blocked + gap hint). Not tested on the
  board. Open: merge the PR to `main` and sync Project-Portfolio after the user's go; review item 6 waits for a device
  number (long recording → `diag` overruns).
  Choices made without asking (all inside the approved plan, easy to change): Wi-Fi state „Fehler“ only from 3 failed
  attempts (like the Diagnose hint), below that „Sucht …“ with the reason; a recording group is titled „Aufnahme <rec>“,
  its WAV `aufnahme_<rec>.wav`; while a recording runs and has no finished part yet, the list shows „Aufnahme n läuft – der
  erste Teil erscheint nach 30 s“; 🗑 of the running group is disabled; forgetting the connected device disconnects it
  like „Trennen“ (no auto-connect to another one); „Speichert in:“ shows the planned destinations while not recording.

- **15 Dec, 18:10:** user: „push beides live“. CI green on the PR (test + build), merged to `main` as `57ecfcc`;
  Project-Portfolio `_micarray/` updated from it (`2c00692`, README heading v2.6 – its German README has no 2.6 details
  yet), its workflow's browser job first failed (it only ran the two simulator scenarios that write `diag_*.json`;
  the 2.6 tests also read `status_wlan_*.json`) – `micarray.yml` now also runs `wlan_verbindungsinfo` (`e23530f`), then
  tests, compile and publish passed: firmware 2.6.0 live (`3d9850d`). New browser tests that read simulator samples
  need their scenario in that list too. Next on the board: install 2.6.0, check the
  Wi-Fi card, a recording in the tab „Aufnahmen“, and for item 6 the `diag` overruns after a long recording.

### UI plan for the new chat 1 (read with `docs/STATUS-CHAT2.md` for the JSON)

1. **Device menu 🗑:** each device row gets a 🗑 icon button (`data-forget=i`, confirm). `UsbPort.forget()` →
   `this.device.forget()`; Web Serial → `port.forget()`. Close first if it is `SER.port`, delete `DEVS.store[portKey]`
   and `micarray.last` if it pointed there. Hide 🗑 when `forget` is missing (older Chrome).
2. **Switches everywhere:** every `.sw input[type=checkbox]` becomes `input.swi[role=switch]`. Bluetooth `<select>` → switch
   (on value `2`, `1` for `BLE_OLD`), keep the confirm; firmware 2.4.1–2.4.2 value `1` ("automatisch") = switch off plus a
   small note. Test `bluetooth_automatisch_alt` / `bluetooth_einschalten_warnt` need updating (they read options).
   Board-LED brightness only visible while "Eingebaute LED" is on; server address/token only while "Audio an den Server" is on.
3. **Switch + slider (decision 3a):** "Touchfläche" switch → `touch=0` off; on → last non-zero value (remember in
   `localStorage`, default 3 = `TOUCH_THRESHOLD`), slider 1–20 visible only when on. Same for "Automatisch ausschalten"
   (`idle_min`, 0 = off, slider 1–60, default 5).
4. **Wi-Fi card:** status line first (bold `Verbunden` / `Sucht …` / `Fehler` / `Aus` + one detail line from `since_s`,
   `channel`, `rssi`, `ip`, `tries`, `reason_text`, `down_s`; fallback for 2.5 = old `up/ssid/rssi/ip`), then switch
   "Mit WLAN verbinden" (`wifi_on`, only if the key is in `@settings`), SSID/password/scan only while on. `@scan` answers
   `{"ok":false,"error":"WLAN aus"}` while off. Sample statuses: `test/hostsim/build/status_wlan_*.json`.
5. **Recordings (decision 1a/4a):** clip card leaves the status page. Status page: record button + line "Speichert in:
   Gerät · SD-Karte · Server" (Gerät when `status.clips.rec > 0`) + small "Letzte 15 s sichern" (refused while recording).
   Tab "Aufnahmen" (shown when `clips` or SD fitted): card "Im Gerät" groups `@clips` entries by `rec` (`rec 0` = own
   entry), parts sorted, joined on play/download (decode each part, concatenate PCM), 🗑 deletes all parts; the group with
   `rec == status.clips.rec` is marked „läuft“. Card "SD-Karte" = old file table (icon buttons ⬇ 🗑). 2.5 firmware (no
   `rec` in `status.clips`): keep the old Aufnehmen/Stopp button inside the "Im Gerät" card. Sample list:
   `test/hostsim/build/clips_aufnahme_teile.json`. Status hint "Im Gerät speichern: Kurzaufnahmen unten" → tab link.
6. Browser tests for each point, README/ANLEITUNG/changelog (suggested lines in `STATUS-CHAT2.md`), `FW_VERSION` 2.6.0,
   PR to `main`, Project-Portfolio sync after the user's go.

- **15 Dec, 17:45:** chat 2 (this thread) finished review items 9, 8, 7, 5 on `claude/project-thread-1n76qb` (details and new
  JSON fields `status.skip_s`, `diag.skips` in `docs/STATUS-CHAT2.md`, which says `fertig`). Item 6 waits for a device
  number. New chat 1: merge this branch again before the release.

## What the user asked for (15 Dec, 14:47, verbatim)

> das wlan setting ist unintuitiv und gibt keine infos über die verbindung
> beim verbundenen gerät oben sollten geräte mit einem mistkübel icon löschbar sein
> intuitiv hätte ich die kurzaufnahmen einfach als ein teil der normalen aufnahme starten gesehen und nicht als eigenen punkt
> check das ganze UI und mach alles zu toggles / vereinheitliche das UI
> recherchiere guidelines oder resourcen für ai zur UI modellierung
> gib gern einige tasks an den 2. chat, dass es schneller geht

The research result is `DESIGN.md` (UI rules + tokens, with sources). Some design questions went back to the user
(see "Waiting for the user"); nothing that depends on them is started yet.

## Who does what

| | Chat 1 (UI, releases) | Chat 2 (firmware) |
|---|---|---|
| Files | `web/ui.html`, generated UI files, `test/webserial/*`, `DESIGN.md`, `README.md`, `docs/ANLEITUNG.md`, `web/aenderungen.md`, Project-Portfolio | `MicArray/*` (not `web_ui.h`), `test/hostsim/*`, `test/*_test.cpp`, `test/run_all.sh`, `docs/STATUS-CHAT2.md` |
| Branch | `main` | **`fw-2.6`** (create it from `main`), push only there |
| Version | bumps `FW_VERSION`, writes the changelog, merges `fw-2.6`, syncs Project-Portfolio, releases | never bumps the version, never pushes `main`, never touches Project-Portfolio |

Chat 2 writes what it did, what it couldn't do and the new JSON fields into **`docs/STATUS-CHAT2.md`** on its branch
(chat 1 reads it before merging). If chat 2 needs a UI change, write it there instead of editing `web/ui.html`.

## Tasks for chat 2

### T1 – Wi-Fi connection details in the status (start now)

The Wi-Fi card says nothing about the connection. The UI (chat 1) will show a status line from these fields. Add them to
`status.wifi` (`apiStatus` in `api.cpp`, values collected in the net task in `link_ws.cpp`, shared via `shared.h`):

```json
"wifi": { "up": true, "ssid": "ptse-fox", "saved": "ptse-fox", "searching": false, "rssi": -58, "ip": "10.165.86.197",
          "host": "micarray-f0fe.local",
          "channel": 6, "bssid": "AA:BB:CC:DD:EE:FF", "gw": "10.165.86.1",
          "since_s": 734,          // seconds since connected, -1 if not connected
          "tries": 0,              // failed connection attempts since the last success
          "reason": 15,            // last disconnect reason (wifi_err_reason_t), 0 = none yet
          "reason_text": "Passwort falsch?",   // German, short, for the UI (see below)
          "down_s": -1 }           // seconds since the last disconnect, -1 = none since boot
```

- Get the reason from the Wi-Fi event `ARDUINO_EVENT_WIFI_STA_DISCONNECTED` (`info.wifi_sta_disconnected.reason`).
  Register the handler once in the net task (`WiFi.onEvent`). Keep the handler tiny (store two numbers), it runs in the
  event task.
- German texts at least for: 2/15/204/205 handshake/auth → "Passwort falsch?", 201 "Netz nicht gefunden",
  202 "Anmeldung abgelehnt", 203 "Router lässt keine weiteren Geräte zu", 8 "Vom Gerät getrennt", 4/200 "Verbindung
  abgerissen (Signal zu schwach?)", others "Getrennt (Code n)". Check the codes against ESP-IDF 5.5 `esp_wifi_types.h`.
- Diagnose: one more hint when `tries ≥ 3` with the reason text ("WLAN „x“: Passwort falsch? – 5 Versuche").
- Simulator: extend the Wi-Fi mock (`test/hostsim/sim.cpp`, `mock/WiFi.h` – it has no `onEvent` yet) so a failing
  connect fires the event with a reason. New `SIM_FAIL` keys, e.g. `net_badpass` (reason 15), `net_gone` already exists (→ 201). Add a scenario
  `wlan_verbindungsinfo`: connected (fields filled, `since_s` grows), wrong password (`reason` 15, `tries` counts),
  network gone (201, `searching`). Check that `@status` stays valid JSON in every state.
- Don't make the status JSON much bigger than needed: it is polled every 2 s over USB and Wi-Fi.

### T2 – the firmware side of the user's answers (see "Decisions")

See "Waiting for the user". Likely firmware work, depending on the answers:
- Q1 a/b: normal recording also writes to the flash (`clips.cpp`): live clip as long as the recording, cut into ~30 s
  files, oldest deleted first, the same reserves (768 kB flash, 512 kB PSRAM). A new setting key (e.g. `rec_flash`).
- Q5 a: a setting `wifi_on` (station on/off without forgetting the credentials) in `settings.*` and `link_ws.cpp`.
Chat 1 will write the decision into this file (section "Decisions") and push it to `main`; pull `main` into `fw-2.6`.

### T3 – Small, independent (if time)

- `README.md` lists review items 5–9 from `docs/HANDOVER-2.4.3.md` as open (firmware only). Look at them, write in
  `docs/STATUS-CHAT2.md` which are still relevant – don't fix without asking the user (rule 1 below).

## Tasks for chat 1 (not for chat 2)

- Device menu: 🗑 per device → `port.forget()` (Web Serial) / `device.forget()` (WebUSB) + remove the stored name.
- Unify the UI along `DESIGN.md`: all binary settings become switches; status line at the top of each card; Wi-Fi card
  with connection state (uses T1's fields, with a fallback for 2.5.0).
- Recording and clips together (after Q1). Browser tests for all of it. Docs, changelog, version 2.6.0, release.

## Waiting for the user

Asked on 15 Dec, 14:55 (numbered, the user answers like "1. b  2. a"):
1. Short clips as part of the normal recording – a) always also saved in the device (last ~4 min kept), b) destinations
   as switches under the record button (Server / SD / Im Gerät), c) keep separate, only in one card.
2. Recording itself – a) a big switch, b) keep the button (it is an action), only settings become switches.
3. Sliders with "0 = aus" (touch threshold, sleep after) – a) own switch + slider shown only when on, b) keep.
4. Tabs – a) one tab "Aufnahmen" for device and SD recordings, b) keep.
5. Wi-Fi – a) switch "Mit WLAN verbinden" (credentials stay), b) no switch, empty SSID = off as now.

## Decisions

User, 15 Dec 15:40: **1a, 2b, 3a, 4a, 5a**.

1. **a – every recording is also saved in the device.** No separate clip button any more; "Letzte 15 s sichern" stays
   as a small extra. Recordings longer than the free flash keep their newest part.
2. **b – the record button stays a button**; settings become switches.
3. **a – switch + slider** for touch threshold and "Ausschalten nach": switch on/off, slider only visible when on.
4. **a – one tab "Aufnahmen"** for recordings in the device and on the SD card (clip card leaves the status page).
5. **a – switch "Mit WLAN verbinden"**: station on/off, the credentials stay.

### Firmware for chat 2 (T2, now unblocked – after or alongside T1)

- **T2a (decision 1):** `rec_on` also starts writing to the flash, `rec_off` (and sleep, low battery, restart) ends it.
  Write the recording in segments of `CLIP_MAX_S` (30 s) so the oldest segment can be deleted while recording; the
  reserves stay (768 kB flash, 512 kB PSRAM, `makeRoom()`), at most `CLIP_MAX_COUNT` files – raise it (9 MB ≈ 4.5 min
  ≈ 9 segments, plus manual clips). Flash wear is fine (≈ 8000 h of recording at 32 kB/s on 9 MB with 100k cycles).
  `clip_start`/`clip_stop` may stay as commands for old pages. Contract for the UI, in `@clips` / `/api/clips` entries:
  `"rec": <session id, 0 = not part of a recording, e.g. "Letzte 15 s">, "part": <1..n>` – the UI groups by `rec` and
  joins the parts for download. Keep the file names `clip_NNNN.ima` (old pages and `clipsValidName`). `status.clips`
  gets `"rec": <session being written, 0 = none>`. Scenarios: long recording drops the oldest segments and never touches
  the reserve, recording without flash/PSRAM still records to the other destinations, sleep/restart closes the segment.
- **T2b (decision 5):** setting `wifi_on` (bool, default true, NVS key e.g. `wifion`) in `settings.*`, applied live in
  `link_ws.cpp` (`wsLinkReconfigure`). Off = station disconnected and not retried, credentials kept; the setup Wi-Fi's
  "saved Wi-Fi unreachable → open" rule must not fire while it is off. `status.wifi.on` (bool). Scenario: switching off
  and on at run time, no setup Wi-Fi opened while off.

### UI for chat 1 (decisions 1–5)

Record button + destinations line on the status page; tab "Aufnahmen" with device recordings grouped by `rec` (parts
joined on download, play, 🗑) and SD files; all binary settings as switches (DESIGN.md); switches with sliders for touch
and sleep; Wi-Fi card with the connection line (T1 fields) and the "Mit WLAN verbinden" switch (T2b); 🗑 in the device
menu (`forget()`). Fallbacks for 2.5.0 firmware.

## 2.6.1 – clap calibration and status level (15 Dec, after 2.6.0)

User, 15 Dec 17:54: "4 mics getestet und es funktioniert! … die klatsch kalibrierung geht nicht (Audiofile) … verbessere
auch die pegel responsiveness auf der main status seite". Branch `claude/project-thread-u5nwty`, version 2.6.1.

- **Recording (clip_0001, 15 s, 6 claps):** every clap drives the output to full scale for ~5 ms and rings ~60 ms
  (reverb). The IMA clip itself is mangled while it clips (ADPCM at max step), so it can't be used to measure lags.
  Also seen: small all-channel bursts every ~100 ms (≈ −25 dBFS peak, step + decay) – looks electrical, period fits the
  Wi-Fi beacon (102.4 ms). Not investigated yet.
- **Cause (reproduced):** `gen_claps.py` only made 2–4 ms claps without reverb. With room reverb (new args `rt peak`)
  the old analysis rejected ~2/3 as "kein sauberer Klatscher" (7 ms window caught the reverb) and the trims were off
  by up to 3 dB (20 ms level window). The detector's peak/RMS ≥ 4 test also misses claps that fill the 20 ms block.
- **Fix:** correlation window 1 ms before – 3 ms after the onset (64 samples), level window 0.5 ms before – 2 ms after;
  detector = 18 dB jump + loud (analysis decides). `run_all.sh` runs the calibration test also with reverb (RT60 0.3 s,
  peak 60000): 100 % right, 0.1 dB rms. The old code fails it.
- **Visible reason:** `G.calWhy`/`calRejects` → `status.cal.why`/`rejects`; the status page shows it under the clap hint.
  Cleared on success and on every new request. The rejection log line now has the correlation values too.
- **Status level:** `@lvl` polled 4×/s on the status tab too (was only Diagnose/Lokalisierung); bar = loudest mic RMS,
  mark = peak, "übersteuert" when a mic clipped. Browser tests `pegel_4x_pro_sekunde`, `klatscher_abgelehnt_grund`.
- **Open:** release 2.6.1 (merge, Project-Portfolio) once the user says so; if claps still fail, ask for the Diagnose
  log line "Kalibrierung abgelehnt: …" (now with correlations). Check the 100 ms bursts (Wi-Fi power?).

### 15 Dec, 18:45 – handover thread

- The 2.6.1 branch (`claude/project-thread-u5nwty`) and the 2.6.0 release notes (`claude/project-thread-6m4wd9`) had
  split; both merged without conflicts on **`claude/project-thread-82qba0`** (the 2.6.1 chat left its status line on
  „läuft“ – nothing of it changed here). Tests: `sh test/run_all.sh` ALLES OK, `python3 test/webserial/run.py` 0 Fehler.
  Not on the board. Next: release 2.6.1 (PR to `main`, Project-Portfolio sync) after the user's go; then the 100 ms
  bursts (proposals first).

## Rules from the user (keep them)

1. "frag nächstes mal nach bzw gib mehrere proposals bevor du was änderst" – ask or give proposals before changing
   behaviour. Questions **numbered**, options **lettered** (the user said letter+letter was confusing).
2. "mehrere usb c ports hinten sind ein no go" (housing).
3. "the Firmware must be testable with components disconnected / loops like this should not be possible by
   architecture" – every part optional, startup guard, simulator scenario for each new failure mode.
4. Run all tests and see **0 Fehler** before every push (a `&& grep` chain once pushed with failures – don't).

## How to work here

- Simulator: `sh test/hostsim/build.sh`, one scenario: `python3 test/hostsim/run.py <name>[,<name>…]` (prefix match),
  all: `sh test/run_all.sh`. One boot by hand: `SIM_FAIL=… SIM_CMDS="1500:@status|3000:@diag" SIM_SPEED=20 SIM_RUN_MS=5000 test/hostsim/build/sim`
  (see the top of `sim.cpp` and `run.py` for all `SIM_*` variables and `SIM_FAIL` keys).
- Timing in scenarios: the clip task mounts the flash only after no other part has been starting for 1 s, and the first
  mount formats (2 s simulated). Commands that need the flash: not before ~6 s, or the run is flaky on CI.
- Before pushing, run the timing-sensitive scenarios once on one core too: `taskset -c 0 python3 test/hostsim/run.py …`.
- The firmware itself is compiled by CI on every push (Mic-Array "Test and build" also on branches). Locally there is no
  ESP32 toolchain (downloading arduino-cli was refused in chat 1's sandbox – don't work around that).
- Network in chat 1's sandbox: GitHub only (gh CLI works). Deleting remote branches failed there – don't retry.
- Leftover branches nobody needs: Mic-Array `v2.4`, `bt-off-memory`; Project-Portfolio `micarray-2.3`.
