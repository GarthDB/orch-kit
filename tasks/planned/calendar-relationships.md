# Calendar: add relationships for title, weekday and day styles, day size, row gap

STATUS: ready
HOST: local
VARIANT: data
CONFLICT: G1 (calendar fixtures only); G3 not touched (no shared records). Open PR 2286 edits sdk/core, no overlap.

Goal: let the calendar recipe bind relationships instead of 24 direct token selectors.
Bead: qkj5.338 (also: today-marker dot size and day block padding 4px from the #2116 review). Not in scope siblings: qkj5.337 and qkj5.342 are source conflicts, qkj5.341 is engine, qkj5.344/345 anatomy.
In scope: new records in packages/design-data/relationships/calendar.json: title font-size-300 bold, weekday font-size-100 bold, day font-size-100 regular plus line-height refs, day size (size-500, legacyKey size-500; component-height-100 and base-height-m are deprecated, do not use), day row gap spacing-75, month gap spacing-400 (container-owned per anatomy), today-marker dot size, day padding 4. Then replace the matching direct token selectors in visuals/calendar.json with relationship bindings; regenerate fixtures/components/calendar/; data MINOR changeset.
Out of scope: weekday/day column gap value (qkj5.337 conflict 8 vs 4: keep whatever the recipe draws today); line-through; prev/next buttons.
Constraints: calendar renders must stay byte-identical unless the diff is explained per token; relationships must not point at deprecated tokens (SPEC-058); validate with moon run design-data:validate.
Precedent: PR 2116 (calendar recipe, where the selectors were added); PR 1503 (size-token taxonomy, size-* tokens); xd4v for the SPEC-058 rule.
Stop if: a needed token does not exist non-deprecated (report which; do not add tokens); a bound relationship changes any pixel.
