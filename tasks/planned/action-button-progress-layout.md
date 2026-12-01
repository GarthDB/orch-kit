STATUS: ready
HOST: local
VARIANT: data
CONFLICT: G1 (action-button fixtures only), G2 (action-button baselines.json if it moves)

Goal: add layout relationships for the action-button progress circle (size, top/bottom edge to circle, start/end edge to circle), or prove centering is recipe behavior and close the bead with that evidence.
Bead: qkj5.80 (bd show qkj5.80 on the MacBook). Verified on origin/main 2026-12-01: relationships/action-button.json has only color contexts "Progress track" and "Progress" for part progress.
In scope: packages/design-data/relationships/action-button.json; the Figma Layout frames 46648:7436, 46648:7450, 46648:7467 (file eoZHKJH9a3LJkHYCGt60Vb, FIGMA_TOKEN in repo .env); bind the recipe (visuals/action-button.json) only if a value now comes from a relationship.
Out of scope: other action-button beads (qkj5.82-qkj5.95), static-color or state scope.options (hzje.30), sdk/.
Constraints: data-only PR; no new tokens unless Figma shows a token with no match, then list it and stop. Renders byte-identical for every state without isPending. Baseline change needs a one-line reason in the PR body. Figma numbers go in the PR body.
Precedent: look at the merged per-component relationship slices for checkbox (qkj5.139) and calendar (qkj5.338); copy their method for the sheet Layout page check.
Stop if: Figma block count (15 vs 12) cannot be matched by data alone, or an engine change is needed.
