STATUS: ready
HOST: local
VARIANT: data
CONFLICT: G1 (button, action-button, close-button, others); start AFTER action-button-focus-bg merges (same relationships/action-button.json); G3 not touched
# SPEC-058: repoint relationships off deprecated tokens (decision D1, mechanical part)

Goal: the 57 SPEC-058 warnings whose target has replacedBy move to the replacement uuid, and workflow-icon-size-75/100/200/300 get lifecycle.replacedBy.
Bead: xd4v (decision D1 recorded 2026-11-10, owner accepted)
In scope: (1) set lifecycle.replacedBy on workflow-icon-size-75/100/200/300 -> workflow-icon-small/medium/large/extra-large (t-shirt position); M/L/XL values change 20/22/26 -> 18/20/22 by design (Nate Baldwin confirmed, #spectrum-implementations 2026-11-05). (2) repoint the replacedBy-backed relationship $refs (button, action-button, close-button, in-field-progress-circle, divider, link, in-line-alert, field-label, toast, tag, swatch); check each value change against render snapshots; regenerate with moon run design-data:legacy-output; tokens:test and design-data:validate; changeset.
Out of scope: checkmark/dash/chevron/cross/asterisk/link-out size tokens (no new component tokens), the Layer 2 rule for recipes (SPEC-058 extension), any sdk/ change, requires.cli.
Constraints: split into one PR per ~3 components if render diffs are large; every changed render explained in the PR body as the intended 20/22/26 -> 18/20/22 change; baseline changes (G2) need a one-line reason.
Precedent: #1503 (size token taxonomy), #1827 (relationship pinning), #2202.
Stop if: a repoint changes a render beyond the icon-size ramp, or a replacement does not exist.
