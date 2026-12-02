STATUS: ready
HOST: local
VARIANT: data
CONFLICT: G1 (action-button, button, close-button, tag, swatch and other fixtures touched), G2 (baselines that move)

Goal: part 1 of xd4v only: repoint the 57 SPEC-058 warnings whose target token has a replacedBy to the replacement uuid, one component per commit.
Bead: xd4v. Not in this slice: workflow-icon-size-* (own task workflow-icon-replacedby), recipe-side deprecated tokens (part 3).
In scope: packages/design-data/relationships/*.json for button (16), action-button (12), close-button (6), in-field-progress-circle, divider, link, in-line-alert, field-label, toast, tag, swatch; snapshots/baselines; changeset.
Out of scope: no-replacedBy records; thumbnail (qkj5.278 task); new SPEC rule.
Constraints: check each pair's value; if values differ, list it in the PR body and keep the repoint only if the bead's rule says so (identical or by-design); legacy output unchanged: moon run design-data:legacy-output, tokens:test, design-data:validate; SPEC-058 count drops by 57.
Precedent: qkj5.26 (badge white/black, identical values); PR 1503.
Stop if: more than a handful of pairs change values: split by component and stop after the first group.
