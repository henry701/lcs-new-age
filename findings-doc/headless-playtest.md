# Headless playtest observations

See the [playtest guide](../tooling/playtest/README.md) for the controller,
browser setup, console capture and export management.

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
