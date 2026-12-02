STATUS: ready
HOST: local
VARIANT: data
CONFLICT: G1 (thumbnail fixtures only), G2 (thumbnail baselines.json if it moves)

Goal: repoint the 4 active thumbnail size records (sizes 600, 800) that resolve to deprecated tokens to their replacements, or record why none exists.
Bead: qkj5.278 (part of the xd4v deprecated-target sweep). Verified on origin/main 2026-12-02: packages/design-data/relationships/thumbnail.json has 4 records with scope.options.size 600/800.
In scope: that file; thumbnail snapshots/baselines if renders move (each baseline change gets a one-line reason in the PR body); a changeset.
Out of scope: other components' deprecated targets (xd4v); recipe edits.
Constraints: data-only; check each replacement value against the old (SPEC-058 says values may differ); keep deprecated tokens untouched; run design-data:validate, tokens:test and render-compare for thumbnail.
Precedent: workflow-icon-replacedby task and PR 1503 (size tokens) for the replacedBy method; badge white/black repoint (qkj5.26) as the closed example.
Stop if: no replacement exists for a size; ask via report, do not invent a token.
