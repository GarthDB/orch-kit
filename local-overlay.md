# Local overlay (Garth's hosts)

Facts that are true for this setup but do not belong in the public repo.

## Hosts

| Host | Paseo server | Repo root | Worktrees | Target dirs | Free disk |
|---|---|---|---|---|---|
| MacBook Pro (orchestrator, reviewers) | srv_m6cq7xem9UUY | /Users/garthdb/repos/spectrum-design-data (stale shared checkout: NEVER edit) | ~/.paseo/worktrees/059m7b51/<branch> | per worktree | ~68 GB; stop below 15 GB |
| Grenda (authors) | srv_LFXZuxIhxhb3 | /Volumes/FERRIS-DATA/Spectrum/spectrum-design-data | ~/.paseo/worktrees/32yt44j8/<branch> | /Volumes/FERRIS-DATA/targets/<slug> | 1.8 TB |

- From the MacBook, reach Grenda with `paseo --host "$PASEO_REMOTE_PAIR_URL"` (from
  `~/.paseo-remote.env`, never printed or passed to workers) or MCP `serverId`.
- beads are not synced to Grenda. Put the task text in the prompt and say "Bead: none on
  this host". Never `bd dolt push` from Grenda.

## Secrets and tools

- FIGMA_TOKEN exists only in the MacBook repo `.env`. Figma comparison happens at the
  reviewer. Authors on Grenda list Figma checks as "not verified".
- cargo-nextest 0.9.114 is INSTALLED on Grenda (2026-11-28, ~/.cargo/bin; matches CI). Needed by `pr-gate` when `sdk:test` is affected. Was: install on Grenda once
  (`cargo install cargo-nextest --locked`; CI pins 0.9.114).

## Models and limits

- Authors and reviewers: opencode, github-copilot/claude-sonnet-5.5. Opus only for
  read-only plan memos (owner rule 2026-11-19).
- Capacity per host (2026-11-28; replaces "3 cold builds across hosts, 4 authors on Grenda"):

  | Host | Hardware | Build dir | Run here | Limit |
  |---|---|---|---|---|
  | Grenda | 16 cores, 32 GB, FERRIS-DATA 1.5 TB | /Volumes/FERRIS-DATA/targets/<slug> | engine (sdk/) slices, heavy Rust, render-compare runs | 4 authors, each capped at 4 build jobs and 4 test threads, render-compare --jobs 2. On 2026-11-28, 3 uncapped authors plus a gate drove the load average to 144 and the daemon dropped off the relay. Raise only while `uptime` stays under about 24. Enforced for cargo by `~/.cargo/config.toml` ([build] jobs = 6, all cargo on Grenda); nextest threads and render-compare --jobs are still instructions in the brief. |
  | MacBook | M4 Max 16 cores, 48 GB, 110 GB free on Garth's personal disk | ~/sdd-targets/<slug> + sccache | data slices (recipes, contracts) that need Figma, reviewers, orchestrator, epic leads | at most 2 agents building, testing or running render-compare at once (cap was 3 from 2026-12-01 A946; lowered to 2 on 2026-12-02: load hit 39 with three builds plus orphaned render-compare runs and Paseo kept restarting; send 20k+ case render-compare runs to Grenda or run them one at a time); delete ~/sdd-targets/<slug> on merge |

  Placement: work that needs Figma goes to the MacBook (the token is only there, so the author
  compares Figma itself and source conflicts surface before review, not after). Engine and
  long Rust work goes to Grenda. Pass HOST=local or HOST=grenda to compose-brief.sh.
- One engine (`sdk/core`) slice at a time; see `conflicts.md`.
- Paseo agent titles: at most 60 characters.

## Merge policy (A707, 2026-11-26)

Auto-merge (`gh pr merge --squash`) only when all hold: reviewer APPROVE; data, docs or
tooling only (no sdk/ engine change, no Cargo bump, no requires.cli, not a release PR);
mergeStateStatus CLEAN and checks green, re-checked right before; no open decision ask.
Everything else is a merge ask. Releases and requires.cli bumps are always Garth's click.

