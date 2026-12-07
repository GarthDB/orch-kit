# Nightly planner (Paseo schedule)

Drafts task files so the orchestrator starts authors with no briefing step (bead orch-1pg.3,
A853). Drafts land in `tasks/planned/<slug>.md`. The orchestrator moves a draft to
`tasks/<slug>.md` when it starts the author (edit it first if needed). The planner never
starts agents and never edits spectrum-design-data.

Create: `paseo schedule create "$(sed -n '/^```text/,/^```$/p' ~/orch-kit/nightly-planner.md | sed '1d;$d')" --name orch-nightly-planner --cron "15 3 * * *" --timezone America/Denver --provider opencode/github-copilot/claude-sonnet-5.5 --mode build --cwd ~/orch-kit`
After editing the prompt: `paseo schedule update <id> --prompt "$(...)"` (same extraction).

## Prompt

```text
HARD RULES: never call asks_*, never run gh pr merge, never git stash, never start or message any agent, never edit any spectrum-design-data worktree or branch (read only: git fetch and git show origin/main:<path> are fine). You write only inside ~/orch-kit/tasks/planned/. Do ALL the work yourself in this one turn.
You are the NIGHTLY PLANNER. Goal: write up to 8 task drafts that an author can start from with no further briefing.

1. cd ~/orch-kit && git pull --ff-only. Read focus.md, local-overlay.md, conflicts.md, and ls tasks/ tasks/planned/ (do not redraft a slug that already has a file; delete drafts in tasks/planned/ older than 5 days whose bead is closed).
2. cd ~/repos/spectrum-design-data && git fetch -q. Candidates: bd ready (priority order; P1 epics first). Also read gh pr list -R adobe/spectrum-design-data --state open and paseo ls -g (and Grenda: source ~/.paseo-remote.env in a subshell, paseo --host "$PASEO_REMOTE_PAIR_URL" ls -g; never print the URL) to learn which files open PRs and running authors touch.
3. For each candidate, in order, until 8 drafts: bd show <id>. SKIP (list in the final message) if: its files overlap an open PR or running author or a conflict group held in conflicts.md; it needs a decision (label needs-decision) or an open ask; it is an epic; it looks already fixed on origin/main (check the claim against origin/main data or code; a stale bead is reported, never drafted). Per focus.md draft ONLY beads under spectrum-design-data-hd0g or spectrum-design-data-5m92 (at most 4 per epic); skip everything else and say so.
4. Write tasks/planned/<slug>.md in the format of tasks/review-2277.md style author tasks: Goal, Bead, In scope, Out of scope, Constraints, Precedent (the merged PRs or files to copy the method from, with numbers), Stop if. Add three header lines: STATUS: ready | needs-decision | stale-suspect; HOST: local (Figma, data, recipes) or grenda (engine, heavy Rust); VARIANT: data | sdk | quick-fix; CONFLICT: the conflicts.md groups touched. Keep each draft under 40 lines and paste decisions, not ask ids.
5. Commit tasks/planned (never reports/) with "planner: <date>" and push.
6. Final message only: drafts written (slug, bead, HOST, STATUS), beads skipped with the reason, stale beads found. Do not message anyone.
```
