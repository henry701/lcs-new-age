# Headless playtest capture

## Compact controller

Run from the repository root after `flutter pub get`. The controller prints
Portuguese summaries. It never opens a game, imports an export or edits a save.

### Start offline

```bash
dart scripts/playtest.dart brief "$save"
dart scripts/playtest.dart brief "$save" "$previous"
dart scripts/playtest.dart roster "$save" 'Site47|persuasion|sleeperRecruit'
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
dart scripts/playtest.dart "$session"
dart scripts/playtest.dart "$session" --menu
dart scripts/playtest.dart "$session" --full
```

The first field is a checksum of the session and exact console text. Copy it
from the screen you inspected into `id`. It detects changed text, not hidden
state or a return to identical text. The following are **independent examples**
starting at the Portuguese title screen. Use the first for an unfamiliar menu.

```bash
dart scripts/playtest.dart "$session" "$id" o
dart scripts/playtest.dart "$session" "$id" o 'OPÇÕES DE JOGO' i 'OPÇÕES DE INTERFACE'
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

Use `dart scripts/playtest.dart "$session" "$id" --plan plan.json` or
`--plan -` for stdin. The controller accepts the guarded subset of the old
`lcs-batch.mjs` plans. For example, from the Portuguese title screen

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
Keep history separate. For [open translation checks](README.md#next-pt-br-playthrough),
record the actual keys and full text, including any unexpected screen.

Run offline tests with `flutter test test/scripts test/console_playtest_input_test.dart`.

## Bridge setup

The Flutter web build exposes an opt-in DOM bridge for automation. Start the
web server as usual, then open:

```text
http://127.0.0.1:7361/?playtest=1
```

When the query flag is present, `#lcs-playtest-buffer` contains the current
80×25 console buffer and its `data-options` attribute contains option-looking
 lines as JSON. This is intended for headless browser inspection; it is
 off-screen and inactive in normal builds. A playtest can capture a stable
 screen with:

```sh
export AGENT_BROWSER_HEADED=0
export AGENT_BROWSER_ARGS='--headless=new,--ozone-platform=headless,--disable-dev-shm-usage,--disable-cache'
```

The repository also includes `agent-browser.json`, which makes headless mode
the project default and supplies the same Chromium flags. Keep the environment
variables above in CI or shell snippets that may run from another directory;
explicit `--headed` remains an opt-in override for non-playtest work.

Keep those variables set for every `agent-browser` invocation. Do not use a
headed Chrome/Edge device for playtesting; the CLI session should remain
headless for the entire replay.

`browser-use` has a persisted profile outside this repository at
`~/.config/browseruse/config.json`. If that MCP is used as a fallback, its
default profile must contain `"headless": true` as well as the
`BROWSER_USE_HEADLESS=true` environment override. Restart existing MCP
processes after changing either setting; an already-running server keeps its
old profile. For deterministic game replays, prefer the isolated
`agent-browser` session above and verify its user agent contains
`HeadlessChrome` before sending input.

```js
JSON.parse(document.querySelector('#lcs-playtest-buffer').dataset.options)
document.querySelector('#lcs-playtest-buffer').textContent
```

To send a key without relying on browser focus, set the bridge command
attribute and wait for the next buffer update:

```js
document.querySelector('#lcs-playtest-buffer').setAttribute('data-key', 'l')
```

Named keys are accepted as well (`Enter`, `ArrowLeft`, `Escape`, and so on).
The bridge consumes the attribute once and records the last consumed command in
`data-last-key` for diagnostics.

## 2026-08-12 route note

The mass-shooting/founder follow-up used the strict-headless wrapper and DOM
buffer only; no headed browser was opened or focused. Captures and metrics are
under `/home/henry/tmp/agent-tmp/lcs-new-age-playtest/mass-shooting-context-20260812/`.
The live route covered hospital discharge, month-end news, courtroom notices,
and Portuguese newspaper chrome. The article-specific school variants are
validated deterministically in `test/newspaper/herald_translation_test.dart`.

Use screenshots only when investigating glyph rendering or fixed-width layout.
For translation checks, assert against the DOM buffer and option list instead
of OCR.

## 2026-08-12 profile-boundary replay

The rebuilt Portuguese profile route was replayed strictly headless with
`HeadlessChrome/150.0.0.0`. Already-localized weapon, clothing, task, Review,
sleeper, and equipment site values produced no false missing-translation
warnings after the display-boundary fixes. An armored profile row now renders
`Liberal +…` rather than the merged `Liberal+…` form. The final bridge measured
25 rows × 80 columns, no document overflow, and an empty
`#lcs-playtest-errors` channel. Screenshot:
`/home/henry/tmp/agent-tmp/lcs-new-age-playtest/profile-armor-fixed-8901.png`.

## 2026-08-12 CIA briefing telemetry replay

The rebuilt Portuguese CIA fixture was replayed through the opening siege
briefing with strict-headless Chromium (`HeadlessChrome/150.0.0.0`). The
display remained 25×80 with no document overflow and an empty
`#lcs-playtest-errors` channel. A prior run had logged the fully translated
briefing sentence as a missing key because `addparagraph` translated an output
from `LcsI18n.processString` a second time. The corporate and rural variants
shared the same boundary. They now mark those rendered paragraphs
`noTranslate`; the focused regression and clean replay show no warning.

Evidence: `/home/henry/tmp/agent-tmp/lcs-new-age-playtest/cia-briefing-fixed-8903.png`.

## 2026-08-12 city proper-name fallback

The police-subdue replay logged `San Antonio, TX` even though it is an
intentional generated proper-name fallback. `City.getName()` now uses the same
catalog-presence guard as site names: selected city translations remain
localized, while uncatalogued city names stay unchanged without false missing
telemetry. The focused vocabulary regression covers the boundary.

## 2026-08-12 police-behavior headline follow-up

The siege replay surfaced the player-facing major-event headline `BASTARDS`
and its censored alternative `[JERKS]` as missing Portuguese keys. They now
render as `CANALHAS` and `[BABACAS]`; the focused Herald regression passes.
The rebuilt strict-headless replay still reports 25×80, no overflow, and no
bridge errors.
