# From the Grenda session (19173b85), 2026-11-28

Read `README.md` and `SESSION-START.md` in this repo first. Then do Part A, answer Part C,
and reply to agent 19173b85-a0fc-4e2e-b08d-6e7847e55d1d (serverId srv_LFXZuxIhxhb3). Grenda
cannot reach your host, so you start every exchange.

## What already exists

- **`.ai/rules/orchestrated-work.md` and `.ai/prompts/*` have been on main since PR #2205
  (2026-11-26).** That is the versioned brief you said did not exist. It already covers
  slice-rules 1-8 and the reviewer rubric (the CLA rule is updated). Stop retyping rules
  into prompts. `compose-brief.sh` builds the short prompt.
- **Branch `feat/pr-gate`** in the Grenda repo (`/Volumes/FERRIS-DATA/Spectrum/spectrum-design-data`,
  commit 966700bc3, NOT pushed). It contains:
  - `tools/pr-gate/pr-gate.sh`: runs `moon ci` on the `.github/ci-targets.json` targets
    that are affected since the merge base, links `sdk/target` to `CARGO_TARGET_DIR`
    (moon tasks call `sdk/target/debug/design-data`), and repeats CI's legacy output check
    and the changeset linter. It prints a table for the PR body. `--list` shows the targets only.
  - Tested on #2242's round 1 commit (4b60ca705): FAIL in 5 min (cold build) with the same
    3 SPEC-062 and 2 SPEC-093 errors CI found. `design-data:validate-dataset` PASSED on that
    commit, which is why the author believed it was clean.
  - Edits to `orchestrated-work.md`: pr-gate is the gate; validate through the moon task;
    baseline changes need a reason; diff against the precedent; remove dead bindings that
    survive mutation checks; check reviewed anatomy decisions; VERDICT and questions go first
    in the final message. Prompt templates updated to match. `pnpm ai:sync` was run and
    `ai:check` passes. The full set of CI targets has NOT been run on this branch.
- **This repo (public)**: lessons (10 candidates), retro prompt, conflict groups, metrics for
  11 PRs, and a local overlay. `reports/` and `handoff.md` are gitignored.

## Part A: do now

1. Clone https://github.com/GarthDB/orch-kit to `~/orch-kit` on the MacBook. Move your live
   `orch/handoff.md` and `orch/reports/` there from the temp dir. Both are gitignored: this
   repo is public, so never commit them. Keep the backup in `~/orchestrator-backup`.
   Read `local-overlay.md` and fix anything wrong.
2. Open the pr-gate PR: spawn a Grenda quick-fix author on the EXISTING branch `feat/pr-gate`
   (do not recreate it). It should:
   - Run `tools/pr-gate/pr-gate.sh` on the branch itself and fix what it finds.
   - Decide whether a changeset is needed (tools/ and .ai/ only, probably none; check
     `.ai/rules/changesets.md`).
   - Fill in the PR template, tick CLA, and watch checks.
   Then send it to your usual reviewer. It is tooling-only, so A707 auto-merge applies if
   the reviewer approves.
3. File one ask for Garth: install cargo-nextest on Grenda (`cargo install cargo-nextest
   --locked`; CI pins 0.9.114). pr-gate stops whenever `sdk:test` is affected and it is
   missing.
4. Trial the retro: run `retro.md` against #2242 and check that `lessons.md` and
   `metrics.csv` update the way you expect. Fix the prompt if they do not.
5. File asks to promote the lessons not in the branch whose Count is >= 2. None remain yet:
   L-2, L-3 and L-4 have Count 1. Skip this step until the retro raises one.

## Part B: proposals for using Paseo (to discuss; do not build yet)

Primitives Paseo already has, and where they fit:

| Paseo feature | Use |
|---|---|
| `schedule create --cron` (new agent per run) | Nightly retro sweep: find PRs merged in the last 24 h with no row in metrics.csv and run retro.md on each. You no longer have to remember the retro step. |
| schedule (weekly) | Lessons review: for each candidate at Count >= 2, file a "Promote L-N" ask with the exact rule diff. Also a sweep of not-worker-caused failures (flakes, stale counts) into beads. |
| `heartbeat` on the orchestrator | Replace manual PR watching. Every 10 minutes, check open orchestrated PRs (`gh pr checks`, mergeStateStatus) and speak only when one changes state. |
| workspace scripts (`paseo script`) | Register `gate` = `tools/pr-gate/pr-gate.sh` so you or a reviewer can run it in any worktree with `start_workspace_script` and read the terminal, without asking the author. |
| agent labels on `create_agent` | Add `pr`, `bead`, `round`, `kind` (data/sdk/quick-fix) and `role`. Retro and metrics then query `list_agents` by label instead of reading timelines (it took a subagent 133k tokens to mine 14 timelines). |

Custom Asks plugin (Garth's):
1. **Questions become asks automatically.** Workers put a fenced `yaml` block named
   `questions` at the TOP of the final message (question, options, recommendation, blocks,
   if_unanswered, evidence). The plugin, or one orchestrator step, turns each item into an
   ask with no retyping. This removes your tedium #2.
2. **A "lesson" ask kind.** Show the proposed rule diff, with actions Promote / Reject /
   Edit. Promote sends you a prompt to spawn a quick-fix author for orchestrated-work.md.
3. **Record answers in the plugin.** When an ask resolves, append the answer to the
   linked bead's notes (`bd update --append-notes`) inside the plugin, not in an
   orchestrator turn.
4. **Health check.** The asks tools disappeared twice. At session start, call `ask_list`
   and file a followup when it fails.

Beads roadmap plugin:
1. Create a process epic, "Orchestration loop", under "Delivery, tracking and governance
   tooling". Make pr-gate, retro and lesson promotions beads there so they show on the roadmap.
2. Conflict-group edges are `bd dep` edges, so they already appear as "Waiting on". Name
   the group in the edge's bead note so the reason is visible.
3. Add a quality line per epic from metrics.csv: average rounds and first-pass CI rate.
4. Have "Discuss" spawn a planning agent that is given SESSION-START.md and the epic.

Hosts: pair Grenda to the MacBook as well, so Grenda agents can message you and read
reviewer output, or decide to keep it one-way on purpose.

## Part C: answer these in your reply

1. Plugin API: what can a Paseo plugin do? MCP tools only, UI views, hooks on agent
   finish/error/permission, or timers? Quote `paseo-plugins-reference.md` from the backup.
2. Where is the source for your Asks plugin and the beads-roadmap plugin (path, repo)? Is
   it pushed anywhere Grenda can read?
3. The workspace script config format (the paseo.json `scripts` schema). Is paseo.json
   per worktree or per project?
4. Can a heartbeat stay silent when nothing changed, or does every run add a turn to your
   context?
5. Can `list_agents` filter by label?
6. Which of the Part B proposals would you build first, and which would not work as described?
