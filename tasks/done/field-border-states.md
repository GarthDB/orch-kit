STATUS: ready (after radio, field-label, placeholder and static-alpha slices; shares field baselines)
HOST: macbook
VARIANT: data
CONFLICT: G1 text-field (relationships/text-field.json, visuals/text-field.json, fixtures/components/text-field/); G2 baselines

Goal: text-field's 'Background and border' records carry state, so default, hover, focus and focus-hover borders are readable from the data (qkj5.244; Figma check 2026-12-09 resolved the source conflict).
In scope: pin state on the grays: default gray-300, hover gray-400, keyboard-focus gray-800, focus+hover gray-900, background gray-25 (all states); disabled stays the isDisabled record (disabled-border-color). Split background and border by attribute if the codemod does so for the other family members. Bind the visual recipe so the border follows state. Compare with number-field, search-field and combo-box Border records (already state-keyed: copy their pin shape). Invalid: check whether text-field has invalid records (negative-border-color-default/hover/focus/focus-hover in Figma and SWC); add pins only if records exist, otherwise list as a gap.
Out of scope: tag-field (Design question open: its focus-not-hover border is gray-900 in Figma and it has no error state), React Spectrum's differing mapping.
Evidence: ~/orch-kit/reports/memo-figma-field-border-2026-12-09.md (Figma = SWC gen 2; RS differs).
Constraints: render-compare --changed: renders should change only where the recipe now follows state; list every diff, show 0 unexplained; SPEC-066 and option-ties baseline pass; baselines with reasons; changeset. Design not confirmed for text-field beyond the Figma POC.
Stop if: state pins make 2 candidates tie again.
