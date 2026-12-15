Status: fertig (15 Dec 2026, 17:45 – review items 9, 8, 7, 5 done on `claude/project-thread-1n76qb`; item 6 waits for a device number)

# Status chat 2 (firmware, branch `fw-2.6`)

Written by chat 2 for chat 1. Read before merging `fw-2.6`.

## T1 – Wi-Fi connection details in the status: done

`status.wifi` (`@status`, `/api/status`) now carries:

```json
"wifi": { "up": true, "ssid": "ptse-fox", "saved": "ptse-fox", "searching": false, "rssi": -58, "ip": "10.165.86.197",
          "host": "micarray-f0fe.local",
          "channel": 6, "bssid": "AA:BB:CC:DD:EE:FF", "gw": "10.165.86.1",
          "since_s": 734, "tries": 0, "reason": 15, "reason_text": "Passwort falsch?", "down_s": -1 }
```

| Field | Meaning |
|---|---|
| `channel`, `bssid`, `gw` | of the connected network; `0` / `""` while not connected (same as `ssid`, `ip`, `rssi`) |
| `since_s` | seconds since connected, `-1` while not connected |
| `tries` | failed connection attempts since the last successful connection. Reset to 0 on connect **and when new Wi-Fi credentials are saved** (old failures belong to the old password) |
| `reason` | last disconnect reason (`wifi_err_reason_t`), `0` = none yet. **Kept after reconnecting** (history); also reset to 0 when new credentials are saved |
| `reason_text` | German short text for `reason`, `""` for 0 |
| `down_s` | seconds since a working connection was last lost, `-1` = never since boot. Failed attempts don't restart it, so with a wrong password from the start it stays `-1` while `tries` counts |

Suggested reading for the UI status line: `up` → "Verbunden mit x · Kanal c · −58 dBm · seit …"; not up and `tries > 0` →
`reason_text` + `tries`; `down_s ≥ 0` → "getrennt seit …". Firmware 2.5.0 has none of the new fields (`since_s` undefined → fallback).

Diagnose: new hint when not connected and `tries ≥ 3`: `WLAN „Heim“: Passwort falsch? – 5 Versuche` (also in `DIAG`
text). The console logs each change of reason once: `# WLAN "Heim": Passwort falsch? (Code 15)`.
`diag.sys.rssi` now comes from the same collected values.

### Reason texts – checked against ESP-IDF 5.5 (Wi-Fi guide, table "Wi-Fi Reason Code")

| Code | IDF name | Text |
|---|---|---|
| 2, 15, 204 | AUTH_EXPIRE, 4WAY_HANDSHAKE_TIMEOUT, HANDSHAKE_TIMEOUT | Passwort falsch? |
| 201 | NO_AP_FOUND | Netz nicht gefunden |
| 202 | AUTH_FAIL | Anmeldung abgelehnt |
| 5 | ASSOC_TOOMANY | Router lässt keine weiteren Geräte zu |
| 203 | ASSOC_FAIL | Router lehnt die Verbindung ab |
| 205 | CONNECTION_FAIL | Verbindung fehlgeschlagen |
| 3 | AUTH_LEAVE | Vom Router getrennt |
| 8 | ASSOC_LEAVE | Vom Gerät getrennt |
| 4, 200 | DISASSOC_DUE_TO_INACTIVITY, BEACON_TIMEOUT | Verbindung abgerissen (Signal zu schwach?) |
| 210 | NO_AP_FOUND_W_COMPATIBLE_SECURITY | Verschlüsselung passt nicht |
| 211 | NO_AP_FOUND_IN_AUTHMODE_THRESHOLD | Netz zu schwach verschlüsselt |
| 212 | NO_AP_FOUND_IN_RSSI_THRESHOLD | Signal zu schwach |
| other | | Getrennt (Code n) |

**Two deviations from the handover**, because the IDF table says otherwise:
- **203** is ASSOC_FAIL ("association failed, *not* due to too many stations"); "too many devices" is **5** (ASSOC_TOOMANY).
  So 5 got "Router lässt keine weiteren Geräte zu", 203 "Router lehnt die Verbindung ab".
- **205** (CONNECTION_FAIL) is a generic failure; the IDF only ties 15 and 204 to a wrong password. It says
  "Verbindung fehlgeschlagen" instead of "Passwort falsch?". Change it back in `wifiReasonText()` (`api.cpp`) if you prefer.
Added beyond the handover: 3, 5, 210–212 (211 matters: the Arduino core requires at least WPA2 by default).

