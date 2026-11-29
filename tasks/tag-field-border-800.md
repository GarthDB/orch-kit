# tag-field: focus-not-hover border is gray-800

Goal: tag-field focus (not hover) border draws gray-800, like the other text-like fields.
Bead: qkj5.246 (bd show qkj5.246 and qkj5.409: notes carry the decision)
Decision (Garth A877 (a), 2026-11-28): gray-800 (text-field, number-field, text-area, date-picker use 800 in Figma; SWC gen2 and tokens agree; Matt Davey S2 QA Apr 2025: an earlier 900 was a spec error). The Figma tag-field and RSP Field.tsx show gray-900: a needs-design source-conflict bead already exists; do not wait for it.
In scope: packages/design-data/relationships/tag-field.json: repoint the border color records for the focus not-hover states to the gray-800 token (same method as PR 1949); visuals/tag-field.json only if the recipe pins it; add per-component golden cases (components/tag-field/golden-cases.json) for focus not-hover if none exist.
Out of scope: any sdk/ change, other components, the 15 'Background and border' colour records (5m92.22.3), the SPEC-054 warnings in tag-field (qkj5.55: a separate slice that will follow this one: same file).
Constraints: only tag-field focus-not-hover border renders change; every other render byte-identical (render-compare tag-field full matrix + --changed --sample 10); the gray-800 token must be live (no lifecycle.deprecatedIn); validate and legacy output unchanged; mutation: revert one record and show a render changes.
Precedent: #1949 (tag-field border states), #2280 (relationship repoint with render-compare).
Stop if: the focus not-hover records cannot be told apart from hover/focus-hover in the data.
