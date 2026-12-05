# qkj5.355: draw the cover image in standard-dialog and coach-mark
STATUS: ready
HOST: local (Figma token needed)
VARIANT: data
CONFLICT: G1 (only components standard-dialog, coach-mark)

Goal: when showImage is true, standard-dialog and coach-mark draw a cover image.
Bead: qkj5.355 (qkj5 epic). Verified on origin/main 2026-12-05: visuals/standard-dialog.json and visuals/coach-mark.json both list showImage in notVisual and have no cover-image part.
In scope: remove showImage from notVisual; add a cover-image part with presentWhen showImage in both visuals; relationships for its size and position (Figma 10034:55612 standard dialog "Show preview", 10097:80708 coach mark "Show cover image"); fixtures/components/<name>/ snapshots and baselines (one-line reason per baseline change); changeset.
Out of scope: other options, other components, image content beyond a placeholder box as Figma draws it.
Constraints: data-only; compare against Figma yourself (FIGMA_TOKEN in the MacBook repo .env); render-compare with showImage false must be byte-identical to base.
Precedent: PR 2101 (the dialog/coach-mark recipes this follows up); any merged recipe PR adding a presentWhen part.
Stop if: the engine cannot draw an image placeholder box (report; do not touch sdk/), or Figma and the anatomy disagree on the image position (report the conflict).
