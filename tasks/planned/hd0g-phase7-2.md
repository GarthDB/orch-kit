STATUS: planned (after hd0g-phase7-1; Q2, Q4)
Goal: E2. The spec-sheet Accessibility section can be built from the contract alone, and the result is identical to today's for each of the 58 contracted components with a block.
Bead: hd0g.8 child "Phase 7 E2: sheet from contract".
In scope: sections.rs:339-463: derive keyboard intents from collection.item.parts and traversal, `roving` maps to Focusable true (Q2), and a component role for multi-role contracts (tag: listitem); replace the PART_ROLES accordion shortcut; a test that renders each component's section with the block stripped and asserts equality with the block-backed one (the ratchet list, shrinking only); render-compare: drop "accessibility" from NEUTRAL_SECTIONS (render-compare.mjs:951) if Q4 (a).
Out of scope: data edits, except where a contract lacks a fact the block has (color-area and color-wheel `slider` role): list those for the migrate PRs; do not fix them here.
Constraints: byte-identical sheets (quote the render-compare summary); keep logic in the spec-sheet plugin rather than behavior.rs where possible (wasm budget).
Precedent: sections.rs:780-796 test comparing view and block; hd0g.17.8 (Keyboard table reads item-role bindings).
Stop if: a component cannot be made identical without a meaning choice: record a needs-decision bead and leave it on the ratchet list.
