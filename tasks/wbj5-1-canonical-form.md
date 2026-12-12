# Manifest P1: canonical form, reason/basis, MANIFEST-008/010/011/012
STATUS: ready
HOST: grenda
VARIANT: sdk
CONFLICT: G4 sdk/core/src/graph.rs and manifest.rs (nothing else runs on them until this merges); spec files manifest.md and schemas/manifest.schema.json.

Goal: phase 1 of making a platform manifest the authored source of truth for an intentional divergence from the foundation (owner direction 2026-12-11; Nate's editor, platforms/studio/, writes manifests). Deliver the canonical form in the spec plus the checks that make it safe.
Bead: wbj5.1 (parent wbj5). Bead not on this host.
Owner decisions: A31 optional uuid on name-keyed records (phase 3, NOT this PR); A32 explicit `op: replace` when a foundation-named record is replaced (warning now, error at manifest spec 1.0.0; the op itself is phase 3, but the WARNING for an unmarked replace of a foundation name is in scope here only if trivial, else list it); A33 `reason` required on NEW entries (existing entries grandfathered optional); A34 Studio is a platform (platforms/studio/), no new manifest kind; A35 registry terms promotable (phase 5, not here).
In scope (all of it spec + sdk): (1) spec text: canonical form 3.1, ids and collisions 3.2, delta derivation 3.3 as normative where it constrains validators, non-normative where it describes tools (promote etc. are future); (2) manifest.schema.json: optional `reason` and `basis` on overrides[] and every extensions/* entry (reason required on new entries per A33: decide the mechanism that grandfathers existing manifests, e.g. a rule or a `spec` version gate, and say which); (3) rules registered in default_rules() (disabling each fails a test): MANIFEST-008 (manifest-owned record whose uuid or id already exists in the pinned foundation: error; today graph.rs:1115-1118 silently keeps the foundation entry), MANIFEST-010 (an entry whose applied result equals the foundation: redundant, reported by platform doctor), MANIFEST-011 (an entry whose `basis` no longer matches the foundation: drift, reported by platform doctor), MANIFEST-012 (two entries for the same target in one manifest: warning now, error at 1.0.0; today the last override silently wins); wire them into validate-manifest and platform doctor; (4) conformance fixtures valid and invalid for each; (5) changeset (spec minor, CLI-visible).
Out of scope: token rename (P1b), registry extensions, uuid on name-keyed records, op rename/replace, apply/promote commands, $extensions slot, schema overrides (no-go, spec/manifest-schema-override-spike.md).
Constraints: CLI-visible sdk work: follow the CLI version section of orchestrated-work.md (main is untagged-ahead at 0.63.26: no bump). requires.cli untouched. Existing manifests (platforms/ios, react-spectrum, web-components) must still validate with NO new errors (warnings only); show validate-manifest output before and after for each. wasm-visual size delta reported, never raise the budget. Mutation-check every new rule. Verify things that are marked 'not verified' in the design text below against the code, and say what you found.
Precedent: how MANIFEST-007 and the existing manifest diagnostics are implemented and registered; PR 2554-style spec plus engine slices.
Stop if: collision detection needs the foundation pin/version resolution that does not exist yet (report what is missing and what you did instead); or an existing manifest in the repo would error.

## Design text (from the owner-approved memo; paths relative to packages/design-data-spec/ are S/)
## 3. Manifest format: the canonical form of a divergence

There are three sources of truth: the **foundation** (`packages/design-data`), a **platform manifest** (`platforms/<id>/`), and a **new dataset** (Studio or a product). Each one stores only what it owns. Everything else is derived: applied datasets, deltas and promotion PRs.

### 3.1 Canonical form: full records for what the manifest owns, field entries for what it changes

| What the manifest holds | Canonical form | Why |
|---|---|---|
| A record the manifest **owns** (new token, component, relationship, mode set, registry term, field) | **The full record**, in the same schema as the foundation, one file per artifact under `extensions/<kind>/` | Moving it is a file move with no translation. It validates against the same Layer-1 schema (the spike holds) |
| A change to a **foundation-owned** record (value, `$ref`, name, an added mode) | **One divergence entry per target**, keyed by the target's identity, holding only the changed fields plus `basis` (the foundation values it replaced) and `reason` | Stores the decision, not a copy. `basis` makes drift detectable when the foundation moves |
| Taking something **out** | An op: `exclude`/`includeNames` for tokens, `op: remove` for relationships, mode sets and modes | There's no record to hold |

Rules that make this a source of truth, not an op log:

- **State, not history.** An entry describes the end state. Applying the same manifest twice gives the same dataset, and file order doesn't change the result. Today a later override silently wins (`manifest.md` Provenance: "the last override wins"). In canonical form, **two entries for the same target are an error** (MANIFEST-012).
- **Entry identity = (kind, target identity).** That's the key for diffing, moving and conflict checks.
- Existing mode-set ops (`addMode`, `setDefault`) already work as field-level divergence entries on a foundation set, so they stay. A whole set the manifest owns is a full record.
- Existing manifests stay valid. A writer (Studio, `platform promote`) always emits the canonical form. `validate-manifest` warns about duplicate targets until spec 1.0.0, then errors.

New fields and files:

- `reason` and `basis` (optional) on `overrides[]` and every `extensions/*` entry. `basis` replaces the in-memory `overriddenFrom` as the persisted record.
- `overrides[].name`: a token rename on the same uuid, which can be combined with `value` or `$ref`.
- `extensions/registry/<registry>.json`: **full term records** the manifest owns (validated against `registry-value.json#/$defs/value`), plus divergence entries for foundation terms (`label`, `deprecated`, `aliases`).
- `op: replace` for a foundation-named component, field or mode set (Q2). Without it, a full record with a foundation name is a collision.
- `op: rename` on name-keyed records only after Q1 gives them a uuid. A rename is then just a divergence entry on `name`.

**Apply order** (extends `manifest.md` Application order): vocabulary first (**registry → fields → mode-sets**), then include → includeNames → exclude → overrides (value, `$ref`, name) → extension tokens → components → implementations → visuals → platform-extensions → relationships → deviations.

### 3.2 Ids, fresh UUIDs and renames

- **An id is minted once, in the source of truth that creates the record, and never again.** Studio mints at its authoring boundary (it already does, about 100 sites, and stores formula-generated ids in `publications.json`). Export, apply, promote and demote copy ids and never mint them.
- **A move keeps identity.** That's why only uuid-identified records move cleanly. A name-keyed record (component, mode set, mode, term, field) is identified by a string a rename changes, so Q1 (optional `uuid`) is a precondition for name-keyed renames moving between sources.
- **A rename is a divergence on the name, keyed by uuid.** Promoting it renames the foundation record in place. That changes `legacyKey` and is a breaking output change, so it follows the Evolution rules (deprecate the old name, or ship in a major).
- **A registry term's id is its value**, so two sources can mint the same id with different meanings. The check is content, not just the key (MANIFEST-009).

**Collision rules**

| Case | Result |
|---|---|
| A manifest-owned record whose uuid or id already exists in the pinned foundation | Error **MANIFEST-008**. To change a foundation record, write a divergence entry. Today this is silent (`graph.rs:1115-1118`) |
| A full record with a foundation name and no `op: replace` | Warning now, error at 1.0.0 (Q2) |
| Two entries for one target in one manifest | **MANIFEST-012** (see 3.1) |
| The same uuid or id owned by two manifests with **identical** content | Info: a shared candidate, which counts as promotion evidence ("two platforms need it") |
| The same uuid or id in two manifests with **different** content | **MANIFEST-009**: blocks a promote or a manifest-to-manifest move until resolved |

### 3.3 Deriving a delta between two sources

1. **Normalize.** Apply each manifest to the foundation at the same pin. To compare the foundation itself, apply nothing. If the pins differ, rebase the older one onto the newer foundation first. An entry whose `basis` no longer matches is reported as drift (MANIFEST-011), never merged silently.
2. **Match by identity:** uuid for tokens and relationships; name or id for the rest (uuid after Q1). Never match by label or value, which Studio's own invariant also forbids (`master-migration-plan.md:115`).
3. **Classify each identity:** only in A, only in B, in both and different (list the changed fields), or in both and equal.
4. **Attribute each difference** to the entry that caused it, using the in-memory provenance (`overriddenBy`) extended to every kind. A delta row then names the entry you'd move.

`platform doctor` uses the same machinery against the foundation: an entry whose applied result equals the foundation is redundant (MANIFEST-010), and one whose `basis` is stale has drifted (MANIFEST-011). I didn't read `sdk/core/src/record_diff.rs`, but it's the likely base.

Worked examples (all canonical form):

```json
// (1) extensions/registry/states.json: a term this manifest owns
{ "registry": "states", "values": [
  { "id": "pressed-long", "label": "Long press", "reason": "iOS context menus",
    "governance": { "status": "draft" } } ] }

// (1) extensions/mode-sets/interface-level.json: a mode set this manifest owns (works today)
{ "name": "interfaceLevel", "modes": ["base", "elevated"], "default": "base",
  "reason": "iOS elevated surfaces" }
```

```json
// (2) manifest.json overrides[]: a divergence entry renaming a foundation token, same uuid
{ "target": "bf24d15e-ad86-4b6a-a9e0-e8fd49a5ae30",
  "name": { "property": "corner-radius", "size": "small" },
  "basis": { "name": { "property": "corner-radius-75" } },
  "reason": "Studio t-shirt naming rule" }
```

```json
// (3) extensions/components/rating-studio.json: a full owned record with fresh ids
{ "$id": "https://…/components/rating-studio.json", "name": "rating-studio",
  "displayName": "Rating (Studio)", "meta": { "category": "inputs", "documentationUrl": "" },
  "$extensions": { "com.adobe.spectrum-studio": { "recordId": "6f0c…-uuid" } },
  "reason": "Prototype from Studio components editor" }
// extensions/relationships/rating-studio.json
[ { "uuid": "1c9e…-fresh", "scope": { "component": "rating-studio" },
    "$ref": "accent-color-900", "reason": "assignment a-17" } ]
```

**`validate-manifest` and `platform doctor` must check:** MANIFEST-008 to 012, MANIFEST-007 (already specified), and the registry rules (SPEC-009 and others) against foundation registries plus manifest registries.

## Memo phase row
| **1 (for Nate)** | Canonical-form spec (3.1-3.3) + Studio mapping doc, `reason`/`basis` on entries, MANIFEST-008 (uuid collision), 010 (redundant), 011 (drift), 012 (duplicate target) | `S/spec/manifest.md`, `S/schemas/manifest.schema.json`, `sdk/core/src/graph.rs`, `sdk/core/src/manifest.rs` | G4 (graph.rs, manifest.rs) | Grenda engine | No (untagged-ahead) | Merge | 2 |
