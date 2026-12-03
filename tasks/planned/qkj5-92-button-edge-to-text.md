STATUS: ready
HOST: local
VARIANT: quick-fix
CONFLICT: G1 (button fixtures only)

Goal: bind button end padding to component-pill-edge-to-text-* when a label is shown, so the spec sheet marker and label say edge-to-text instead of edge-to-visual.
Bead: qkj5.92. Verified 2026-12-03: visuals/button.json has no edge-to-text binding on origin/main.
In scope: packages/design-data/visuals/button.json (paddingInlineEnd, label shown; isLabelHidden keeps edge-to-visual-only), button snapshots/baselines, changeset.
Out of scope: action-button (qkj5.91), min-width (qkj5.111), tokens.
Constraints: values must not change: both families reference base-padding-horizontal-{small..extra-large}; render-compare button must show zero pixel diff (a diff means stop). No sdk/ change.
Precedent: PR 1673 (button vertical contexts derived), qkj5.91 for the same pattern on action-button.
Stop if: any render differs or a sheet change other than the marker label appears: report, change nothing.
