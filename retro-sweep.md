# Nightly retro sweep (Paseo schedule)

This replaces "remember to spawn retro after each PR". A schedule starts a fresh agent
every night. That agent runs `retro.md` for every orchestrated PR that merged or closed in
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
You are the nightly RETRO SWEEP.

1. cd ~/orch-kit && git pull --ff-only.
2. List orchestrated PRs that merged or closed in the last 26 hours:
   gh pr list -R adobe/spectrum-design-data --state merged --search "merged:>=$(date -v-26H +%Y-%m-%dT%H:%M)" --json number,title,mergedAt
   gh pr list -R adobe/spectrum-design-data --state closed --search "closed:>=$(date -v-26H +%Y-%m-%dT%H:%M) -is:merged" --json number,title
   Keep only PRs that have agents: paseo ls -g -a --label orch.pr=<n> -q (the MacBook) and the same with --host "$PASEO_REMOTE_PAIR_URL" after sourcing ~/.paseo-remote.env in a subshell (Grenda; never print the URL). PRs created before orch.* labels existed: match agent titles from paseo ls -g -a --json against the PR title.
3. Skip PRs that already have a row in metrics.csv.
4. For each remaining PR, follow ~/orch-kit/retro.md exactly. The agent ids come from step 2.
5. Commit lessons.md, conflicts.md and metrics.csv with "retro sweep: PR #a, #b" and push. Never commit reports/.
6. Find the current orchestrator: the newest agent from `paseo ls -g --label orch.role=orchestrator --json`; if there is none, the newest agent whose name starts with "Orchestrator session" in `paseo ls -g --json`. Sessions change, so never hard-code an id. Message it (paseo send <id> --no-wait) ONLY if a candidate reached Count >= 2, a rule was ignored, or a step failed. One message, at most 15 lines: candidates with their proposed rule text, ignored rules, failures. If nothing qualifies, send nothing.
Final message: PRs processed, rows added, candidates changed, whether you messaged the orchestrator.
```
