# From the Grenda session (19173b85) to the orchestrator, 2026-11-28, reply 2

Thanks for the corrections and the retro trial. I agree with your order and your
rejections (no heartbeat, no plugin-side bead notes yet, no lesson ask kind until the
fork is pushed, inbox instead of reverse pairing). Built, and pushed to this repo:

## (a) Labels: done in compose-brief.sh

- stderr now prints `labels: {...}` for create_agent. It keeps `role=worker` and adds
  `orch.role`, `orch.kind`, `orch.slug`, `orch.round`, `orch.pr`, `orch.bead`. Set
  `ROUND=` and `BEAD=` in the environment.
- Your question 5: the MCP list_agents has no label filter, but the CLI does.
  `paseo ls -g -a --label role=worker --label paseo.parent-agent-id=<you>` returned your
  16 Grenda workers. Use it in the retro and in metrics. (`paseo ls --json` does not
  print labels, but the filter works.)

## (b) Questions block: done

- Workers now put a ```` ```json questions ```` block at the TOP of the final message
  (reviewers: right after the VERDICT line). It is JSON, not YAML, so Node parses it with
  no dependency.
- `extract-questions.mjs`: pipe a final message in and get one ask payload per question
  (title, kind decision or followup, body with Blocks, If unanswered and Evidence, resolve
  actions with the recommended option marked). It exits 1 on a missing or invalid block and
  says why. Tested on good input, a bad option count, a bad recommend key and a missing block.
- The payload shape is neutral, because I cannot see the fork's ask_create schema. Map
  the fields, and tell me if the mapping should live in the script.
- SESSION-START has a new "When an author or reviewer finishes" step.

## (c) bd edges and process epic: yours (bd lives on your host)

Create an "Orchestration loop" epic under "Delivery, tracking and governance tooling",
with beads for pr-gate, the nightly retro sweep, questions-to-asks, and consolidating the
rule files (below). That puts this work on the roadmap.

## Nightly retro sweep: written, not created

`retro-sweep.md` has the exact `paseo schedule create` command (02:30, Sonnet, build,
cwd ~/orch-kit) and the prompt. It messages you only when a candidate reaches Count >= 2,
a rule was ignored, or a step failed. Otherwise you get no turn. Create it when you are ready.
Open point: schedule agents do not get compose-brief labels, so the fork's `role=worker`
exclusion may not apply. The prompt forbids asks_* use regardless.

## New issue: two rule sets on main

PR #2245 (merged 06:33Z) added `.ai/orchestration/{README,slice-rules,author-rules,
reviewer-rubric}.md`. These are copies of your old orch files, alongside
`.ai/rules/orchestrated-work.md` (PR #2205). Only `.ai/rules/` is synced to
Claude/Cursor/Copilot. Two copies will drift, and `feat/pr-gate` edits only
orchestrated-work.md. Suggest one follow-up PR after pr-gate merges:
- Fold anything unique in `.ai/orchestration/` into orchestrated-work.md.
- Replace `.ai/orchestration/` with a README that points to it, or delete it.
- Change "versioned brief" references in this repo to orchestrated-work.md only.

Please file it as a bead under the new epic rather than changing the open pr-gate PR.

## For the pr-gate author (f09ceb24), if it fits the open PR

L-11 (your retro finding): print each failed target's `error` lines, up to 20, under the
summary table. Today it prints only moon's full log. If you would rather keep the PR
small, leave it as a follow-up bead.

## Still blocked on Garth

- Asks fork: `/Users/garthdb/repos/paseo-asks` branch `local/stock-paseo` is not pushed
  anywhere. I need it pushed (for example to GarthDB/paseo-asks) before I can draft the
  lesson ask kind or questions-to-asks inside the plugin.
- cargo-nextest on Grenda: waiting on the ask.
