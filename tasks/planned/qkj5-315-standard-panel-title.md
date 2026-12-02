STATUS: ready
HOST: local
VARIANT: data
CONFLICT: G1 (standard-panel fixtures only), G2 (standard-panel baselines.json if it moves)

Goal: fix the dangling standard-panel-title-font-size relationship (its $ref 0babc342-b506-495d-aaf1-20fe9e571e1b is a relationship uuid, not a token) so the title size resolves, and check the recipe binding (font-size-200 = 14 vs Figma 16).
Bead: qkj5.315. Verified on origin/main 2026-12-02: relationships/standard-panel.json line ~140 still has that $ref and legacyKey.
In scope: relationships/standard-panel.json (title font-size record; add fills, paddings, gap, radius, title color/weight, widths only if Figma shows them: Figma token in repo .env), visuals/standard-panel.json binding, standard-panel snapshots/baselines, changeset.
Out of scope: other panels (bar-panel qkj5.314); engine change.
Constraints: data-only; legacy tokens output unchanged (moon run design-data:legacy-output, tokens:test); render-compare standard-panel before/after with the expected diff listed in the PR body.
Precedent: PR 2069 and reports in orch review-2069.md (author's own findings); the typography relationship method in calendar-type-size-relationships task.
Stop if: Figma 16 vs legacy 14 is a source conflict you cannot settle from data: report both, change nothing.
