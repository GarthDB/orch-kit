STATUS: ready
HOST: local
VARIANT: data
CONFLICT: none (icons/ui.json; calendar recipe switch waits for PR 2448 to merge)

Goal: add chevron-left and chevron-right to the ui icon set so calendar previous/next can draw them.
Bead: qkj5.488. Verified 2026-12-06: origin/main icons/ui.json has only `chevron`.
In scope: packages/design-data/icons/ui.json (+ any registry or fixture the icon catalog test requires); changeset. Decision (orchestrator): add icons, not a rotation feature. Then, only if PR 2448 and 2449 have merged, switch the calendar previous/next parts to them (literal icon in nested with, 2449).
Out of scope: other icons, engine changes, rotation.
Constraints: copy path data and licence/provenance the way existing ui icons were imported (check git log of ui.json); 20 px drawn glyphs must look right (render and compare with Figma, FIGMA_TOKEN is on this host); data-only PR, no sdk/ change, no Cargo bump, never touch requires.cli.
Precedent: PR 2277 (calendar icon added to icons/workflow.json); PR 2448 (calendar nav parts).
Stop if: icon provenance or licence is unclear, or the catalog needs an engine change: report.
