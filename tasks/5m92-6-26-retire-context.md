# Task: retire context selectors (contract PR B)

## Goal
Make the contract reject `context` selectors: schema, spec text, SPEC-062 Rust check, ratchet removal, conformance fixtures. Decisions taken by the owner: spec MAJOR (design-data-spec 8.0.0), CLI minor 0.64.0 set deliberately (this PR sets the bump, tag check per the CLI version rules), NO requires.cli raise, keep the status L3 context-selector check and the `contextSelectors` field, keep the engine context path for legacy readers (SPEC-087, spec sheet).

## Precondition (check FIRST on current origin/main)
Count relationship selectors in packages/design-data/visuals that still carry `context` (outside changelog/). If any remain beyond the 3 conformance fixtures this PR converts, STOP and report which components. Also confirm 2554 (accessibility fallback, open) touches none of your files; if it does, STOP and report.

## Bead
Bead: none on this host.

## In scope and design
Follow the design memo below exactly (section "PR B"). No render-compare needed (no pixels change): say so in the PR. Owner merges (spec + engine).


## PR B: 5m92.6.26, retire `context` selectors

**Precondition:** 0 context selectors in `packages/design-data/visuals`, which means S2 swatch (5m92.6.29) and S3b avatar (5m92.6.31) have merged. Check before opening:

```
python scan: relationship objects with "context" outside changelog/
```

The only remaining hits may be the 3 conformance fixtures this PR converts.

### Schema: `packages/design-data-spec/schemas/component-visual.schema.json:845-901` (`relationshipSelector`)

- Delete the `context` property (:853-856).
- Delete `if/then/else` (:886-897) and replace it with `"anyOf": [{"required": ["part"]}, {"required": ["between"]}]`. `additionalProperties: false` (:885) then rejects `context`.
- Rewrite the description (:900) without "either its `context` label" or "`context` cannot be combined…".
- **Keep** `derived[].context` (:54-61). It names a relationship record's context and is not a selector.
- `platform-deviation.schema.json:71` only mentions the visual schema. It does not `$ref` `relationshipSelector`, so there is no change.

### Spec text

- **`spec/component-visuals.md:291`.** Replace the first sentence with the structured form, `{"relationship": {"property", "part"|"between", ...}}`.
  - Delete "in place of `context`" and "A selector with `context` and any of … is invalid".
  - Add: "A selector **MUST NOT** name `context`."
  - Change "**MAY** add `position` … with `context` or with the structured fields" to "with the structured fields".
- **`:345-349` "Interim: relationship `context` strings".**
  - Rewrite as a short "Context selectors (retired)" note: they were removed in spec vN, and records keep `context` as a label only.
  - Delete the ratchet sentence (`tests/context_selector_baseline.rs`) and the "brittle … RECOMMENDED follow-up" paragraph.
