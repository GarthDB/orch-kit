STATUS: ready
HOST: local
VARIANT: data
CONFLICT: G1 (calendar fixtures). Do not run with qkj5.338 or qkj5.344/.345 (same relationships/calendar.json): they wait for this PR.
# calendar: title and weekday text get their own content-color relationships

Goal: a request-level isSelected must not turn the month title and weekday letters white. Today the recipe binds the content-color relationship of part `day`, which pins isSelected:true.
Bead: qkj5.347
In scope: add content-color relationships for part `title` and `weekday-label` in packages/design-data/relationships/calendar.json (colors per Figma .Calendar popover and RSP Calendar: title and weekday use the default content color, not selected), point the title/weekday text parts in visuals/calendar.json at them, regenerate calendar fixtures (fixtures/components/calendar/), changeset.
Out of scope: size/type-style/gap relationships (qkj5.338), prev/next buttons (qkj5.344), anatomy changes (qkj5.345), line-through (qkj5.341), the 8 vs 4 gap conflict (qkj5.337), any sdk/ change, requires.cli.
Constraints: render calendar with and without isSelected before/after: only title and weekday color changes when isSelected is set, default render byte-identical; single-calendar, double-calendar, triple-calendar and date-picker render-compare identical unless they pass isSelected (list any change). Check colors against Figma (FIGMA_TOKEN is on this host).
Precedent: #2116 (calendar recipe), #2101 (recipe fixtures), #1704 method for relationship repoints.
Stop if: no suitable content-color token exists (report the gap, do not invent a token).
Do NOT edit sdk/core/tests/visual_goldens.rs (frozen until fixture split PR 3 #2274 merges): list the golden cases you would add and put per-component fixtures only.
