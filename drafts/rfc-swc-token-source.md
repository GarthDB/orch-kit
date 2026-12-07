# [DRAFT RFC] Generating SWC's token stylesheet from design data

> Draft RFC for discussion. Nothing here is decided. This asks the Spectrum Web Components team for feedback and timing. It does not ask for a PR, and nothing changes in `spectrum-web-components` unless you say so.

## Why

SWC gen2 components write `token('accent-background-color-default')` in CSS. `@adobe/postcss-token` resolves that call through `lookupToken()` from `@adobe/swc-tokens`. `swc-tokens` builds its data from the legacy `@adobe/spectrum-tokens/src` flat files (pinned at 15.6.0) plus its own `custom/*.json` (`animation.json`, `typography.json`, `deleted.json`). It also generates `gen2/packages/swc/stylesheets/tokens.css`, which defines 1,771 `--swc-*` custom properties.

On the design-data side, the dataset (tokens, anatomy, relationship records that carry legacy names, visual recipes) is now the source of truth for the legacy `@adobe/spectrum-tokens` package. So SWC reads the flat package, which is generated from the dataset. Names, deprecations and renames reach SWC through a lossy format, and SWC keeps its own overrides on top to patch the gaps.

I wanted to know if SWC could read design data directly and get the same result. I ran a spike to find out (branch `spike/swc-token-source` in this repo, no PR). The short answer: for the two components I rendered, yes, pixel for pixel. For the whole token set, mostly, with a short list of decisions that belong to you.

## What exists elsewhere

| Option | What it is | Notes |
| --- | --- | --- |
| `@adobe/spectrum-tokens` (today) | Flat JSON files, generated from the dataset | What `swc-tokens` reads now. Pinned version, so SWC moves when it bumps |
| Design-data platform manifest | A file that selects and names a subset of the dataset for one platform | A `web-components` manifest exists (platforms/web-components, PR 2425). The `design-data` CLI can emit platform views through it |
| `swc-tokens` generator | Builds `tokens.css` and `lookupToken()` from the flat files | The part this RFC would feed from a different source |

The `web-components` manifest encodes the set gen2 ships. It lists 1,072 token names exactly, has 139 exclude queries, 44 extension records for the 43 names only SWC has, and 6 relationship removes. Its README lists the 221 deprecated legacy aliases SWC still ships. I did not re-check these manifest counts for this RFC; I took them from the PR.

## What the spike found

The spike generates a `tokens.css` from the manifest and compares it to SWC's current file.

SWC's file has 1,771 names. The spike generated 1,550. The other 221 are deprecated-only legacy names, which the manifest does not emit by default.

| Of the 1,550 generated | Count | Meaning |
| --- | --- | --- |
| Equal | 1,448 | Same value |
| Alias-only | 90 | Same once `var()` chains resolve (light/dark, desktop/mobile) |
| Notation-only | 3 | `0.89` vs `0.8889` multipliers |
| Different | 9 | A real value difference |

The nine differences:

| Token | SWC today | Generated |
| --- | --- | --- |
| `card-minimum-width-large` | 270px | 288px |
| `tooltip-tip-width` | 10px / 12px | 8px / 10px |
| `tooltip-tip-height` | 5px / 6px | 4px / 5px |
| `gradient-stop-2-premium`, `gradient-stop-2-avatar` | 67% | 66% |
| `card-selection-background-color` | 48% white (light) | 51% white (light) |
| `floating-action-button-drop-shadow-color` | resolves to 16% black | 15% black |
| `illustrated-message-vertical-maximum-width` | 380px | 352px |
| `color-wheel-minimum-width` | 175px / 219px | 144px / 180px |

My guess is version drift, because SWC pins `@adobe/spectrum-tokens` 15.6.0 and the dataset has moved since. **I have not verified that.** It is an open question below.

I also built `swc-badge` and `swc-button` twice in Chromium, once with SWC's `tokens.css` and once with the generated one. That is 426 cases. Computed styles (33 properties, host and shadow elements) were equal in 426 of 426. Screenshots at 2x with zero pixel tolerance were equal in 426 of 426. None of the nine different tokens is used by those two components, so that result says nothing about the nine.

