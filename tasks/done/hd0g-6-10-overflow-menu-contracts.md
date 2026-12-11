STATUS: ready
HOST: local
VARIANT: data
CONFLICT: behaviors/{button-group,action-group,breadcrumbs,coach-mark}.json only; bindings/web.json shared (PR 2475 open nearby: rebase after it merges)

Goal: contracts for menus inside other components: button-group and action-group overflow, breadcrumbs truncated-menu, coach-mark menu.
Bead: hd0g.6.10 (parent hd0g.6). C-menu (hd0g.6.7, PR 2447) is merged. All four contract files exist today without an overflow menu part (verified on origin/main 2026-12-07).
In scope: add the overflow menu part, its trigger and open/close transitions in those four files, vectors, changeset. Read reports/memo-hd0g.6-overlays-scoping-2026-12-01.md.
Out of scope: engine edits; hd0g.6.13 (a plain action menu raises no event: pin that limit with a vector, as PR 2447 did); typeahead.
Constraints: data-only, no Cargo bump, no requires.cli change. Renders and sheets byte-identical. behavior test --all on base and head; mutation-check each vector. One PR per pattern (2-3 components): split into two PRs if the diff grows.
Precedent: PR 2447 (menu), 2451 (picker, combo-box), 2353 (popover, contextual-help, coach-mark), 2397.
Stop if: an overflow trigger cannot be expressed without a runner change: report and park.
