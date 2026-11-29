# Review PR 2280: action-button keyboard-focus background is gray-200

Goal: review PR 2280 (bead qkj5.158.5), branch fix/action-button-focus-bg. Author report: ~/orch-kit/reports/action-button-focus-bg-author-r1.md.
Bead: qkj5.158.5
In scope: relationships/action-button.json (three keyboard-focus Background records light/dark/wireframe repointed to gray-200 uuids 8de4888d, 0a676e7a, eaad36fe, now covering isQuiet [false,true]); visuals/action-button.json (quiet focusVisible fill clause added); changeset. Data-only.
Out of scope: selected, emphasized+selected, static colors, other components, any sdk/ change.
Focus: (1) Figma Web POC (FIGMA_TOKEN in the repo .env) and SWC action-button.css:79-85 / RSP agree gray-200 on keyboard focus, for default, emphasized, quiet, hover+focus, down+focus; differences are gap proposals; (2) the 175 diffs in render-compare: all unselected non-static keyboard-focus only (independently re-run --components action-button, then run render-compare --changed --sample 10 for every other component: byte-identical); (3) the spec-sheet: author reports 1 row lost/1 gained and 16 blocks whose scenes differ that were not inspected: inspect them and explain each; (4) the new quiet focusVisible clause: is it needed (does the relationship change alone leave quiet focus transparent?) and correct vs Figma; (5) no deprecated token uuid used; (6) validate and legacy output unchanged; mutation check: revert one of the three records and show a render changes.
Required checks: pr-gate on final head vs CI; CI green (Render compare red by design for the intended diffs is acceptable: state which diffs).
Stop if: any non-action-button component or non-keyboard-focus state changes.
