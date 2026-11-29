STATUS: ready
HOST: local
VARIANT: data
CONFLICT: G1 (standard-dialog and coach-mark fixtures)
# standard-dialog and coach-mark: draw the cover image when showImage is true

Goal: both recipes draw a cover-image part when showImage is true. Confirmed on origin/main: visuals/standard-dialog.json and coach-mark.json list showImage in notVisual and have no cover-image part.
Bead: qkj5.355
In scope: add a cover-image part with presentWhen showImage to visuals/standard-dialog.json (Figma 10034:55612 "Show preview") and visuals/coach-mark.json (Figma 10097:80708 "Show cover image"); drop showImage from notVisual; add anatomy parts and size/position relationships only if the anatomy lacks them (reuse existing image or thumbnail precedent); regenerate fixtures; changeset.
Out of scope: actions, other options, any sdk/ change, requires.cli, Cargo bump.
Constraints: showImage false/default renders byte-identical (render-compare, all components sampled plus both dialogs full); showImage true compared to Figma with the token on this host; image placeholder per how other recipes draw images.
Precedent: #2101 (standard-dialog and coach-mark recipes, this is its follow-up); #2271 (recipe plus fixtures for new parts); #2277 once merged (nested content).
Stop if: the engine cannot draw an image placeholder part; report which primitive is missing.
Do NOT edit sdk/core/tests/visual_goldens.rs (frozen until fixture split PR 3 #2274 merges): list the golden cases you would add and put per-component fixtures only.
