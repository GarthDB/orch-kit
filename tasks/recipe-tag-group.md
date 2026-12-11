# tag-group visual recipe (p6ga recipe gap)
STATUS: ready
HOST: local
VARIANT: data
CONFLICT: G1, own component only (visuals/tag-group.json, fixtures/components/tag-group/). No shared relationship edits.

Goal: tag-group has a visual recipe plus goldens so it renders (design-data status L3, no longer L2).
Bead: spectrum-design-data-p6ga.71 (parent p6ga).
Verify first on current origin/main: packages/design-data/visuals/tag-group.json does not exist; if it does, STOP. Check open PRs for the same file.
In scope: visuals/tag-group.json, fixtures/components/tag-group/ (snapshots, baselines, golden cases the way the nearest recent recipe PR did them: find it with `git log origin/main --diff-filter=A -- packages/design-data/visuals/`), anatomy presentWhen on optional parts, changeset. Layout: tags in a wrap row, reusing visuals/tag.json for the items (nested component).
Out of scope: relationship record edits except attribution a new binding strictly needs (list them), engine/sdk changes, other components.
Constraints: data-only, no Cargo bump, never touch requires.cli. Compare against Figma (FIGMA_TOKEN is in the MacBook repo .env) and report source conflicts; if records resolve to a colour Figma contradicts, leave that combination unbound and report (do not draw a wrong colour). Render with option off to confirm no phantom row/gap. Run `node tools/render-compare/render-compare.mjs --changed --jobs 2` and quote its summary; `design-data status` before and after (only tag-group changes level, L2 to L3). Mutation-check new goldens.
Stop if: the engine cannot draw the layout (report the gap, park), or a record needs an owner decision.
