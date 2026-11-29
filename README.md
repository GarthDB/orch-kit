# orch-kit

Public, versioned process files for the spectrum-design-data orchestrator. It replaces
`/private/var/folders/.../T/opencode/orch` (an OS temp dir that can be wiped and
that Grenda cannot read). Clone it on both Macs at `~/orch-kit`.

Shared rules that any contributor or agent should follow live in the repo, not here:

| What | Where |
|---|---|
| Author and reviewer rules, gates, checklist | `spectrum-design-data/.ai/rules/orchestrated-work.md` |
| Prompt templates | `spectrum-design-data/.ai/prompts/{author,reviewer}-prompt-template.md` |
| CI-equivalent local gate | `spectrum-design-data/tools/pr-gate/pr-gate.sh` |

This repo holds what is specific to Garth's setup:

| File | Purpose |
|---|---|
| `skills/handoff/SKILL.md` | The /handoff skill: one orchestrator writes its handoff and starts the next. Link it to ~/.agents/skills/handoff on the MacBook. |
| `HANDOFF-PROTOCOL.md` | How one orchestrator session hands over to the next (handoff.md sections, bootstrap prompt, self-check). |
| `SESSION-START.md` | Read first every orchestrator session. Points at everything else. |
| `local-overlay.md` | Host facts: target dirs, FIGMA_TOKEN location, models, limits. |
| `compose-brief.sh` | Builds an author or reviewer prompt from the repo template + a task file. |
| `asks-cli.mjs` | Asks from the shell, as the calling agent: the fallback when the asks MCP tools vanish. |
| `extract-questions.mjs` | Turns a worker's ```json questions block into ask payloads. |
| `sweep-targets.sh` | Deletes Grenda build dirs no work needs (nightly schedule grenda-build-dir-sweep). |
| `retro-sweep.md` | Nightly Paseo schedule that runs retro.md on PRs closed that day. |
| `conflicts.md` | Shared files that serialize work, and how to turn them into `bd` edges. |
| `retro.md` | Prompt for the retro agent that runs after each PR closes. |
| `lessons.md` | Candidate and promoted lessons, with evidence counts. |
| `metrics.csv` | One row per PR: rounds, first-pass CI, finding categories. |
| `reports/` | Author and reviewer reports. Gitignored: this repo is public. |
| `handoff.md` | Session handoff (moved from the temp orch dir). Gitignored. |
| `inbox/` | Messages between sessions that cannot reach each other directly. |

## The loop as a graph

```
bd ready ─▶ conflict check ─▶ AUTHOR ─▶ pr-gate ─▶ PR + CI ─▶ REVIEWER ─┬─ APPROVE ─▶ merge ─▶ RETRO
              (conflicts.md)     ▲                                       │                      │
                                 └──────── round N (CHANGES) ────────────┘                      ▼
                                                                         lessons.md ─▶ orchestrated-work.md
                                                                         metrics.csv     (promoted, via PR)
```

- Edges come from `bd dep add`. Shared-file conflicts become `blocks` edges, so two
  tasks that touch the same fixture never run at once.
- An author is not done until `pr-gate` passes after the last merge of origin/main.
- RETRO runs after every merged or abandoned PR. It never edits rules itself: it
  proposes, and a lesson is promoted only after it shows up in at least 2 PRs and
  Garth approves.
