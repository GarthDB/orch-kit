STATUS: ready
HOST: local
VARIANT: data
CONFLICT: none (behaviors/breadcrumbs.json only)

Goal: Escape inside the composed menu closes only the menu; breadcrumbs isOpen stays true today.
Bead: hd0g.46 (parent hd0g). Verified 2026-12-09: behaviors/breadcrumbs.json on origin/main has only `activate` and `dismiss` transitions, no `menu.dismiss`.
In scope: add an `on: menu.dismiss` transition to packages/design-data/behaviors/breadcrumbs.json that matches the coach-mark one (guard open=true; check how coach-mark.json lines 77-115 split dismiss vs menu.dismiss and whether a composes.when is needed); vectors for both cases; changeset.
Out of scope: engine, spec-sheet generator (hd0g.41), other contracts.
Constraints: data-only, no Cargo bump, never touch requires.cli. Renders and spec sheets byte-identical (regenerate and diff the breadcrumbs sheet, report any change); `design-data behavior test --all` base vs head; mutation-check each new vector.
Precedent: PR 2518 (coach-mark menu.dismiss, e0b03e613), PR 2353 (popover contracts).
Stop if: the runner cannot express it (see hd0g.42): report, do not edit the engine.
