Goal: add one bullet to .ai/rules/orchestrated-work.md under "Author: render changes", next to the existing base-cli.sh prune bullet, with this text (adjust only wording to fit the surrounding style, keep the facts): "render-compare builds and runs the optimized render-compare profile by default (RC_PROFILE=dev opts out; pass --pr-cli when CARGO_TARGET_DIR is not sdk/target). Keep the BASE CLI cache between trials on one base and prune only when the series ends. During trials run targeted Rust tests; run the full moon run sdk:test and pr-gate once before the PR and after merging main." Then run pnpm ai:sync (never edit generated copies by hand) and commit the generated copies it produces.
Bead: spectrum-design-data-2zvv
In scope: that rule file and the files pnpm ai:sync regenerates. Changeset: check whether .ai changes need one (follow changesets.md); if not, none.
Out of scope: everything else.
Precedent: PR 2403 (L-15 rule promotion).
Stop if: PR 2412's README text (tools/render-compare/README.md) disagrees with the proposed text: report it.
Merge path: rule-file PR = owner click-merge.