### How it works (`link_ws.cpp`, `shared.h`)

- `WiFi.onEvent(…, ARDUINO_EVENT_WIFI_STA_DISCONNECTED)` is registered once in the net task, just before the first
  `WiFi.begin()`. The handler stores two numbers (reason, event counter); the net task evaluates them.
- The first disconnect after a connection is the loss; every further one is a failed attempt (`tries`).
  ASSOC_LEAVE (8) without a connection is our own `WiFi.disconnect()` during a search (phone joins the setup Wi-Fi,
  Arduino's own reconnect) and is ignored, so it can't overwrite e.g. 201.
- `G.wifi` (`WifiLink` in `shared.h`) is written only by the net task under `G.wifiMux`; readers use `wifiLinkCopy()`.
  While connected the net task refreshes SSID, IP, gateway, BSSID, channel and RSSI once per second (roaming, DHCP).
  `apiStatus` no longer calls the `WiFi` object from the USB/web tasks.
- No behaviour of the connection itself changed (retries, setup Wi-Fi rules).

### Size

`status.wifi` grows by ~115 bytes (connected: 133 → 252 B); the whole `@status` from the simulator is ~940 B. The
scenario fails if `status.wifi` exceeds 420 B.

### Tests

- Simulator: the Wi-Fi mock (`mock/WiFi.h`, `sim.cpp`) now has `onEvent` and fires `STA_DISCONNECTED` like the driver:
  15 for a wrong password, 201 network not found, 200 when a connected network disappears, 8 on `disconnect()` (in the
  mock also mid-search – the worst case). New `SIM_FAIL` keys: `net_badpass` (every password wrong),
  `net_badpass:<pw>` (only `<pw>` works), `rssi:<dBm>` (default −58). `WiFi.SSID()` / `RSSI()` now return real values,
  so `status.wifi.ssid` is no longer empty in the simulator.
- New scenario `wlan_verbindungsinfo`: connected (all fields, `since_s` grows, SSID `Fox "Büro"` stays valid JSON),
  wrong password (15, `tries` counts, Diagnose hint, then the right password → connected, `tries` 0), network gone and
  back (200 → 201, `searching`, `down_s` from the loss, `tries` back to 0, reason kept), our own disconnect while a phone
  joins the setup Wi-Fi doesn't replace the reason, size limit. Mutation-checked: removing the ASSOC_LEAVE filter or the
  `tries` reset makes it fail.
- `diag_test.cpp`: reason texts, hint only from 3 tries and only while not connected.
- Example statuses for browser tests: `test/hostsim/build/status_wlan_verbunden.json`, `status_wlan_passwort.json`,
  `status_wlan_weg.json` (written by `run.py`, like the other samples).
- Run before the T1 push: `sh test/run_all.sh` → **53** scenarios, unit tests, receiver: 0 Fehler;
  `python3 test/webserial/run.py` → 0 Fehler (the real-ESP-Web-Tools check was skipped: no npm CDN in this sandbox);
  Wi-Fi scenarios once more pinned to one core (`taskset -c 0`): 0 Fehler.

### For chat 1 (README is yours)

- README "Interfaces": add the new `wifi` fields (`channel`, `bssid`, `gw`, `since_s`, `tries`, `reason`,
  `reason_text`, `down_s`, since 2.6) and the Diagnose hint; "Tests": 53 scenarios, Wi-Fi disconnect reasons,
  `net_badpass`.
- Changelog line suggestion (`web/aenderungen.md`): „WLAN: Die Firmware meldet jetzt Kanal, Zugangspunkt, Router,
  verbunden seit, Fehlversuche und warum die Verbindung abriss (z. B. „Passwort falsch?“, „Netz nicht gefunden“).“

### Not verified

- Only the simulator ran; the real firmware is compiled by CI on this branch (no ESP32 toolchain here). Not tested on
  the board.
- Whether ESP-IDF also posts ASSOC_LEAVE (8) when `WiFi.disconnect()` interrupts a *search* (the docs only mention it
  for a connected station) – handled either way.
- AUTH_EXPIRE (2) can also mean an auth timeout at the edge of range; the text keeps the question mark.

## T2b – "Mit WLAN verbinden" (decision 5a): done

- Setting **`wifi_on`** (bool, default `true`, NVS key `wifion`), in `@settings` as `"wifi_on"`, set with `set wifi_on=0|1`
  (takes effect immediately, no restart). **`status.wifi.on`** (bool).
- Off: the station disconnects and isn't retried; SSID and password stay (`wifi_ssid`, `wifi_pass_set` unchanged); the
  radio is switched off entirely unless the setup Wi-Fi is open (saves power). Blue LED: `schwach` (like "no Wi-Fi").
- Setup Wi-Fi while off: the rule "saved Wi-Fi unreachable for 1 min → open" doesn't fire (nothing is searched).
  Unchanged: open by hand (web, `SETUP`, upside down, touch/BOOT held) and 5 min after power-on. With no SSID saved it
  is open as before, whatever `wifi_on` says.
- Diagnose: Wi-Fi line and module note say „Mit WLAN verbinden“ aus (instead of "aus – startet im Hintergrund").
- Firmware detail: the net task now reconnects only if the credentials differ from the ones the station is running with.
  `settingsSet` changes `S` before the reconfigure signal reaches the net task, so switching on used to search twice.
- UI note: with `wifi_on` off, `/api/scan` / `@scan` answers `{"ok":false,"error":"WLAN aus"}` if the radio has never
  started since boot – the network list in the Wi-Fi card needs the switch on first (or the setup Wi-Fi open).
- Scenario `wlan_ausschalten`: off at run time (disconnects, radio off, > 1 min without the setup Wi-Fi opening, credentials
  kept, exactly one search at start and one when switched on again), stays off after a restart (radio never starts),
  power-on with it off (setup Wi-Fi opens for 5 min, no station search). Mutation-checked (old setup rule → fails).
  `settings_test.cpp` covers the key.

## T2a – every recording also in the device (decision 1a): done

Every recording (`rec_on` … `rec_off`, double tap, touch, `REC ON`, server `start`) is also written to the flash, from
its first frame (`G.recStartFrame` – also when the flash was still mounting at the start, up to the 45 s audio buffer).
Parts of **29.9 s** (whole ADPCM blocks, so joined parts have no padded block in the middle), one file each, named
`clip_NNNN.ima` as before. Before each part the oldest files are deleted until a whole part plus the 768 kB reserve fits –
that includes earlier parts of the running recording, so a recording longer than the free flash keeps its **newest** part
(9 MB ≈ 8 parts ≈ 4 min). `CLIP_MAX_COUNT` 24 → **32** (more doesn't fit the 4 kB `@clips` answer; the list is now cut
short instead of becoming invalid JSON if it ever would).

**JSON for the UI:**

| Where | New | Meaning |
|---|---|---|
| `@clips` / `/api/clips`, each entry | `"rec"`, `"part"` | recording number and part 1…n; `rec: 0` = not part of a recording ("Letzte 15 s", old clip_start/stop, files from 2.5), then `part: 1` |
| `@clips`, top level | `"rec"`, `"part"`, `"kind": "rec"` | the recording being written right now and its part (0 = none); `kind` is `"rec"` / `"live"` / `"back"` / `""` |
| `status.clips` | `"rec"` | recording being written (0 = none) |

**Deviation from the handover: `rec` is not `G.sessionId`.** Session numbers start at 1 again after every wake from sleep
(`bootId` comment), so two recordings from different days would both be "session 1" and the UI would join them. `rec` is
the number of the recording's first file (`clip_0009.ima` → `rec: 9`): unique among the stored files, also after
restarts, and still valid when part 1 has been deleted (the group just starts at part 3). `status.clips.rec` uses the same
number, so the UI can mark the group that is still growing. The part currently written is listed under `"current"`, not
in `clips` (as before).

Stored in the file: a RIFF chunk `mrec` (u32 rec, u16 part, u16 0) before `data` – the header is 76 bytes now instead of
60. The 2.5 page's decoder and `ima.py` walk the chunks, so old pages still play and download the new files; files from
2.5 (60-byte header) are read and repaired as before and listed with `rec: 0`.

**Other behaviour:**
- "Letzte 15 s" / `clip_start` **during** a recording: `{"ok":false,"error":"Die Aufnahme wird schon im Gerät
  gespeichert"}`. Without a recording they work as before (own file, `rec: 0`).
- A recording that starts while a manual `clip_start` runs: that clip ends there, the recording gets its own files.
- `clip_stop` doesn't stop a recording's flash copy (the old 2.5 page shows "läuft" during a recording – its stop button
  does nothing then). `rec_off` does.
- Sleep (button, idle, low battery) and **restart** wait up to 2 s for the part to be closed. Restart didn't wait before
  (a manual clip was cut and repaired on the next boot); it now does, for manual clips too.
- A recording still doesn't keep the device awake (manual clips do, as before).
- No flash or too little PSRAM: recordings run as before to server / SD / USB; sleep doesn't wait.
- A crash / power loss during a recording: the cut part is repaired on the next start and keeps `rec`/`part`.

**Scenarios:** `aufnahme_im_geraet_in_teilen` (100 s on 3 MB flash: parts 1–2 deleted while recording, reserve kept,
status/list show `rec`/`part`, every part decodes with the source level, parts add up, "Letzte 15 s" refused during
and working after), `aufnahme_im_geraet_schlafen_neustart_absturz` (sleep and restart close the part – the restart run
uses a slow flash so the writer lags ~1 s; without the new wait it fails, checked –, crash → repaired with `rec`/`part`),
`aufnahme_ohne_flash_oder_psram`, `aufnahme_beendet_laufende_kurzaufnahme` (incl. a 2.5-format file already in flash).
Example list for browser tests: `test/hostsim/build/clips_aufnahme_teile.json`.

Run before the T2 push: `sh test/run_all.sh` → **58** scenarios, unit tests, receiver: 0 Fehler;
`python3 test/webserial/run.py` → 0 Fehler (real-ESP-Web-Tools check skipped, no npm CDN here); clip and Wi-Fi
scenarios pinned to one core: 0 Fehler. Not tested on the board; the real firmware is compiled by CI.

## For chat 1 (T2)

- Changelog suggestions: „Jede Aufnahme wird jetzt auch im Gerät gespeichert (in Teilen zu 30 s; ist der Speicher voll,
  weichen die ältesten).“ – „Neuer Schalter „Mit WLAN verbinden“: WLAN aus, ohne die Zugangsdaten zu vergessen.“
- README: Interfaces (`wifi_on`, `status.wifi.on`, `rec`/`part` in `@clips`, `status.clips.rec`, `kind: "rec"`),
  "Short clips in flash" (recordings in parts, `mrec` chunk, `CLIP_MAX_COUNT` 32), Tests: 58 scenarios.

## T3 – review items 5–9 (`docs/HANDOVER-2.4.3.md`): checked, nothing fixed (rule 1: ask first)

Checked against `fw-2.6` (987ff05) on 15 Dec, 16:55. All five are still in the code.

| # | Still there? | Where | Relevant now? | Proposal |
|---|---|---|---|---|
| 5 | yes | `AudioLog::read` (`audio.cpp`): `pos = w - safe / 2`, no counter | **more than before**: since T2a the flash copy is one more reader; when the flash writer falls > 45 s behind, a part silently gets a jump in the middle (the parts are joined for download, so the timeline gets shorter without notice) | `read()` returns the skipped frames per reader; sum per output (WLAN, USB, BLE, SD, Gerät) in `diag` and `status` (`skip_s`), Diagnose hint > 0 |
| 6 | yes | `calib.cpp:228` `storeCal()` → NVS during the recording, right after the clap | **partly moot**: T2a writes and erases flash during *every* recording anyway (LittleFS, 29.9 s parts). If flash erases could drop I²S blocks, the overrun counter would show it on the first long recording now. Storing the calibration at `rec_off` is still cheap | first look at `diag` overruns after a long recording on the board; if 0, close the item; else move `storeCal` to `rec_off` and lower the clip writer's priority |
| 7 | yes | `health.cpp`: crashes reset only after `STABLE_MS` (10 min), counter survives deep sleep | yes, unchanged; with short sessions (tap → record → sleep) three unrelated crashes still end in safe mode | reset on a clean sleep after ≥ 2 min uptime (`healthCleanSleep()` from `power.cpp`) + scenario |
| 8 | yes | `api.cpp`: static `backup`/`backupTaken` shared by web and USB, no lock | yes; T2b added `wifiOn` to the compare, so a rollback by the other side could now also switch Wi-Fi off/on | mutex taken in the first `apiSetOne` and given back in `apiFinishSettings` (or one lock around `apiApplySettings` + the USB `set` path) + scenario with web and USB at the same time |
| 9 | yes | `link_ws.cpp:51–55`: `s.indexOf("\"start\"")` | yes; any server text containing `"start"` (e.g. `{"type":"log","msg":"start"}`) starts a recording | parse `cmd` / `type` (small JSON key lookup, no library) + scenario with a decoy message |

Order I would suggest: 9, 8, 7 (small, testable in the simulator), 5 (needs a status field → UI), 6 only after a device
number. None of them is started – they change behaviour, so the user decides.


## Review items 9, 8, 7, 5: done (user: "3c und danach die anderen punkte")

Branch `claude/project-thread-1n76qb` (= `fw-2.6` + these). Not tested on the board; CI compiles the firmware.

| # | What changed | Where | Scenario |
|---|---|---|---|
| 9 | Server → device commands only from the top-level `"cmd"` field (else `"type"`), or a message that is just a JSON string (`"start"`). `{"type":"log","msg":"start"}`, nested `{"data":{"cmd":"start"}}`, `["start"]`, bare `start` no longer do anything. `empfaenger.py` sends `{"cmd":"start"}` – unchanged. | `wsCommand()` in `api.cpp`, `link_ws.cpp` | `server_befehle_nur_aus_dem_feld_cmd`; unit tests in `diag_test.cpp` |
| 8 | Settings changes lock: the first `apiSetOne` of a task takes a mutex (wait ≤ 2 s), `apiFinishSettings` gives it back after saving. A failing change from USB no longer rolls back a parallel web change. If the lock doesn't come: `{"ok":false,"error":"Einstellungen werden gerade woanders geändert – nochmal versuchen"}` (no `key`). | `api.cpp`, `apiBegin()` in `setup()` | `einstellungen_web_und_usb_gleichzeitig` (new `SIM_FAIL` key `nvs_slow`: every NVS write 30 ms). Mutation-checked: old shared backup → fails |
| 7 | A clean sleep (button, silence, low battery, server `sleep`) after ≥ 2 min uptime resets the crash counter. Blocked parts stay blocked (unchanged). | `healthCleanSleep()` in `health.cpp`, called in `shutdownAndSleep()` | `absturzzaehler_nach_sauberem_schlafen_zurueck` |
| 5 | Every reader of the audio ring buffer counts the frames it skips when it falls > 45 s behind, per output: SD, server, USB, Bluetooth, device flash. Log line once per jump (`# Audio: Server kam nicht hinterher – 12.3 s übersprungen (Lücke in der Aufnahme)`), the old clip-only log line is gone. | `AudioLog::read(…, AudioReader who)`, `G.audioSkip[]` (`shared.h`), `api.cpp` | `audio_uebersprungen_wird_gemeldet` (`ffat_slow:200`) |

**New JSON for the UI (chat 1):**
- `status.skip_s` – seconds of audio skipped since boot, all outputs together (0 normally).
- `diag.skips` – `{"sd":0.0,"ws":0.0,"usb":0.0,"ble":0.0,"flash":0.0}` seconds per output.
- Diagnose hint (also `DIAG` text): „Lücken in der Aufnahme – übersprungen: Server 12 s, Gerät 3 s. Dieser Ausgang kam nicht
  hinterher (WLAN weg, Karte zu langsam?).“
- Suggestion for the status page: when `skip_s > 0`, a warn line „Aufnahme hat Lücken (x s) – Diagnose“ (`data-goto="diag"`).

**For README (chat 1):** Interfaces: WebSocket server → device is `{"cmd":"start"|"stop"|"sleep"|"identify"|"status"}` (or
`"type"`, or a bare JSON string); `status.skip_s`, `diag.skips`. Guard: "3 crashes without 10 min stable running or a clean
sleep after ≥ 2 min in between". Tests: 62 scenarios, `nvs_slow`, `WSRX <text>` in `SIM_CMDS` (`@wstx` = what the device sent).
Changelog suggestions: „Server-Befehle werden genau gelesen: nur noch `{"cmd":"start"}` startet eine Aufnahme, nicht jede
Nachricht mit „start“ darin.“ – „Einstellungen gleichzeitig über WLAN und USB ändern: keine Seite macht die andere mehr
rückgängig.“ – „Seltene Abstürze an verschiedenen Tagen führen nicht mehr in den Sicherheitsmodus.“ – „Fällt ein Ausgang
(Server, SD, …) über 45 s zurück, meldet die Diagnose die Lücke.“

**Item 6** (calibration written during the recording) is still open on purpose: first a long recording on the board, then
look at `diag` overruns (`Blöcke verloren`). Since T2a the flash is written during every recording anyway.

Run before this push: `sh test/run_all.sh` → **62** scenarios, unit tests, receiver: 0 Fehler. The two new timing-sensitive
scenarios (`server_befehle…`, `einstellungen_web…`) were then slowed down (one core failed them) and pass twice with
`taskset -c 0` and once normally. `test/webserial/run.py` not run: no UI change.
