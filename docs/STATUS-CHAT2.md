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
- Run before the push: `sh test/run_all.sh` → **53** scenarios, unit tests, receiver: 0 Fehler;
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

## T2 – waiting for the user's answers (nothing started)

## T3 – not started