- **`:359` SPEC-062 row.** Add "a selector naming `context`, or neither `part` nor `between`, is an error".
- **`:419` item 7 and `:459` "Structured relationships".** Reword so recipes no longer bind contexts (`:459` becomes history or is deleted).
- **`rules.yaml` SPEC-062 entry.** Assert text as above. In the SPEC-090 note at `:1185`, delete "which stays the identity key a recipe binds on".
- **`spec/relationship-format.md:114`.** Change "Renaming changes which recipe bindings resolve, so it is done with the recipe references" to state that renaming a context no longer affects recipe resolution (only the spec sheet's grouping and SPEC-087 `derived` entries).
- **`sdk/core/src/status.rs:23-26` doc.** L3 is "a recipe with no `relationship.context` selectors (the schema now forbids them; the check stays for older datasets)".

### Validation

- **`spec062.rs`.** Extend PR A's bare check: a selector with `context` is an error ("context selectors are retired; name `part`/`between`").
- Then delete the context-only message branch (:103-110) and the `e.get("context").is_none()` guard (:115). Every authored selector is now structured.
- Rust parity matters because `validate-dataset` does not schema-check base visuals.

### Engine: delete vs keep

| Site                                                                                                                                                                              | Decision                                                                                                               | Why                                                                                                                                                   |
| --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------- |
| `visual.rs:1602-1690` by-context branch and `by_scope` index                                                                                                                      | **keep**                                                                                                               | SPEC-087 (`spec087.rs:109`) resolves through it, and an older dataset on the new CLI must still render (`requires.cli` is a floor, not a ceiling).    |
| `visual.rs:1604-1615` (context + identity means label only)                                                                                                                       | keep                                                                                                                   | Lowered recipes from `with_context_selectors` carry both.                                                                                             |
| `visual.rs:3835-3863` `with_context_selectors`                                                                                                                                    | keep                                                                                                                   | The spec-sheet groups blocks by context label. Removing it is the label epic (L4), not this one.                                                      |
| `scope.rs:489-490`                                                                                                                                                                | keep                                                                                                                   | Legacy readers. It is cheap.                                                                                                                          |
| `visual.rs:1884-1889` miss text                                                                                                                                                   | keep                                                                                                                   | Legacy readers.                                                                                                                                       |
| `spec-sheet/src/lib.rs:265-340, 413`                                                                                                                                              | keep                                                                                                                   | They read the _lowered_ recipe's labels.                                                                                                              |
| Rust unit tests with context selectors (`visual.rs:8633, 11070, 11190, 11225, 11278`; `scope.rs:582-629`; `manifest_bindings.rs:216-242`; `spec071.rs:111`; `spec062.rs:244-258`) | keep, except `spec062.rs` tests that assert the context miss message. Convert those to the new "retired" error.        | They cover the legacy path that stays.                                                                                                                |
| `status.rs` `count_context_selectors` / `context_selectors` / L3 `:229`                                                                                                           | **keep unchanged** (recommended)                                                                                       | It is still true for older datasets and costs nothing. The JSON `contextSelectors` field and the CLI column stay, so there is no output-shape change. |
| `tests/context_selector_baseline.rs`                                                                                                                                              | **delete**                                                                                                             | The SPEC-062 error plus the schema replace the ratchet with a hard zero.                                                                              |
| `tests/common/baselines.rs:17, 34, 38, 186`                                                                                                                                       | delete the `CONTEXT_SELECTOR` const and the `SECTIONS` entry. Change the doc/test example to use `status`/`lint` only. |                                                                                                                                                       |
| `baselines.json` `contextSelector` in avatar, swatch, thumbnail                                                                                                                   | **delete the keys** (required: `parse_sections` rejects unknown sections)                                              | Do not keep a zero-assert. The validation error is the assert.                                                                                        |

### Conformance

- **Convert** the three fixtures to structured selectors. Give the matching relationship a `scope.part` if it lacks one, and keep each fixture's original expected error:
  - `invalid/SPEC-062/dataset.json`: its expected message pattern names "context 'Minimum height'", so rewrite the pattern to the structured "…the structured identity in selector…" form.
  - `invalid/SPEC-069` and `invalid/SPEC-071`.
- **Add** `invalid/SPEC-062-context/`: one selector `{"property": "...", "context": "..."}`. Expect a SPEC-062 error matching `context selectors are retired`.
- **Add** a valid case, or reuse an existing valid fixture, with structured selectors only, showing 0 SPEC-062 errors.
- **README:** add rows to `conformance/README.md`.

### Docs and skills

- No `.ai/` skill, docs-site page or tool mentions context selectors or `contextSelectors` (`git grep`, verified).
- `tools/design-data-agent-mcp/DEMOS.md:39` talks about the relationship `context` label, not selectors. Leave it.
- `docs/proposals/018-structured-relationship-identity.md`: optionally add a "Status: context selectors retired in spec vN" line. Do not rewrite it.

### CLI-visible effect and who breaks

- **New CLI on an older dataset with context selectors.** It loads and renders (engine paths kept), and `status` reports it unchanged. `validate-dataset` reports SPEC-062 errors, so `--strict` fails. That is the intended contract.
- **Platform extension visuals with context selectors** fail to load. `manifest.rs:633` `check_fragment` uses the schema from the dataset's spec dir; whether that is the dataset's or the CLI's embedded copy is **not verified**. The repo has 0 such visuals: ios `button-ios.json` and `switch-ios.json` are structured. Out-of-repo manifests are unknown.
- **Old CLI on new data:** no effect, because the data uses nothing new.
- **JS consumers of visuals** (design-data-mcp, site, wasm) read `boundBy.context` / `RelationshipRef.context` (record labels). Those are unchanged.

### Versions

- `@adobe/design-data-spec`: **major** (8.0.0). It removes an accepted schema form. Garth decides.
- CLI: **minor** (0.64.0). `validate-dataset` now fails on input it accepted.
- `requires.cli`: **no raise needed.** Data needs no new CLI feature. Garth decides.
- `@adobe/design-data` (data): patch for any baselines-only change. Probably none, since `baselines.json` lives in sdk.

### Test plan

- `cargo test -p design-data-core` (conformance, spec062, status, baselines unit test).
- `moon run sdk:test`.
- `moon run design-data:validate-visuals`: AJV with the new schema on all visuals must pass.
- `validate-dataset packages/design-data --strict`: valid.
- `design-data status --format json`: identical to pre-PR (diff the JSON).
- `node tools/render-compare/render-compare.mjs --changed`: expect 0 diffs, because no data or engine change. Quote the summary.
- Mutation checks:
  - Put `"context": "Disabled"` on one avatar selector in a scratch copy: AJV fails, SPEC-062 errors, and status drops avatar to L2.
  - Remove the `context` check in `spec062.rs`: `invalid/SPEC-062-context` fails.
  - Leave a `contextSelector` key in a `baselines.json`: the baselines loader panics with "unknown section". This is expected and proves the key removal is needed.

Rounds: 1–2. Owner click: yes.

**Rollback:** revert the PR. There is no data migration, so reverting re-allows the form without touching data. If only external breakage appears, a follow-up patch can downgrade the SPEC-062 context error to a warning without reverting the schema. The AJV schema still blocks in-repo data.


## Out of scope
Removing the engine context path, status L3 check, with_context_selectors, spec-sheet label grouping, requires.cli.

## Stop if
The precondition fails, the platform manifest schema behaviour (manifest.rs check_fragment) breaks a platforms/* profile, or any validate-dataset --strict regression appears.
