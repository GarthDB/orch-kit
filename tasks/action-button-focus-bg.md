STATUS: ready
HOST: local
VARIANT: data
CONFLICT: G1 (action-button fixtures only); G2 only if a baseline changes (one-line reason in PR body)
# action-button: keyboard-focus background is gray-200, combined states do not fall back to default

Goal: unselected, non-static action-button with state keyboard-focus (and down+focus, hover+focus) must draw the gray-200 background like SWC action-button.css:79-85 and RSP, not the default gray-100.
Bead: qkj5.158.5 (its engine blocker qkj5.158.2 is closed, #1709)
In scope: repoint the keyboard-focus Background (and matching content) relationships in packages/design-data/relationships/action-button.json for isSelected:false, isEmphasized:[false,true], isQuiet false/true, no staticColor (on origin/main refs 64e2dbc2/abd011c4/3605974e equal the default refs, so the bug is still there); regenerate action-button snapshots/baselines; changeset.
Out of scope: selected, emphasized+selected, static colors, other components, any sdk/ change, Cargo bump, requires.cli.
Constraints: verify with `render action-button --state down --state keyboard-focus` and hover+focus before/after; render-compare on action-button changes ONLY those states, every other component byte-identical. Use the gray-200 token by uuid from tokens/color-aliases.tokens.json, check the legacy output is unaffected.
Precedent: #1704 (same fix for Button), #2202 (action-button level-3 relationships), #1827 (option pinning in these records).
Stop if: the fix needs an engine change, or other states change in render-compare.
Do NOT edit sdk/core/tests/visual_goldens.rs (frozen until fixture split PR 3 #2274 merges): list the golden cases you would add and put per-component fixtures only.
