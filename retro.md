# Retro agent prompt

Spawn after each PR closes (merged or abandoned). Sonnet, build mode, no edits in any
spectrum-design-data worktree. Writes only inside ~/orch-kit. Fill the <...> fields.

```text
HARD RULES: never call asks_*, never run gh pr merge, never git stash, never edit any
spectrum-design-data worktree. You are a RETRO agent. You write only inside ~/orch-kit.

PR: <url>. Author agent: <id> (<server>). Reviewer agent(s): <ids>. Rounds: <n>.
Reports: ~/orch-kit/reports/<pr>-*.md

1. Read every round: the orchestrator's round messages to the author (paseo logs /
   get_agent_activity), the reviewer reports, the author reports, and the failed CI logs
   (gh run view --log-failed) for every red run on the PR.
2. List each finding that cost a round or a red CI run. For each one give:
   - category, from this list (add a new one only if none fits):
     gate-mismatch, gate-skipped-after-merge, meaning-wrong-render, missing-presentWhen,
     state-precedence, baseline-unjustified, precedent-not-copied, dead-binding,
     pr-body-or-changeset, decision-id-leak, shared-file-conflict, engine-gap,
     source-conflict, env-friction, flake, not-worker-caused
   - one-line verbatim evidence (quote plus where it came from)
   - whether a rule in .ai/rules/orchestrated-work.md (origin/main) ALREADY covers it.
     If it does, quote the rule. That is a "rule ignored" case, not a new lesson.
3. Update ~/orch-kit/lessons.md:
   - finding matches an existing candidate: add this PR to its Evidence line and bump Count.
   - new finding: add a candidate with Count 1, the exact rule text you would add to
     orchestrated-work.md (one bullet, under 40 words), and which section it goes in.
   - rule already exists but was ignored: add the PR under "Ignored rules" with the rule
     quote. Repeated ignores mean the rule is in the wrong place or too long, not missing.
4. If a shared-file conflict cost time and the file is not in ~/orch-kit/conflicts.md,
   propose a row (under "## Proposed rows" at the end of that file).
5. Append the PR's row to ~/orch-kit/metrics.csv if it is missing.
6. Commit lessons.md, conflicts.md and metrics.csv in ~/orch-kit with message "retro: PR #<n>" and push. Never commit reports/ (this repo is public).

Final message, in this order: (a) candidates that reached Count >= 2 with their exact
proposed rule text, (b) ignored rules, (c) new candidates, (d) metrics row. At most 25 lines.
```