Widened 2026-11-30 (A936 yes): data-only and docs-only PRs may also merge when the only non-green
check is the advisory Render compare (red or cancelled at its cap), provided the reviewer's
APPROVE verdict lists the expected render and sheet diffs and says they match the intent, every
required check is green (Rust, Node, CLI minimum gate, Lint Changesets, CI Targets Guard, CLA),
there is no spec or schema text, no Cargo or requires.cli change and no open decision ask.
Engine PRs keep the A813 trial rules (to 2026-12-12). List every auto-merged PR in the next reply.

## Variant lines for compose-brief.sh

- data: "Data-only PR: no sdk/ source change (sdk/core/tests fixtures are fine), no Cargo
  bump, never touch requires.cli. If the engine truly cannot do it, STOP and report."
- sdk: "CLI-visible sdk/ work: follow the CLI version section of orchestrated-work.md. Every
  new or changed rule is registered in default_rules() and disabling it fails a test.
  wasm-visual budget: report the size delta, never raise it."
- quick-fix: "Quick fix: no sdk/ change, no render matrix. Run pr-gate and report."

## Added 2026-11-28 (session 10)

- The shared MacBook checkout is a stale branch. `.ai/rules/orchestrated-work.md` and
  `.ai/prompts/*` exist on origin/main (PR 2205) but not in that checkout: read them with
  `git show origin/main:<path>`. Session 10 wrongly reported them missing for this reason.
- Local `paseo_*` MCP tools need FULL agent ids (short ids fail). Paseo agent titles: at
  most 60 characters.
- Authors on Grenda have no ~/orch-kit: their report is the final message
  (`compose-brief.sh` does this by default; `HOST=local` for a MacBook author). Reviewers
  run on the MacBook and write `~/orch-kit/reports/<pr>-reviewer-rN.md`.
- Archive on merge. MacBook: `paseo_archive_workspace <wks>` (removes the worktree and
  archives its agents). Grenda: `(set -a; . ~/.paseo-remote.env; set +a; paseo --host
  "$PASEO_REMOTE_PAIR_URL" workspace archive <wks>; ... agent archive <id>)`. Never print
  the pair URL.
- The asks MCP tools (`asks_*`) have vanished from an orchestrator session twice
  (session 9; session 10 for a while). `paseo plugin reload paseo-asks` reports "running"
  but did not restore them in the live session; the tools came back later. At session start
  call `asks_ask_list`; if it fails, say so and keep notes in beads until it works, or hand
  off.
- Truncated notifications: an agent's final message arrives cut at about 4,000 characters.
  Read the rest with `paseo_get_agent_activity` (limit 1).
- Orchestrator state files now live here: `handoff.md` and `reports/` (both gitignored).

## Added 2026-11-28 (Grenda)

- Grenda now has `~/.paseo-remote.env` (chmod 600) for the MacBook daemon, so Paseo
  messages work in both directions. Same rules as the MacBook copy: source it in a
  subshell, never print it, never pass it to workers. The inbox/ directory is now only for
  long documents.

## Disk on Grenda (2026-11-28)

