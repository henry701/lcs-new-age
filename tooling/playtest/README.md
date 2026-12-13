# Headless playtest tools

This directory contains the [controller](#compact-controller), [browser setup](#bridge-setup)
and [save export cleanup](#clean-up-save-exports). Run commands from the
repository root after `flutter pub get`.

## Compact controller

The controller prints Portuguese summaries. It never opens a game, imports
an export or edits a save.

### Start offline

```bash
dart tooling/playtest/playtest.dart brief "$save"
dart tooling/playtest/playtest.dart brief "$save" "$previous"
dart tooling/playtest/playtest.dart roster "$save" 'Site47|persuasion|sleeperRecruit'
```

Use explicit export paths, newest first. Compare before cleaning up older
exports. The brief separates issue opinion, LCS approval and the elite seats
needed for victory. A zero-day timer counts as an alert. The saved personal heat
is a lower bound. Confirm actual heat, availability and threats in the game.
The roster matches a case-insensitive regex on each displayed row. It shows up
to 12 living, located Liberals, with juice (`J`) and recruiter (`←`).

### Inspect, then act

Only after resuming play, use the confirmed headless session on a
`?playtest=1` page. See [bridge setup](#bridge-setup) for launch settings.
Only one controller should operate a campaign. The session lock covers this
script across checkouts on the same account. Other tools can still send keys.

```bash
dart tooling/playtest/playtest.dart "$session"
dart tooling/playtest/playtest.dart "$session" --menu
dart tooling/playtest/playtest.dart "$session" --full
```

The first field is a checksum of the session and exact console text. Copy it
from the screen you inspected into `id`. Screens with identical text in the
same session share an ID even if hidden state changes. The following are **independent examples**
starting at the Portuguese title screen. Use the first for an unfamiliar menu.

```bash
dart tooling/playtest/playtest.dart "$session" "$id" o
dart tooling/playtest/playtest.dart "$session" "$id" o 'OPÇÕES DE JOGO' i 'OPÇÕES DE INTERFACE'
```

- Default output omits right padding. Small changes use `Δ` with 1-based row
  numbers, e.g. `5|texto` replaces row 5 and `5|-` clears it. A round trip can
  return `= mesma tela`. Read again without a key if you lack the previous view.
- Append `--menu` for shortcut rows only on known menus. It may omit warnings,
  instructions and unlabeled choices. Use `--full` for maps, alignment or bug
  evidence. The 25 original rows follow the header. For a blank screen, keep
  that capture before any further input.
- Batch only known menu transitions. Every key in a multi-key command needs a
  resulting screen regex. A single key without a regex only checks for a stable
  change. Stop on any error. Keys already sent may have taken effect. A `?`
  after a key means delivery is uncertain. Inspect the screen before deciding.

### Guarded JSON plans

Use `dart tooling/playtest/playtest.dart "$session" "$id" --plan plan.json` or
`--plan -` for stdin. The controller accepts the guarded subset of the old
`lcs-batch.mjs` plans. This example starts at the Portuguese title screen.

```json
{
  "stops": ["Alerta", "Confirma"],
  "steps": [
    {"before":"Seleção de Idioma", "choice":"([A-Z]) - Opções de Jogo", "after":"OPÇÕES DE JOGO"},
    {"before":"OPÇÕES DE JOGO", "key":"i", "after":"OPÇÕES DE INTERFACE"}
  ]
}
```

Use 1–30 steps. Patterns are case-sensitive Unicode regexes on the untrimmed
buffer. A leading `(?m)` enables multiline anchors. A choice must match once
and capture a single alphanumeric key in group 1. The entire plan is checked
before input. Each step checks the screen again when queuing the key through
the bridge. It waits for two identical changed readings. Defaults are
`pollMs=120` and `timeoutMs=5000`. Stops apply to observed frames. Very short
transitions may be missed. Unchanged screens and automatic retries are disabled.

### Handoff

Keep one short note per campaign. Replace the checkpoint, date, export path
and checksum, build, live session if any, last confirmed action, next decision
and unresolved findings at each export. Recompute totals with `brief`.
Keep history separate. For [open translation checks](../../findings-doc/README.md#next-pt-br-playthrough),
record the actual keys and full text, including any unexpected screen.

Run offline tests with `flutter test tooling/playtest/test test/console_playtest_input_test.dart`.

## Bridge setup

The Flutter web build exposes an opt-in DOM bridge for automation. Start the
web server as usual. Choose a dedicated session and point agent-browser at
the playtest configuration when opening the browser from the repository root.

```bash
export AGENT_BROWSER_HEADED=0
session="lcs-playtest-$$"
agent-browser --config tooling/playtest/agent-browser.json \
  --session "$session" open 'http://127.0.0.1:7361/?playtest=1'
```

The Dart controller resolves the same configuration relative to its own file
and checks that the browser is headless before interacting with the page.
Keep the session headless for the entire replay.

When the query flag is present, `#lcs-playtest-buffer` contains the current
80×25 console buffer and its `data-options` attribute contains option-looking
lines as JSON. This off-screen element is only active during a playtest.

`browser-use` has a persisted profile outside this repository at
`~/.config/browseruse/config.json`. If that MCP is used as a fallback, its
default profile must contain `"headless": true` as well as the
`BROWSER_USE_HEADLESS=true` environment override. Restart existing MCP
processes after changing either setting. An already-running server keeps its
old profile. For deterministic game replays, prefer the isolated
`agent-browser` session above and verify its user agent contains
`HeadlessChrome` before sending input.

```js
JSON.parse(document.querySelector('#lcs-playtest-buffer').dataset.options)
document.querySelector('#lcs-playtest-buffer').textContent
```

To send a key without relying on browser focus, set the bridge command
attribute and wait for the next buffer update.

```js
document.querySelector('#lcs-playtest-buffer').setAttribute('data-key', 'l')
```

Named keys are accepted as well (`Enter`, `ArrowLeft`, `Escape`, and so on).
The bridge consumes the attribute once and records the last consumed command in
`data-last-key` for diagnostics.

## Clean up save exports

`tooling/playtest/cleanup_save_exports.dart` identifies `lcsna_*.json` files directly in
`~/Downloads`, validates their save metadata, and keeps the most recently played
export. This cleanup keeps **one export across all campaigns**.
Use `--directory PATH` to choose a different folder. Only its top level is scanned.

```bash
# Preview the files that would be deleted; this is the default
dart run tooling/playtest/cleanup_save_exports.dart

# Permanently delete all matching exports except the newest
dart run tooling/playtest/cleanup_save_exports.dart --apply

# Preview a different directory
dart run tooling/playtest/cleanup_save_exports.dart --directory /path/to/exports
```

The script orders saves by their `lastPlayed` field, then by file modification
time and filename to break ties. It refuses to proceed if a matching entry is a
symlink, malformed, lacks a valid timestamp, or has inconsistent game IDs. It
checks metadata again before deleting. Run it only when no other process is
modifying those exports. Unrelated names are untouched. A filesystem error
during deletion can leave a partial cleanup.
