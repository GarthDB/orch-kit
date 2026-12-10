STATUS: ready after the radio error-state PR (mv5p.5) reports, so the author reuses its approach
HOST: macbook
VARIANT: data
CONFLICT: G1 field-label (relationships/field-label.json, visuals/field-label.json, fixtures/components/field-label/); G2 option-ties baseline

Goal: field-label draws its static colour; records e686bf3e (staticColor white, ref palette white) and 2c96c59c (staticColor black) get attribute content, and the recipe picks the default record unless staticColor is set (owner A10 b, 2026-12-09).
In scope: attribute the pair `content`; add staticColor pins to the label and necessity-indicator colour binding in visuals/field-label.json so the default (no static) record stays selected for the default look; remove staticColor from notVisual; goldens/baselines with one-line reasons; changeset.
Out of scope: other components; Design sign-off.
Constraints: VISIBLE render change only for staticColor white or black (label and asterisk colour); all other option/state combos byte-identical: quote the render-compare --changed summary, list the static diffs, show 0 others; SPEC-066 and option-ties baseline pass without a new tie; no engine change (stop and report if the pick still ties).
Evidence: React Spectrum S2 style-utils.ts fieldLabel(): color neutral-subdued default, disabled, isStaticColor -> transparent-overlay-1000 (one overlay token). Our records use palette white/black: keep them, list the difference in the PR body as a source-conflict gap. SWC gen 2 has no field-label static support (not verified further). Design not confirmed: list as such.
Precedent: PR 2523 (explicit pin tie-break), PR 2526 (link colour), mv5p.5 radio error-state PR, PR 2508.
Stop if: attributing still leaves 2 candidates after the pins; the token colours do not read as white and black.
