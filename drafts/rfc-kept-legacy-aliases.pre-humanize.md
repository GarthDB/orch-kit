# [DRAFT RFC] Kept legacy aliases: how platforms keep shipping deprecated token names

> Draft RFC for discussion. Nothing here is decided. It asks platform teams (Spectrum Web Components, React Spectrum, iOS, Android) and the design-data maintainers how a platform should keep shipping token names that the dataset has deprecated. It follows [#2428](https://github.com/adobe/spectrum-design-data/discussions/2428) (generating SWC's token stylesheet from design data), whose open question 4 this one tries to answer.

## Why

Platform manifests select a subset of the dataset for one platform. By default a manifest does not emit deprecated records. That is the right default for new work. But some platforms still ship deprecated names as live tokens, because their components or apps use them.

I counted the names that SWC gen2 or iOS ship as live tokens and that match only deprecated records:

| Platform       | Names | Notes                                                       |
| -------------- | ----- | ----------------------------------------------------------- |
| SWC (gen2)     | 221   | Listed by hand in `platforms/web-components/README.md`      |
| iOS            | 550   | From the iOS platform matching scope; not yet in a manifest |
| Both           | 157   | Shipped by SWC and iOS                                      |
| React Spectrum | 1     | Taken from the same scope, not re-derived                   |
| Android        | 0     |                                                             |

That is 614 distinct names for SWC and iOS together. I re-checked the SWC figure: all 221 names in the README match only deprecated records and none matches a live one. I did not re-derive the iOS, React Spectrum or Android numbers. I took them from the platform matching scope.

These deprecations were not mistakes. Two design RFCs made them, with written reasons:

- #753, semantic layout tokens, deprecated hundreds of component-specific spacing tokens in `@adobe/spectrum-tokens` 14.3.0 (617 of the 740 deprecated records counted here).
- [#1503](https://github.com/adobe/spectrum-design-data/discussions/1503), the size taxonomy, deprecated more in 15.8.0. It already kept 45 tokens active because platforms needed them.

Un-deprecating the 614 would undo those decisions for every consumer. Dropping them would break the platforms that ship them. So the names need a third path.

## What exists today

I sorted the 614 by what replaces each name:

| Group                       | Count | What it is                                                                                                  |
| --------------------------- | ----- | ----------------------------------------------------------------------------------------------------------- |
| Value change                | 434   | Replaced by a live record with a **different** value. SWC 141 (40 used by gen2 component CSS), iOS 390      |
| Same-value rename           | 92    | Replaced by a live record with the same value. SWC 63 (19 used), iOS 85                                     |
| No replacement              | 81    | Deprecated with no `replacedBy`. 48 carry a written reason. The 33 without a reason are shipped only by iOS |
| Replacement also deprecated | 7     | The `replacedBy` points at another deprecated record. That is a data fix, not a policy question             |

Of the 59 deprecated names SWC components use, 19 are same-value renames and 40 would change pixels if SWC moved to the replacements. Example: `tooltip-maximum-width` is 160px on desktop and 200px on mobile. Its replacement, `container-maximum-width-xxs`, is 144px.

iOS is built from token data 13.0.0, which is before the 14.3.0 and 15.8.0 batches. So its 550 names are mostly a migration backlog, not evidence that the deprecations were wrong. 390 of the 550 are value changes.

Today the only record of these names is a list in the SWC README. It is prose. No tool reads it, no test counts it, and a name can leave the list or the platform without anyone noticing. SWC's `swc-tokens` reads the legacy package, which still contains them, so nothing has broken yet. It breaks when a platform moves to reading a manifest, which is what #2428 proposes.

I also tried the obvious fix on a scratch copy. I removed `lifecycle` from 16 records (the `steplist-step-default-*` names and the `slider-control-height-*` names). `design-data validate` passed. The legacy output needed regenerating, and 36 lines differed. Consumers would see "Newly Un-deprecated" in the release notes. So un-deprecating is mechanically easy. The problem is what it says: that the 753 and 1503 decisions were wrong for everyone, when they were wrong for one platform's timeline.

## Proposal

The working direction is a **kept alias**. A platform manifest names deprecated records and opts them back into that platform's output, with their own value. The deprecation stays true in the dataset and for every other consumer.

The direction so far, which this RFC wants challenged:

- Do not un-deprecate.
- One mechanism covers both the value-changing names and the same-value renames.
- The 81 no-replacement names stay deprecated and are served the same way where a platform ships them.
- What a platform still uses after that is a migration backlog, and the platform owns it.

### The manifest field

A new optional field, `keptAliases`, next to `overrides`. The simplest shape is a list of legacy names:

```json
{
  "platform": "web-components",
  "exclude": ["..."],
  "keptAliases": [
    "tooltip-maximum-width",
    "progress-circle-size-medium",
    "avatar-size-100"
  ]
}
```

A name selects every deprecated record with that `legacyKey`, so desktop and mobile records come together. `tooltip-maximum-width` brings both 160px and 200px. `avatar-size-100` brings 24px and 28px, where the replacement has only 24px. That is the case a kept alias exists for.

Two alternatives:

| Shape                           | Example                     | Trade-off                                                                                                                                                                                                                                                |
| ------------------------------- | --------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| List of legacy names (proposed) | `"avatar-size-100"`         | Matches how platforms already talk about these names, and how the README lists them. Breaks if a name is not unique to one component                                                                                                                     |
| Query                           | `"legacyKey=avatar-size-*"` | Short for families like `avatar-size-*` (17 names). Matches by pattern, so a new deprecated record could join silently. The SWC manifest's broad `exclude` queries already have that problem: they remove any record added later with the same name key |
| Per-record UUID                 | `"f3293ec2-..."`            | Exact, and the same as `overrides[].target`. Unreadable, and a desktop/mobile pair needs two entries                                                                                                                                                     |

### What the engine does

- The record stays deprecated in the dataset and in the foundation. Nothing is written back to token files.
- The platform view emits the record as a live token under its `legacyKey`, with its own value. The same applies to DTCG and CLI outputs.
- Application order gets one more step: `include`, `exclude`, `overrides`, then `keptAliases`, then extension tokens. A kept alias is not removed by an `exclude` that matches its name, because `exclude` runs first and the alias is added after.
- The platform README lists the kept aliases from the manifest. The hand-written list goes away.

### Validation

- A name must match at least one deprecated record. A name that matches a live record, or nothing, is an error.
- Warning: the platform no longer ships a kept alias. I do not yet know how the engine would learn that. It might need the platform's own list of used names, so this check may not be possible for all platforms.
- Warning: the live replacement now has the same value as the kept alias. The alias is then a plain rename, and a migration is a find and replace.
- The count of kept aliases goes into the platform's exact-count test. The SWC test already asserts an exact record count (2,125), so a changed alias list shows up in review.

### Reporting

A command that lists a platform's kept aliases, each with its replacement and the value difference:

```text
design-data platform kept-aliases --platform web-components
tooltip-maximum-width   160px / 200px   ->  container-maximum-width-xxs   144px   value differs
progress-circle-size-medium   32px / 40px   ->  (replacement)   same value   rename
```

The second line is illustrative. I did not run the command, because it does not exist. A platform team uses it to plan the migration and count the burn-down.

### What this does not change

- Deprecation semantics for new work. A deprecated token is still deprecated.
- The contents of the legacy `@adobe/spectrum-tokens` package.
- Any decision to un-deprecate a record. That stays a separate question per record, for the owner of the component.

## Alternatives

| Alternative                                         | Cost                                                                                                                                                                                                      | Why not, or why maybe                                                                                                                      |
| --------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------ |
| Un-deprecate the records                            | Reverses #753 and #1503 for every consumer. Hides the migration signal                                                                                                                                    | Rejected. Right for individual records if their owner says the deprecation was wrong, and I would still do that one at a time              |
| `legacyAliases` list on the live replacement record | A model change. Today a record has one `legacyKey`, and token names are derived, per [proposal 023](https://github.com/adobe/spectrum-design-data/blob/main/docs/proposals/023-legacy-name-derivation.md) | Covers only same-value renames. A value change cannot live there, because the alias must keep the old value. Two mechanisms instead of one |
| Platforms migrate with no kept alias                | SWC would take 40 visual changes in components it uses. iOS would take up to 390                                                                                                                          | Deliberate and clean, but it makes the migration a precondition for reading a manifest, not a plan                                         |
| Status quo: README list only                        | None now                                                                                                                                                                                                  | No machine-readable contract. The list can drift from what a platform ships                                                                |

I lean toward the kept alias. It keeps the deprecation true and the platform pixels the same.

## Open questions

1. **Field shape.** List of names, query or UUID? Is a name unique enough, or should an entry also take a component?
2. **Expiry.** Should a kept alias carry a review date? The two-minor-version window in the evolution rules does not fit a platform that pins a version. A date might fit better.
3. **Burn-down owner.** Who owns the migration for each platform? For iOS it is the team that rebuilds the manifest. For SWC it is the gen2 team. React Spectrum has one name.
4. **Legacy package.** Should the legacy package mark kept aliases? It does not today, and the RFC leaves it alone.
5. **Same-value renames.** Should a rename instead get a second legacy name on the live record, as in the alternative above? That is a model change, and I would only do it if it makes the second mechanism unnecessary.
6. **The 81 with no replacement.** Is "stays deprecated and gets served by kept alias" right? 12 `steplist-step-*` names SWC ships were deprecated as "component-specific value". Their owners may want them live.

## Rollout

1. **Spec and engine.** Add `keptAliases` to the manifest spec and the schema. Support it in the engine with conformance fixtures: one that passes, one name matching nothing, one matching a live record.
2. **Platforms adopt it.** SWC and iOS manifests list their kept aliases and drop the README-only lists. SWC can start with the 59 used names and add the rest. React Spectrum adds its one name.
3. **Platforms migrate.** Each team moves off kept aliases at its own pace. The manifests shrink, and the report command is the burn-down. Same-value renames go first, because they are find and replace.

Feedback welcome here, especially on the field shape (question 1) and who owns the burn-down (question 3).