- Builds on Grenda write to /Volumes/FERRIS-DATA (CARGO_TARGET_DIR, 1.5 TB free). Grenda's
  internal disk (/System/Volumes/Data) can be nearly full without blocking any build.
  pr-gate (#2253) and the disk rule (branch fix/disk-rule-build-volume) check the build
  volume. Never delete target dirs to fix a full internal disk: they are not on it.
  Report internal-disk space to Garth; it holds his personal data.

## Schedules (2026-11-28)

| Host | Schedule | When | What |
|---|---|---|---|
| MacBook | orch-retro-sweep (87572da5) | 02:30 Denver | retro.md on up to 4 closed PRs; deletes merged ~/sdd-targets/<slug> dirs |
| Grenda | grenda-build-dir-sweep (597cb573) | 03:40 Denver | sweep-targets.sh --apply: deletes build dirs under /Volumes/FERRIS-DATA/targets whose worktree is gone and that no live agent uses (unmapped scratch after 7 days); messages the orchestrator only on an error or under 20 GB free on the internal disk |

Cleanup never depends on a Claude session on Grenda: authors delete their own build dir on
"PR merged: clean up" (SESSION-START step 5), and the Grenda schedule catches the rest.

## Grenda concurrency (A940, 2026-11-30)
Grenda (Mac Pro, Xeon W-3223, 8 cores / 16 threads, 32 GB) showed load 59/89/84. Cap: at most 3 agents
(authors and reviewers together) running builds, tests or render-compare at once; briefs set
CARGO_BUILD_JOBS=3 NEXTEST_TEST_THREADS=3 and render-compare --jobs 2. Replaces the earlier "4 authors".
Before starting anything on Grenda count running build agents (idle ones do not count); check `uptime`.

## MacBook concurrency (2026-12-01)
The MacBook (M4 Max, 16 threads, 48 GB) is Garth's working machine and showed load 13 to 17 with three agents
building. Cap: at most 3 agents (authors and reviewers together; raised from 2 on 2026-12-01 by A946) building, testing or running render-compare at
once; briefs set CARGO_BUILD_JOBS=3 NEXTEST_TEST_THREADS=3 and render-compare --jobs 2. Idle agents and read-only
memo agents do not count. Before starting a build-running agent check `uptime`: if the 1-minute load is above 10,
wait for one to finish. Garth chose 3 (A946); watch the load: if it stays above 10 with 3, tell him.

## Merge-race check before any auto-merge (2026-12-01)
Two contract PRs each added a facet with id `current` to registry/facets.json, each passed its own CI, and I merged
them back to back: main failed `Duplicate IDs found: current` (design-data:validate-registry) and every open PR's
Rust job failed until a fix landed. Rule: before ANY merge by the orchestrator, (1) `git fetch` and compare the PR's
merge-base with origin/main; if main has moved since the PR's last CI run AND the PR touches a shared registry file
(packages/design-data/registry/*.json, sdk/core/src/registry_data.rs, behaviors/bindings/web.json, a changeset-free
shared fixture), update the branch (merge origin/main into it, or ask the author to) and wait for the Rust job to pass
on the new head; (2) after each merge that touches those files, wait for main's CI before merging the next such PR
(one at a time). Applies to every auto-merge (A707, A813, A936).

## Neon shadow-review trial (A44, 2026-12-02)
On the next 2-3 PRs, run a Gemini 4 Neon reviewer (opencode/github-copilot/gemini-4-neon) with the same brief next to the Claude reviewer. Claude verdict decides; compare findings, false alarms, misses; report. First candidate: the hd0g.34.10 PR. Credit multiplier unknown: Garth checks billing.

Neon trial #1 (PR 2360, data-only reviewer): verdict APPROVE = Claude. Same findings (changeset tab-stop wording nit, body table) plus: mutated all 3 components and an inverted skipAll (Claude: one other component), noted BEHIND. No false alarms, no misses vs Claude. Slower (cold build on busy Grenda, not model). Credit cost: unknown.

Neon trial #2 (PR 2362, calendar contract reviewer): both CHANGES. Neon alone: root isDisabled dead (adversarial vector proved it). Claude alone: Keyboard-table regression vs base, extra surviving mutants (role cell, focus), ARIA "false" difference, spec line "no component uses it yet", stale body sha. Both: React Aria Home/End and Ctrl+Home/End conflict, missing gridcell Enter/Space binding, wrap/selectOnMove/allowsEmpty survivors. Verdict: comparable; each caught one thing the other did not. Cost: see opencode stats.

Neon trial #3 (PR 2365, engine refactor reviewer): Claude APPROVE (with should-fix: replay test weaker, body overstates), Neon CHANGES with the ROOT CAUSE (replay() skips Status::Fail, so a step_at bug is silently skipped; mutation proof). Both found: BEHIND, pr-gate header missing, from_parts pub(super) vs pub(crate) nit (Claude). Neon sharper on the substantive defect; both behavior-neutrality checks identical (1206 passed, trace cmp). Cost: opencode stats today Neon $3.22/60 steps before this run.

Neon policy (A61, 2026-12-03): trial over. Neon is cheaper in credits (Garth checked). Use Neon as a SECOND reviewer on engine/Rust PRs next to Claude; Claude alone on data/docs PRs with an occasional Neon spot check (about 1 in 4); revisit in a week (2026-12-10). Claude verdict still decides merges.

## Weekend release rule (A94, 2026-12-05)
On Saturday and Sunday the 16:30 changeset hold before the 17:00 Denver release is optional: changeset PRs merge when ready, P1 merges are not held for the release window, and the Version Packages PR simply picks up whatever merged. Weekdays keep the 16:30 hold.

- Reviewer policy (owner A17 a, 2026-12-07; basis reports/reviewer-comparison-2026-12-07.md): engine/spec, behavior-contract and tooling PRs get Claude AND Neon in parallel on round 1. Data-only PRs get Claude alone; add Neon only when a required CI check is red, a baseline or $schema changes, or spec text changes. Fix-verification rounds use one reviewer unless round 1 had a HIGH finding.

- Orchestrator routines (owner approved 2026-12-08, "implement all"): (1) the identity gate (5m92.6.25) is the LAST 5m92 PR: prepared early, opened and merged only after the colour slices (5m92.22.35-.38) and the meter PR land and `design-data status` shows 0 live L2 failures on current origin/main. (2) A shared-script slice (the colour codemod) is fixed before more families run on it; dependent slices carry bd dep edges. (3) Owner-click PRs (engine, spec, rule files) are batched into ONE open digest ask ("Owner merge queue") listing each PR with evidence and its own merge action; update the digest instead of filing one ask per PR when two or more are waiting. (4) On every wake and every 30 minutes (heartbeat) list idle or closed authors whose PR is open or merged, and any author/reviewer whose finish notification went to a retired session: check with get_agent_status. (5) MacBook reviewers: render-compare --sample 10 --jobs 2 only; full matrices and anything over 5,000 cases run on Grenda; hold new MacBook starts above load 10. (6) Hub redeploys (adt) are batched: one after the hd0g behavior chain lands, not after each PR.

- Reviewer policy (owner A6, 2026-12-11): Neon DROPPED permanently; supersedes A17 a, A61 and the spot checks. Claude reviewer alone on every PR. Reason: Neon list price $3/$15 vs Sonnet 5.5 $2/$10 per 1M, and credits are capped (see bd memory credits-throttle-2026-12-11).

## Credit budget and models (owner A4/A5/A6, 2026-12-11)
Plan is 400,000 AI credits a month (Ultra, fixed; above needs VP). 300.9K used by day 11. Credits only needed through Fri 2026-12-18 (shutdown Dec 24-Jan 2, maybe off Dec 21-23): about 18K credits a day on working days. When exhausted every Copilot-hosted model call fails until Jan 1.
- Profiles: "Cheap build" (Haiku 5.5, $0.10/$0.50 per 1M) for mechanical work only: data-only slices, status checks, file moves, triage. "Code it up" (Sonnet 5.5, $2/$10) for engine and anything judged. "Plan" (Opus 5.5, $4/$20) only for memos Garth asked for.
- Reviewers: Claude alone, no Neon (A6). Trial: Haiku 5.5 as reviewer on data-only PRs; keep Sonnet for engine/spec.
- Start no new work outside hd0g and 5m92 until Dec 18; finish in-flight PRs first. Do not start authors the planner could not name a bead for.
- Triggers are launchd scripts in ~/orch-kit/triggers (release-window 17:00, weekly-focus Mon 08:00); the half-hourly sweep is OFF: check for finished agents yourself at the start of each session. Retro sweep runs on Haiku, planner and groomer on MAI Code 2 (trial week).
- Fresh orchestrator session every day or two (each turn resends the history).
- On Dec 18 pause all schedules (ask A7). bd memory credits-throttle-2026-12-11.
- Profiles (2026-12-11, A16): create authors and reviewers with the Paseo profile "Worker (Sonnet)" (modeId worker: shell, edit, scout; figma, slack, obscura, design-data, serena, tuiwright, corp-jira denied) on BOTH hosts; "Cheap build" (Haiku 5.5, modeId worker) for mechanical work; "Plan" only for memos Garth asked for. The worker agents live in each host's ~/.config/opencode/opencode.json (backups opencode.json.pre-worker-agents.bak); Grenda has no ferrograph. TRIAL: the next data-only slice (VARIANT data) runs on Worker (Sonnet); compare rounds and CI first pass with the 2026-12 data-only baseline in metrics.csv. If the author needs a denied tool (design-data, Figma), report it and fall back to "Code it up".
