STATUS: ready
HOST: macbook
VARIANT: data
CONFLICT: G1 radio-button (relationships/radio-button.json, visuals/radio-button.json, fixtures/components/radio-button/); G2 option-ties baseline

Goal: radio-button draws its error state; records eaf9d821 and 6958ba2b are attributed and the recipe selects on isError (owner A9 b).
Bead: see bd (child of mv5p). Decision: A9 b, 2026-12-09.
In scope: read the two records' $ref tokens (red-900/1000 family) and decide border vs background from the token names and Figma/S2 usage (do not trust the PR 2508 guess); set scope.attribute; add an isError arm to the control stroke/fill in visuals/radio-button.json; remove isError from notVisual; update goldens/baselines with a one-line reason each; changeset.
Out of scope: other components; Design look sign-off (not available: list as not verified).
Constraints: this is a VISIBLE render change (error radio control) for isError true only: all other option/state combos byte-identical (render-compare --changed summary; quote the isError diffs and show 0 others); SPEC-066 and option-ties baseline must pass without a new tie; no engine change (stop and report if needed).
Precedent: PR 2508 note (why unattributed), PR 2523 (explicit pin tie-break), #2459.
Stop if: attributing still gives 2 candidates after the isError arm; the token colours do not look like an error colour.

Source evidence (orchestrator, 2026-12-09): React Spectrum S2 packages/@react-spectrum/s2/src/RadioGroup.tsx, `circle` style: borderColor is gray-800 by default, accent-900 when selected+emphasized, `isInvalid` -> baseColor('negative') (forcedColors: Mark), `isDisabled` -> gray-400; conditions are ordered so isInvalid wins over isSelected. So the error look is the control's BORDER colour turning negative (border attribute; when selected the thick border is the visible fill). The RadioGroup also shows an error HelpText with an icon (group level, not part of the Radio). SWC 2nd-gen radio source not found at the path I tried: not verified. Check the two records' tokens against baseColor('negative') (red-900 light / red-1000 dark expected).

SWC gen 2 evidence (~/Spectrum/spectrum-web-components/gen2/packages/swc/components/radio-group, checked 2026-12-09): invalid is group-level (field-status="invalid": error text + alert icon); radio.css has NO invalid/negative border rule. React Spectrum S2 turns the control border negative. Owner decision (Garth, 2026-12-09): go with the RED BORDER (React Spectrum) and bring it to Design; list "Design not confirmed; SWC gen 2 does not draw it" in the PR body as a source conflict, not a blocker.
