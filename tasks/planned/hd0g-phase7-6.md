STATUS: planned (after every migrate PR and PR 2519; zero blocks on main)
Goal: C1, the contract. Remove `accessibility` from the component schema and make the behavior rules errors.
Bead: hd0g.8.
In scope: component.schema.json:106-108 and the state announce, communicates and blocksInteraction fields (:502-512); delete schemas/accessibility.schema.json and packages/component-schemas/test/schema-validation.test.js:61; delete spec030.rs and spec031.rs, their rules.yaml entries (:266, :278) and the conformance valid/invalid SPEC-030 and SPEC-031 fixtures (ids retired, not reused); spec123.rs drops the has_role branch (:36, :54-57); SPEC-118, 119, 120, 122, 123, 124 and 126 change to `severity: error` in rules.yaml; spec/behavior-contract.md "Expand, migrate, contract" becomes past tense; spec/accessibility.md points at the contract spec; changesets (design-data-spec major, per Q10).
Out of scope: the JS, hub, shadcn and iOS readers (hd0g-phase7-7); raising requires.cli (release step, p6ga.27).
Constraints: measure the per-component baseline with the main-branch CLI (`moon run sdk:...`), not the installed 0.63.16; zero diagnostics before each flip; renders and sheets byte-identical.
Precedent: earlier warning-to-error flips in rules.yaml (git log -S "severity: error" rules.yaml).
Stop if: any component still has a block, or any SPEC-118 to 126 diagnostic is above zero.
