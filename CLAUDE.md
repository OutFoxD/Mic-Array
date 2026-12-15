# Working on MicArray

- Two chats may work in parallel. Who owns which files and branches: `docs/HANDOVER-2.6.md` ("Who does what").
- **Fertig flag:** every chat's status file (`docs/HANDOVER-*.md` for chat 1, `docs/STATUS-CHAT2.md` for chat 2) starts
  with `Status: läuft (<date time>)` or `Status: fertig (<date time>)`. Set `läuft` when you start, `fertig` as your
  last push. A new chat takes over the other chat's files only when it says `fertig` (or the user says so).
- UI changes: follow `DESIGN.md`.
- Before every push that changes code or tests: `sh test/run_all.sh` and, for UI changes, `python3 test/webserial/run.py` – both must end with
  **0 Fehler**. Don't chain the push behind a grep of the output.
- After changing `web/ui.html`: `python3 tools/build_ui.py` and commit the generated files (CI checks them).
- New failure modes get a simulator scenario (`test/hostsim/run.py`); the firmware must run with any part missing.
- Ask the user (numbered questions, lettered options) before changing behaviour; fixes that restore the documented
  behaviour don't need asking.
- The user writes German; UI texts are German ("du"), code comments German, README English.
