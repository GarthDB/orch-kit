STATUS: planned (after hd0g-phase7-2)
Goal: migrate pilot (press pattern). Move `intents` into the contract and delete the `accessibility` block for button, action-button and clear-button.
Bead: hd0g.8 child "Phase 7 M-press".
In scope: packages/design-data/behaviors/{button,action-button,clear-button}.json (intents); delete `accessibility` from components/{same}.json; take them off the E2 ratchet list; regenerate tools/design-data-skill/skills/design-data/references (moon.yml:46-76); changeset (design-data).
Out of scope: schema changes; other components; SPEC severity.
Constraints: spec-sheet and render-compare `--changed` byte-identical (quote the summary); SPEC-118 to 124 zero for the three; no requires.cli change.
Precedent: phase 2 press PRs (hd0g.2.2, #2153).
Stop if: any sheet row changes, or the skill regen touches unrelated components.
