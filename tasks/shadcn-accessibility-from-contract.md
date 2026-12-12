# shadcn plugin: meta.accessibility from the behavior contract
STATUS: ready (start when the credit decision A24 allows)
HOST: grenda
VARIANT: sdk
CONFLICT: G4 sdk/plugins/shadcn/src/lib.rs only. The spec-sheet plugin (sections.rs) is NOT touched; it already has accessibility_from (PR 2554): reuse that logic or a shared helper, do not copy-paste.

Goal: a component with no `accessibility` block still gets meta.accessibility in its generated shadcn registry item, derived from its behavior contract, with the same shape consumers get today.
Bead: spectrum-design-data-hd0g.8.10 (parent hd0g.8). Bead not on this host.
Verified: sdk/plugins/shadcn/src/lib.rs:279 copies `accessibility` from the component record; PR 2557 (open, APPROVE) deletes the blocks of button, action-button, clear-button, so their registry items lose meta.accessibility (fixture sdk/plugins/shadcn/examples/action-button.registry-item.sample.json drops 18 lines on that branch).
In scope: when the component record has no accessibility block, build meta.accessibility from the contract (role, focusable, keyboard intents, WCAG, intents) in the existing shape; keep reading the block when present; tests: a block-backed component and a block-less contracted component produce IDENTICAL meta.accessibility for the same content (use button as the pair: block on origin/main vs the 2557 state, or a synthetic fixture); mutation check; changeset.
Out of scope: the spec-sheet plugin, deleting any block, schema changes.
Constraints: CLI-visible if the plugin ships in the CLI: follow the CLI version section of orchestrated-work.md (main untagged-ahead: no bump). requires.cli untouched. Reproduce the existing shadcn example outputs byte-identically for every block-backed component (diff before/after across all examples).
Precedent: PR 2554 (accessibility_from fallback in spec-sheet sections.rs).
Stop if: the contract cannot express a field the block carries (list it, do not invent).
