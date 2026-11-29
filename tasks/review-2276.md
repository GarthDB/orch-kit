# Review PR 2276: spec-sheet reads scope.between

Goal: review adobe/spectrum-design-data PR 2276 (bead p6ga.21.24.11), branch fix/spec-sheet-scope-between. Author report: ~/orch-kit/reports/spec-sheet-between-author-r1.md.
Bead: p6ga.21.24.11
In scope: sdk/plugins/spec-sheet/src/lib.rs now reads scope.between.from/to as row conditions; test in sdk/cli/tests/cli_spec_sheet.rs; changeset.
Out of scope: readable endpoints label (p6ga.21.24.10); migration commit 945431db5 (separate PR).
Focus: correctness of the condition reading (only from/to); stack-item sheet change (rows lost 2, gained 3, 2 block scenes gain from/to) is the intended bug fix; run spec-sheet --all before and after on main data and report every component whose sheet changes; mutation check of the new test; wasm size unaffected; pr-gate on the final head; changeset lint.
Required checks: pr-gate table on final head vs CI; list of changed sheets.
Stop if: any component other than stack-item changes unexpectedly.
