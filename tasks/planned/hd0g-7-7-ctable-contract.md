STATUS: ready
HOST: local
VARIANT: data
CONFLICT: none (new behaviors/table.json); bindings/web.json shared: serialize with C-list

Goal: behavior contract for table on the merged 2D grid runner, including column-header sort.
Bead: hd0g.7.7. Verified 2026-12-03: behaviors/table.json absent on origin/main; R-grid (hd0g.17.5, PR 2350) is merged.
In scope: behaviors/table.json, a `sort` intent on the column header plus a sortDirection facet mapped to aria-sort, web.json bindings if missing, vectors, changeset.
Out of scope: row selection extras, drag, virtualization, engine edits.
Constraints: data-only, no Cargo bump, no requires.cli change. If `sort` or sortDirection is a new registry intent/facet, add it in registry/*.json in this PR (one-line reason). Renders and sheets byte-identical; behavior test --all on base and head; mutation-check each vector.
Precedent: PR 2350 (grid traversal), 2362 (calendar grid contract), 2356 (skipAll); reports/memo-hd0g.7-scoping-2026-11-29.md (C-table, sort decided: intent + sortDirection facet).
Stop if: aria-sort cannot be expressed without a runner change: report and park.
