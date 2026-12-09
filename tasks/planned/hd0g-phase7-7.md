STATUS: planned (after hd0g-phase7-6; Q5)
Goal: C2. Drop the remaining compatibility readers of `accessibility`.
Bead: hd0g.8.
In scope: packages/design-data/scripts/validate-behaviors.js:197-212; sdk/plugins/shadcn/src/lib.rs:279 and examples/action-button.registry-item.sample.json; docs/hub-prototype/behavior-map.mjs:218, specs/behavior-view.js:195 and its tests; registry/intents.json `usedAs` wording plus the regenerated sdk/core/src/registry_data.rs; rename AccessibilityView (behavior.rs:2158-2236) to a contract summary; sdk/core/src/schema.rs:141 comment; platforms/ios/extensions/components/*-ios.json blocks per Q5; tools/s2-implementation-metadata/verify.mjs:370; .github/scripts/fixtures/component-formatting-*.json; demo assets, optional.
Out of scope: documentBlocks type `accessibility` (document-block.schema.json:11), guideline tags, and the spec-sheet section id.
Constraints: spec sheets byte-identical; one PR, or split into SDK and JS if it is over about 400 lines.
Precedent: hd0g-phase7-6.
Stop if: a platform manifest schema needs the field (Q5 is unanswered).