One more set of numbers matters for the deprecated names. Of the 1,771 tokens SWC defines, 541 are used by gen2 components, counting `token()` calls and `--swc-` references and ignoring the generated stylesheet. 231 of the 1,771 are deprecated in the dataset, and 64 of those 231 are used by components: `avatar-size-*`, `thumbnail-size-*`, `progress-circle-size-*`, `accordion-minimum-width`, `tooltip-maximum-width` and more. 221 of the 231 are the names the spike does not generate, and 59 of those 221 are used. The other 10 are generated; I did not check why. They are `component-height-*` (7 names), `side-focus-indicator`, `strikethrough-day-thickness` and `tab-selection-indicator-thickness`, and every token record for them is marked deprecated. 5 of the 10 are used. So retiring the deprecated names is not free: components use some of them.

## Proposal

A loader in `swc-tokens` that reads design data and emits the same intermediate shape the current loader produces. It would read the manifest or the dataset, through a build step or a published package. That choice is open.

Today `loadTokenSources()` in `src/tokens.js` reads the spectrum files and the `custom/` files, and that output feeds both `tokens.css` and `lookupToken()`. For names that stay, nothing else changes: the generator, the `token()` syntax, the component CSS and the `custom/*.json` overrides stay as they are. The deprecated names are the exception. Either design-data emits the used ones as kept aliases, which needs no component change, or the components move to the replacement names, which is a change on the SWC side. That choice is yours (see open questions).

1. Add the loader behind a flag. The default stays the legacy path.
2. Add a conformance check that builds both and compares them name by name: equal, alias-only, notation-only, different. The spike's `compare.mjs` does this already.
3. Decide the deprecated-name policy and the value differences with you before the flag flips.
4. Flip the default once the check is clean or every difference has an agreed answer. Keep the legacy path for one release.

My estimate for the loader is one to two days. I read `src/tokens.js` and `scripts/diff-versions.js`, but I have not built the loader, so treat that as a guess. The rest is policy. `scripts/diff-versions.js` reads `renamed` from the legacy token files, so the renamed-token handling needs an equivalent in design data. `custom/deleted.json` has 105 entries and needs a decision too.

The SWC team is busy with gen2. I am not asking you to do this. The design-data side will do the work if you agree, and I would open a PR into `swc-tokens` only after you say so.

## Alternatives

| Alternative | Cost | Benefit |
| --- | --- | --- |
| Stay on the legacy package | Names and deprecations keep arriving through a flat format that loses information. The two sides keep drifting | Nothing changes for you |
| Take design-data's CSS output directly and drop the `swc-tokens` generator | Replaces `lookupToken()` and the generator. Larger change, and `postcss-token` depends on them | One fewer pipeline |
| Generate the deprecated names too, as kept aliases | The 64 used names keep working with no component change. Retired names stay in `tokens.css` longer | Smallest swap. Retiring them becomes a separate, later step |
| Move components off the deprecated names first | Component edits for the 64 used names, on the SWC side | `tokens.css` can drop the deprecated names |
| Wait until gen2 ships | None now | Less churn during gen2. The cost moves later, when more components depend on the legacy names |

I lean toward the loader behind a flag because it keeps the public surface the same. I have not tried the CSS-output option.

## Open questions

1. **Timing.** Is there a point in the gen2 schedule where this is cheap, or is "after gen2 ships" the right answer?
2. **Ownership.** Who owns `swc-tokens`, and who would review a loader change?
3. **`lookupToken()`.** Is its output contract stable? Does anything outside `postcss-token` call it?
4. **The deprecated names.** 64 of the 231 are used by components. Do you want design-data to emit those as kept aliases, or do you prefer to move the components to the replacement names and retire them? Can the unused ones be retired now?
5. **The nine value differences.** Is SWC's value or the dataset's value right for each one? Is 15.6.0 behind the dataset, as I guess? How do you want them settled: a change in the dataset, or an override in `custom/`?
6. **`custom/deleted.json`** and the renamed-token handling in `diff-versions.js`. Keep, replace or drop?
7. **Source.** Build step against the manifest, or a published package?

## How to try it

From the spike README (I read these steps; I did not run them for this RFC):

```sh
export DESIGN_DATA_CLI=<path to a design-data binary built from this branch>
node docs/spikes/swc-token-source/generate.mjs --out /tmp/gen.css
node docs/spikes/swc-token-source/compare.mjs <swc>/gen2/packages/swc/stylesheets/tokens.css /tmp/gen.css
```

The comparison script prints the equal, alias-only, notation-only and different counts. The render harness (`harness/run.sh`) builds a scratch copy of gen2 with each token source and renders badge and button in Chromium. Never build inside your SWC checkout; the README copies it first.

Feedback welcome here or on the spike branch.
