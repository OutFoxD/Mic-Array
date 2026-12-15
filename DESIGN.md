---
# Design tokens of the MicArray web UI (web/ui.html). Values as used in the CSS :root today.
colors:
  light: { bg: "#f4f5f7", card: "#ffffff", ink: "#1d2330", muted: "#6b7280", line: "#e3e6eb", accent: "#2563eb", ok: "#16a34a", warn: "#b45309", error: "#dc2626" }
  dark:  { bg: "#121417", card: "#1b1f24", ink: "#e8eaed", muted: "#9aa1ab", line: "#2c323a", accent: "#5b8cff", ok: "#16a34a", warn: "#b45309", error: "#dc2626" }
typography:
  family: 'system-ui, -apple-system, "Segoe UI", Roboto, sans-serif'
  body: 15px/1.45
  small: 13px            # descriptions, secondary values
  card-title: 14px, uppercase, letter-spacing .05em, muted
  mono: 'ui-monospace, Menlo, Consolas, monospace'   # console, log
rounded: { card: 12px, button: 9px, input: 8px, chip: 10px, switch: 14px }
spacing: { card-padding: 14px 16px, card-gap: 12px, row-padding: 8px 0, page-max-width: 760px }
switch: { track: 46x28px, thumb: 22px, on: "{colors.ok}", off: "{colors.line}" }
touch-target-min: 44px
---

# DESIGN.md – MicArray web UI

Read this before changing `web/ui.html`. One page serves three places: the device itself (Wi-Fi, mode `http`),
the web tool on protofox.at (USB, mode `serial`) and the local page of `einstellungen.py`. Users are people setting up
a microphone in a meeting room, often on a phone, often without knowing the hardware. Everything is German, "du".

## Overview

- **Settings apply immediately.** There is no Save button anywhere. Every control shows the state the device reports.
- **Every card that is about something with a state starts with that state**: one bold word or short phrase
  (`Verbunden`, `Offen`, `Läuft`, `Fehler`) and one line of detail (why, since when, what happens next).
- **One pattern per kind of thing** (see Components). Same thing, same control, on every tab.
- Things that can't work right now are disabled **and say why** (e.g. "Flash-Speicher wird eingerichtet").

## Layout

- Max width 760 px, cards stacked, 12 px apart. Phone first (412 px wide must not scroll sideways – the browser tests
  check that).
- A setting row: label left (keyword first) with an optional small description below it, control right, rows separated
  by a 1 px line. One row = one setting.
- Dependent settings sit directly under their switch and are only shown while it is on.

## Components

| Need | Use | Not |
|---|---|---|
| Binary setting that takes effect at once | **Switch** (`input.swi`, `role="switch"`) | checkbox, two-option select, "0 = aus" on a slider |
| A value in a range | Slider with the value as text next to the label | number field |
| Something that can be off **or** set to a value (touch threshold, auto-off time) | Switch, and the slider directly below it only while on; on = the last value used | "0 = aus" at the end of a slider |
| 3+ exclusive options | Select (or segmented buttons if ≤ 4 short options) | switches |
| Text that is applied on its own (name, server address, time zone) | Text field, applied when the field is left (✓ gespeichert) | Save button |
| Credentials (Wi-Fi password, admin password) | Fields + one button per group, because half-typed values must not be applied | apply on blur |
| An action (restart, install, LED test, scan) | Button. Max **one** primary (blue) button per card | switch |
| Destructive action (delete, factory reset) | Button with red text, always confirm, or a 🗑 icon button in lists | |
| Item actions in a list | Icon buttons on the right, always in the order ▶ ⬇ 🗑 | text links |
| State of a part | Chip `.st ok / warn / err` | coloured text alone |
| State line at the top of a card | `.state`: bold word (`b.ok / warn / err`) + one `small` line of detail | a row in a table |
| Problem the user must act on | Banner at the top (`.banner`, `.err`) or an inline hint under the related control with a link (`data-goto`) | toast |
| Short confirmation | Toast (3.5 s) | banner |
| Long explanation | `<details class="more">` folded, summary as a question ("Wann öffnet es sich?") | always-visible paragraphs |

**Switch rules** (from NN/g, Apple HIG, Material 3):
- Label describes what is **on**: "Audio an den Server senden", not "Server-Modus?". Read it aloud with "an/aus" appended.
- No "An"/"Aus" text next to the switch – the position and colour say it. Off = grey track left, on = green track right.
- Never put a switch into something that needs a Save/Submit button.
- A change that restarts the device or costs a lot (Bluetooth) asks first, then applies.

## Voice & content

- German, "du", short. Labels keyword first ("Klatsch-Kalibrierung", not "Soll beim … kalibriert werden?").
- Numbers with units and in the user's terms: "−58 dBm (gut)", "4:32 min", "7,8 MB frei".
- Say what it means and what to do, not only what happened: "Kein Mikrofon liefert Ton – Diagnose zeigt, woran es liegt".
- Technical details (USB-ID, ELF, GPIO numbers) in small muted text or in the Diagnose tab, not in the main line.

## Motion

- Bars and switches animate 0.2–0.4 s. Nothing else moves, except the beam in *Lokalisierung*.

## Do's and Don'ts

- Do keep the status page readable at a glance: record control, level, problems, then details.
- Do show old-firmware fallbacks: a feature the device doesn't have is hidden, never broken (`fwGE`, `HAS25`).
- Don't add a new control style for one place. Extend the table above instead.
- Don't use colour alone for state (chip text, icon or word as well).
- Don't show raw JSON, error codes or English driver messages to the user; translate them (code in small text is fine).

## Sources

- NN/g, Toggle-Switch Guidelines: https://www.nngroup.com/articles/toggle-switch-guidelines/
- NN/g, Checkboxes vs. Switches in Forms: https://www.nngroup.com/videos/checkboxes-vs-switches-forms/
- Apple HIG, Toggles: https://developer.apple.com/design/human-interface-guidelines/toggles
- Material Design, Switches: https://m3.material.io/components/switch/overview
- GNOME HIG, Switches: https://developer.gnome.org/hig/patterns/controls/switches.html
- DESIGN.md format (Google Stitch): https://github.com/google-labs-code/design.md/blob/main/docs/spec.md
