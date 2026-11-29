# scope.between migration of two live relationship records

Goal: land the two-record scope.between migration that exists as commit 945431db5 on local branch feat/relationship-scope-between-live (repo ~/repos/spectrum-design-data). The spec-sheet fix (#2276) is merged, so sheets now read scope.between.
Bead: p6ga.21.24
In scope: cherry-pick 945431db5 onto a fresh branch off origin/main; only live records migrate (deprecated archive stays, A816); regenerate anything it requires; changeset (data patch/minor as the bead says).
Out of scope: readable endpoints label (p6ga.21.24.10); any sdk/ change; Cargo bump; requires.cli.
Constraints: spec-sheet --all before/after on main vs branch must show NO row changes for the migrated records (identical sheets); render-compare for the touched components byte-identical. If sheets differ, STOP and report.
Precedent: #2276 report ~/orch-kit/reports/spec-sheet-between-author-r1.md
Stop if: the cherry-pick conflicts beyond trivial or a deprecated record would change.
