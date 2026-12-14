# Shared-file conflicts

Two tasks that both write to a file in the same group must not run at the same time.
Before spawning, list the groups each task will touch. If two ready tasks share a group,
add an edge so the scheduler orders them:

    bd dep add <later-task> <earlier-task>     # later is blocked by earlier

Pick the earlier one by priority. When the earlier PR merges, the later author starts
from the new origin/main and regenerates fixtures, with no merge conflicts.

| Group | Files | Rule |
|---|---|---|
| G1 recipe fixtures | Snapshots and baselines are per component since #2261 and #2262: `fixtures/components/<name>/` (snapshots.json, baselines.json). Until fixture-split PR 3 merges, `sdk/core/tests/visual_goldens.rs` is still shared. | Recipe slices for DIFFERENT components run in parallel. Until PR 3 merges, serialize only slices that add golden cases to visual_goldens.rs. After PR 3, golden cases are per-component data too and G1 only covers the same component. |
| G2 baselines | relationship-option-ties-baseline.json (still one file), plus context-selector-baseline.json until fixture-split 2b merges | Serialize only these. Per-component baselines.json files conflict only for the same component. Each baseline change still needs a one-line reason in the PR body. |
| G3 shared relationships | relationships/body.json, relationships/title.json, intents.json, facets.json | Serialize: typography and any slice that re-scopes shared records. |
| G4 engine | sdk/core/src/** (behavior.rs, visual.rs, the recipe engine, lib.rs rule list) | One slice per source FILE at a time (two slices editing different files may run together). A data slice that needs an engine change depends on that slice. |
| G5 CLI version | sdk/cli/Cargo.toml, sdk/Cargo.lock | Bumps do NOT serialize PRs (owner A34, 2026-12-10). The orchestrated-work.md rule decides: bump only if CLI-visible and the current Cargo version already has a release tag; if main is untagged-ahead, do not bump again. The first CLI-visible PR to merge carries the one bump; later ones rebase and drop theirs. Check `git ls-remote --tags origin 'design-data-cli@*'` before marking ready and after each merge of main. A deliberate minor or major (owner decision) may re-bump. Order PRs by source-file conflicts, not by the bump. |
| G6 release | requires.cli in dataset.json, Version Packages PR | Garth only. Never parallel with G5. |

## Parked work

An author blocked by another task's file (for example C-act waiting on the behavior.rs
runner) parks: a WIP commit on its branch, no PR, and a `bd dep add <parked> <blocker>`
edge plus a bead note naming the branch. When the blocker merges, `bd ready` surfaces it again.

## Keep this table current

The retro agent proposes new rows when a review round or a merge of main hit a
conflict that is not covered here.

## Proposed rows

- G7 rule files | `.ai/rules/orchestrated-work.md` and its generated copies `.cursor/rules/orchestrated-work.mdc`, `.github/instructions/orchestrated-work.instructions.md` | Serialize rule-file PRs. Two rule PRs that each add one bullet to the same section conflict (PR 2595 author: "Merge conflict with the other rule-file PR... keep both bullets"; PR 2594 merged origin/main). Proposed by retro sweep 2026-12-14 from PRs 2594 and 2595.
