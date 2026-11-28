# Nightly retro sweep (Paseo schedule)

This replaces "remember to spawn retro after each PR". A schedule starts a fresh agent
every night. Schedule id on the MacBook: 87572da5. After editing the prompt below, push the
change to the schedule with `paseo schedule update 87572da5 --prompt "$(...)"` (same
extraction as the create command); the schedule keeps its own copy of the prompt. That agent runs `retro.md` for every orchestrated PR that merged or closed in
the last 26 hours and has no row in `metrics.csv` yet. It messages the orchestrator ONLY
if a candidate reached Count >= 2 or a rule was ignored. Otherwise it stays silent: no
turn is spent in the orchestrator's context.

## Create it (MacBook, once)

```
paseo schedule create "$(sed -n '/^```text/,/^```$/p' ~/orch-kit/retro-sweep.md | sed '1d;$d')" \
  --name orch-retro-sweep --cron "30 2 * * *" --timezone America/Denver \
  --provider opencode/github-copilot/claude-sonnet-5.5 --mode build \
  --cwd ~/orch-kit
```

Check it with `paseo schedule ls`, test it once with `paseo schedule run-once <id>`, and
read the result with `paseo schedule logs <id>`. Adjust the timezone if needed.

Schedule agents do not get the labels from `compose-brief.sh`. If the Asks fork's
`role=worker` exclusion matters here, check whether the fork's `schedule.run.finish.before`
hook, or a label option on schedules, can apply it. Otherwise the prompt below forbids
asks_* use.

## Prompt

```text
HARD RULES: never call asks_*, never run gh pr merge, never git stash, never edit any spectrum-design-data worktree. You write only inside ~/orch-kit.
You are the nightly RETRO SWEEP. Do ALL the work yourself, in this one turn. NEVER start another agent and never end your turn while work is pending: Paseo archives this run's workspace when your turn ends, which kills any agent you started (first run, 2026-11-28, lost its whole retro that way).

1. cd ~/orch-kit && git status --short. If lessons.md, conflicts.md or metrics.csv have uncommitted edits, they are a killed run's leftovers: git checkout -- those files. Then git pull --ff-only.
2. List PRs that merged or closed in the last 26 hours (filter on mergedAt/closedAt yourself; the gh search date filter is loose):
   gh pr list -R adobe/spectrum-design-data --state merged --limit 50 --json number,title,mergedAt
   gh pr list -R adobe/spectrum-design-data --state closed --limit 50 --json number,title,closedAt,mergedAt
   Keep only PRs that had orchestrator agents: paseo ls -g -a --label orch.pr=<n> -q (this MacBook) and the same against Grenda with --host "$PASEO_REMOTE_PAIR_URL" after sourcing ~/.paseo-remote.env in a subshell (never print the URL). PRs from before orch.* labels existed: match agent names from paseo ls -g -a --json (both hosts) against the PR title.
3. Skip PRs that already have a row in metrics.csv. Take at most 4 of the rest, OLDEST first. Leave the others for the next nights and list them in your final message.
4. For each of those PRs, one at a time: follow ~/orch-kit/retro.md steps 1-5, then commit lessons.md, conflicts.md and metrics.csv with "retro sweep: PR #<n>" and push. Commit after each PR, so a cut-off run keeps what it finished. Never commit reports/.
5. Find the current orchestrator: the newest agent from paseo ls -g --label orch.role=orchestrator --json; if there is none, the newest agent named "Orchestrator session N". Never hard-code an id. Message it (paseo send <id> --no-wait) ONLY if a candidate reached Count >= 2, a rule was ignored, or a step failed. One message, at most 15 lines. If nothing qualifies, send nothing.
6. Build-dir catch-up, on this MacBook only: for each directory ~/sdd-targets/<slug>, find the agents labelled orch.slug=<slug> (paseo ls -g -a --label orch.slug=<slug> --json). Delete the directory (rm -rf on that exact path, never a glob) only if every such agent is archived or closed AND the PR in its orch.pr label is merged or closed (gh pr view <n> -R adobe/spectrum-design-data --json state). If no agent carries that slug, leave the directory and list it. Never touch Grenda paths or anything outside ~/sdd-targets.
Final message: PRs processed (with their metrics rows), PRs left for later, candidates changed, whether you messaged the orchestrator, build dirs deleted (with sizes) and dirs left (with why).
```
