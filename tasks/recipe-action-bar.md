# action-bar visual recipe (p6ga recipe gap)
STATUS: ready
HOST: local
VARIANT: data
CONFLICT: G1, own component only (visuals/action-bar.json, fixtures/components/action-bar/). No shared relationship edits.

Goal: action-bar has a visual recipe plus goldens so it renders (design-data status L3, no longer L2).
Bead: spectrum-design-data-p6ga.73 (parent p6ga).
Verify first on current origin/main: packages/design-data/visuals/action-bar.json does not exist; if it does, STOP. Check open PRs for the same file.
In scope: visuals/action-bar.json, fixtures/components/action-bar/ (snapshots, baselines, golden cases the way the nearest recent recipe PR did them: find it with `git log origin/main --diff-filter=A -- packages/design-data/visuals/`), anatomy presentWhen on optional parts, changeset. Layout: container, action-group, close button and count text. The emphasized variant is pending p6ga.21.14: leave it unbound and report.
Out of scope: relationship record edits except attribution a new binding strictly needs (list them), engine/sdk changes, other components.
Constraints: data-only, no Cargo bump, never touch requires.cli. Compare against Figma (FIGMA_TOKEN is in the MacBook repo .env) and report source conflicts; if records resolve to a colour Figma contradicts, leave that combination unbound and report (do not draw a wrong colour). Render with option off to confirm no phantom row/gap. Run `node tools/render-compare/render-compare.mjs --changed --jobs 2` and quote its summary; `design-data status` before and after (only action-bar changes level, L2 to L3). Mutation-check new goldens.
Stop if: the engine cannot draw the layout (report the gap, park), or a record needs an owner decision.
