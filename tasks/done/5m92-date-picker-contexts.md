# 5m92 date-picker-contexts: harmonise 4 colliding context labels
STATUS: ready
HOST: macbook
VARIANT: data
CONFLICT: G1 date-picker

Goal: date-picker goes from L1 to L2 (0 colliding identities).
Bead: propose bead: "date-picker: harmonise 4 colliding context labels (L1 to L2)" (parent 5m92.6).
In scope: relationships/date-picker.json, part field. Background vs "Background and border" (e90312a0 and 5 more); Border vs "Background and border" (6169d2f2 and 16 more); Rounding vs "Corner rounding" (f5ec2f42 and 4 more); "Spacing (start/end edge to value)" vs "Spacing (start edge to value)" (c8242791 and 7 more). Use the context SPEC-134 derives from contextRole and between. Raise the baseline.
Out of scope: recipe changes, other date-picker beads (qkj5.43x).
Constraints: no render or sheet value change; SPEC-134 must not rise.
Precedent: #2018 (date-picker level 2), #2466 (SPEC-134).
Stop if: a collision is a real value conflict (different tokens for the same pins), not only a label.
