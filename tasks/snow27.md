Goal: every option pinned in relationships/{action-bar,tag-field}.json is declared in components/<c>.json, so the identity gate (2501) and SPEC option checks see a declared option.
Bead: spectrum-design-data-5m92.22.27 (action-bar isSelected); tag-field isError half of 5m92.22.3 (A120 a).
In scope: components/action-bar.json add boolean isSelected (default false); components/tag-field.json add boolean isError, same shape as components/text-field.json:119; regenerate docs/site/public/schemas and design-data-skill references copies if they are generated; changeset.
Out of scope: tag-field scaleIndex-to-state Design confirmation (rest of .3), any record edits, recipes/presentWhen visuals.
Constraints: legacy output byte-identical; render-compare --changed summary quoted; validate warnings not higher.
Precedent: text-field isError (components/text-field.json:119); A2 2026-12-04, A120 a 2026-11-19.
Stop if: declaring the option changes render output (default must be false), or 2501 already requires a different fix.
