STATUS: ready
HOST: local
VARIANT: data
CONFLICT: none (new behaviors/*.json); bindings/web.json is a shared registry file: merge one at a time with the C-table draft

Goal: behavior contracts for list-view and tree-view (and side-navigation nesting if it fits), on the R-tree hierarchical traversal runner.
Bead: hd0g.7.6 (parent hd0g.7). Verified 2026-12-03: behaviors/list-view.json and tree-view.json do not exist on origin/main.
In scope: packages/design-data/behaviors/list-view.json, tree-view.json (hierarchy: expand/collapse, navigate-parent/child per R-tree), role bindings in behaviors/bindings/web.json only if missing, vectors, exemption ratchet update, changeset.
Out of scope: table (hd0g.7.7), typeahead, drag, engine edits (stop and report if the runner cannot do it).
Constraints: data-only, no Cargo bump, never touch requires.cli. Decided: list-view role is grid always (listbox without row actions is NOT used). Renders and spec sheets byte-identical; `design-data behavior test --all` on base and head; mutation-check every new vector; one PR.
Precedent: PR 2324 (R-tree hierarchy), 2350 (grid), 2362 (calendar contract), 2353 (popover contracts). Read reports/memo-hd0g.7-scoping-2026-11-29.md (C-list).
Stop if: a needed intent or facet is missing from registry/facets.json or the runner: report it, do not invent engine behavior.
