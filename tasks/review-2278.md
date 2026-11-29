# Review PR 2278: move two live relationship records to scope.between

Goal: review PR 2278 (bead p6ga.21.24), branch feat/relationship-scope-between-migration. Data-only.
Bead: p6ga.21.24
In scope: color-loupe bottom to color-handle and stack-item item to item records move from scope.options to scope.between; deprecated records untouched; changeset.
Focus: only live records changed (check lifecycle.deprecatedIn on every edited record); spec-sheet --all on main vs head shows no row changes (spec-sheet reads scope.between since #2276); render-compare color-loupe and stack-item byte-identical; validate; legacy output unchanged; changeset lint.
Required checks: CI green on final head.
Stop if: a deprecated record changed or any sheet differs.
