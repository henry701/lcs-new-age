# Project Scripts

## Headless playtest

Start with `dart scripts/playtest.dart brief "$save"` for an offline summary.
Use `dart scripts/playtest.dart roster "$save" 'Site47|persuasion'` to find people.
For a live session, `dart scripts/playtest.dart "$session"` reads the screen and
prints the ID needed for the next key. See the [short controller guide](../findings-doc/headless-playtest.md#compact-controller)
for guarded batches, row changes, full maps and handoffs.

## Clean up save exports

`scripts/cleanup_save_exports.dart` identifies `lcsna_*.json` files directly in
`~/Downloads`, validates their save metadata, and keeps the most recently played
export. This is a **global** cleanup across campaigns, not one save per campaign.
Use `--directory PATH` to choose a different folder; subdirectories are not scanned.

```bash
# Preview the files that would be deleted; this is the default
dart run scripts/cleanup_save_exports.dart

# Permanently delete all matching exports except the newest
dart run scripts/cleanup_save_exports.dart --apply

# Preview a different directory
dart run scripts/cleanup_save_exports.dart --directory /path/to/exports
```

The script orders saves by their `lastPlayed` field, then by file modification
time and filename to break ties. It refuses to proceed if a matching entry is a
symlink, malformed, lacks a valid timestamp, or has inconsistent game IDs. It
checks metadata again before deleting; run it only when no other process is
modifying those exports. Unrelated names are untouched. The operation is not
transactional: a filesystem error during deletion can leave a partial cleanup.

## Localization scripts

Canonical ARB layout rules:
- Keys are split by deterministic key hash (not by file size).
- JSON objects are recursively sorted by key.
- All locale files must be duplicate-free across files.
- Canonical filenames are only `app_<locale>_part01.arb` ... `app_<locale>_part32.arb` (no unlabeled file).

Primary commands:

```bash
# Validate canonical layout (used by CI + pre-commit)
dart run scripts/maintain_arb_catalogs.dart --check

# Fix layout drift (re-shard + re-sort + remove obsolete files)
dart run scripts/maintain_arb_catalogs.dart --fix
```

## find_translatable_strings.dart

Extracts user-facing strings from `lib/` and syncs missing keys into locale catalogs.

```bash
# Add missing keys and rewrite locales in canonical hash-sharded layout
dart run scripts/find_translatable_strings.dart

# Extraction only (no writes)
dart run scripts/find_translatable_strings.dart --print-only

# Machine-readable current key set, useful before a dead-key review
dart run scripts/find_translatable_strings.dart --json > /tmp/live-i18n-keys.json

# Remove reviewed dead non-metadata keys from all locale catalogs
dart run scripts/find_translatable_strings.dart --prune-dead

# Control shard count explicitly
dart run scripts/find_translatable_strings.dart --hash-shards=32
```

Notes:
- Additive sync is the default: existing translated values are preserved and
  dead source keys are not pruned automatically.
- `--prune-dead` requires a full scan. Combining it with `--glob` fails before
  writing any catalogs. Review generated templates and the resulting diff.
- Existing translations referenced by Dart literals, including adjacent strings
  and gender variants of referenced base keys, survive pruning even when the
  extractor misses a wrapper. This extra check runs only during pruning and
  does not add arbitrary internal strings to the translation queue.
- The extractor includes `type_name` and every `encounter_name` from
  `assets/xml/creatures.xml`. To review just that source and its loader, use
  `--json --glob=creature/creature_type_xml.dart`.
- Detects wrapper literals plus random-list literals (`.random`, `[lcsRandom(...)]`).
- Detects `LcsI18n.tr(...)` literals used for dynamic inserted values.
- Detects `LcsI18n.processString(...)` templates, including triple-quoted multiline templates, as one complete catalog key. Use that form for generated multi-paragraph prose; do not concatenate translated paragraphs before layout.
- Not a full semantic extractor: some strings assigned to locals and only rendered later through wrappers can still require manual sweep work.
- **Critical:** User-facing name+possessive and fragment composition (e.g. "$name's Foo", name + "'s wounds", random flavor starting with ' or space) must be converted to complete placeholder templates (`"{name}'s Foo"`, `"{name} clutches at the wounds."`) BEFORE extraction. Fragments produce unorderable/grammatically invalid output in pt_BR and other locales. The extractor intentionally skips `$...`, apostrophe-led fragments, and lowercase leading-space fragments to avoid catalog pollution while still allowing intentionally indented complete sentences; convert fragments first.
- Apostrophe handling: wrapper/assignment patterns are escape-aware, and random-list chunk extraction is quote-aware so apostrophes inside double-quoted strings are not treated as separate single-quoted literals. Always prefer `"..."` for strings containing `'`.
- Generated templates selected through destructuring (for example `(short, template) = [...].random`) are not reliably discovered. Add their complete keys to both canonical catalogs with `merge_arb_entries.dart`, then run the catalog check; do not leave those generated names as raw interpolation.

## merge_arb_entries.dart

Merges translated batch files back into locale catalogs and writes canonical layout.

```bash
dart run scripts/merge_arb_entries.dart --locale=pt_BR --source=translation_workspace/untranslated_pt_BR.arb
```

Notes:
- `--target` is deprecated/ignored.
- Keys are always routed by hash shard.

## get_untranslated_strings.dart

Builds a translation batch from all locale files.

```bash
dart run scripts/get_untranslated_strings.dart --locale=pt_BR --limit=50 --output=translation_workspace/untranslated_pt_BR.arb
```

Notes:
- Scans canonical ARB files only.
- Does not import runtime untranslated-log shards.
- Does not currently provide a first-class per-part focused exporter.

## translation_status.dart

Reports source/target coverage and keyset drift.
Supports per-part (`part01`...`part32`) metrics for agent-friendly prioritization.

```bash
dart run scripts/translation_status.dart
dart run scripts/translation_status.dart --json
dart run scripts/translation_status.dart --per-part
dart run scripts/translation_status.dart --locale=pt_BR --part=part07
```

## validate_catalog_prefixes.dart

Checks that translated control labels preserve their source prefixes, such as
`A -`, `1 -`, and `Enter -`. These prefixes are part of the game's input/display
contract and must not be replaced with translated words, en dashes, or removed.

```bash
dart run scripts/validate_catalog_prefixes.dart
dart run scripts/validate_catalog_prefixes.dart --json
```

## interpolation_status.dart

Reports remaining string interpolation usage in `lib/`, including a high-confidence subset in console wrapper string arguments.

```bash
dart run scripts/interpolation_status.dart --limit=40
dart run scripts/interpolation_status.dart --json
dart run scripts/interpolation_status.dart --check --json
dart run scripts/interpolation_status.dart --all --json > /tmp/interpolation-audit.json
dart run scripts/interpolation_status.dart --all --check --json
```

Notes:
- Use this before translator batches to identify strings that still rely on `$...` interpolation.
- Use `--all --check` for repo-wide completion: it fails until every raw
  interpolation is either removed or has a precise file/line/text rationale in
  `allEntries` of `scripts/interpolation_allowlist.json`.
- Extraction intentionally skips `$...` literals; convert to placeholder templates where practical (`{name}`, `{value}`, etc.).
- Output includes:
  - direct wrapper-argument hits: high-confidence
  - wrapper-context hits: broader coverage for multiline/manual sweep review
  - `--all`: every raw interpolated literal, including implementation-only
    diagnostics and identifiers, for the full manual audit corpus
- The tracked `scripts/interpolation_allowlist.json` is loaded by default.
  `--check` fails for unclassified hits **and** stale allowlist entries. Each
  allowlist entry must be an exact file/context/literal match with a reason and
  may cover only diagnostics, control markup, or numeric/layout-only output.
  It must never suppress player-facing prose, names, possessives, or fragments.

## clean_untranslated.dart

Extracts untranslated strings from ARB files and writes them to a staging file.

Untranslated strings are those where value equals key or is empty. This script
can also remove untranslated entries from the canonical ARB files (destructive operation).

```bash
# Extract untranslated strings to default workspace location
dart run scripts/clean_untranslated.dart --locale=pt_BR

# Extract to custom output path
dart run scripts/clean_untranslated.dart --locale=de --output=staging/de_pending.arb

# Preview only (dry run)
dart run scripts/clean_untranslated.dart --locale=pt_BR --dry-run

# Extract without removing from ARB files (safer)
dart run scripts/clean_untranslated.dart --locale=pt_BR --no-remove
```

**Note:** Prefer `get_untranslated_strings.dart` for non-destructive extraction.
Use this script only when you need to clean/remove untranslated entries from ARB files.

## maintain_translations.dart

Legacy comprehensive translation maintenance script.

Provides operations for maintaining ARB catalogs including:
- Deduplication across locale files
- Splitting merged files by hash shard
- Extracting untranslated strings to separate files

```bash
# Full maintenance with untranslated extraction
dart run scripts/maintain_translations.dart --locale=pt_BR --extract-untranslated

# Only extract untranslated strings
dart run scripts/maintain_translations.dart --locale=pt_BR --operation=extract-untranslated

# Dry run to preview changes
dart run scripts/maintain_translations.dart --locale=pt_BR --dry-run
```

**Note:** This is a legacy script. Prefer `maintain_arb_catalogs.dart` for validation
and `get_untranslated_strings.dart` for extraction in new workflows.

## validate.dart

Pre-commit validator.

Runs:
1. `dart run dart_pre_commit`
2. `dart run scripts/maintain_arb_catalogs.dart --check`

```bash
dart run scripts/validate.dart
```

## Recommended Loop

```bash
# 1) Sweep remaining interpolation / source-template debt
dart run scripts/interpolation_status.dart --check --json

# 2) Refresh catalogs from code (additive)
dart run scripts/find_translatable_strings.dart

# 3) Inspect status
dart run scripts/translation_status.dart

# 4) Extract a translation batch
dart run scripts/get_untranslated_strings.dart --locale=pt_BR --limit=50 --output=translation_workspace/untranslated_pt_BR.arb

# 5) Translate the batch file

# 6) Merge translated entries
dart run scripts/merge_arb_entries.dart --locale=pt_BR --source=translation_workspace/untranslated_pt_BR.arb

# 7) Validate canonical layout
dart run scripts/maintain_arb_catalogs.dart --check
```
