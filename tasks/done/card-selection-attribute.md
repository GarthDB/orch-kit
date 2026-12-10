STATUS: ready (small data slice, P4; any host)
HOST: macbook
VARIANT: data
CONFLICT: G1 card, drop-zone

Goal: the 4 unattributed colour records stop giving SPEC-128 warnings (bead mv5p.8; part of mv5p.3).
Evidence (memo ~/orch-kit/reports/memo-mv5p-debt-2026-12-09.md, item 1): card[3] and card[4] (card selection) alias a deprecated token rgba(0,0,0,0.56), replaced by transparent-static-black-750; no recipe binds them. card[5] (opacity 0.95) and drop-zone[47] (opacity 0.1) are opacity records.
In scope: set attribute background on card[3] and card[4]; move object -> scope.attribute background on card[5] and drop-zone[47] but DO NOT change their values (Design decision open: Nate proposed folding alpha into the colour, 2026-11-19). Do not delete anything (legacy keys are published token names). Optionally repoint 3/4 to transparent-static-black-750 ONLY if the value is identical in light and dark; otherwise list it as a question.
Out of scope: the opacity values; recipes.
Constraints: no render change (no recipe binds them: render-compare card and drop-zone full, 0 diffs); SPEC-128 warnings for these 4 drop; baselines with reasons; changeset.
Stop if: attributing makes a recipe pick change.
