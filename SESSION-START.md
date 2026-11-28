# Orchestrator: session start

Do these in order at the start of every session, before spawning anyone.

1. `git -C ~/orch-kit pull --ff-only`.
2. Read, from origin/main of spectrum-design-data (`git show origin/main:<path>`):
   - `.ai/rules/orchestrated-work.md`: the standing author and reviewer rules. Do NOT
     retype these into prompts. Workers read the file from their own worktree.
   - `.ai/prompts/author-prompt-template.md` and `reviewer-prompt-template.md`.
3. Read `~/orch-kit/local-overlay.md`, `conflicts.md`, and the `## Promoted` and
   `## Candidates` sections of `lessons.md`.
4. Read the top of `~/orch-kit/handoff.md`.
5. `bd ready`, then check every pair of tasks you plan to run in parallel against
   `conflicts.md` before you spawn.

## Composing prompts

Use `~/orch-kit/compose-brief.sh` (see its header). The prompt carries only the task
paragraph, parameters and the variant line. All standing rules come from the repo file.
If a rule is missing from `orchestrated-work.md`, the fix is a PR to that file, not a
longer prompt.

## Spawning

- `compose-brief.sh` prints the prompt on stdout and a `labels:` JSON on stderr. Pass that
  JSON as `labels` to create_agent. It keeps `role=worker` (the Asks fork gives those agents
  no asks MCP) and adds `orch.role`, `orch.kind`, `orch.slug`, `orch.round`, `orch.pr` and
  `orch.bead`. When a PR number is known, update_agent the author's `orch.pr`.
- To find a PR's agents later: `paseo ls -g -a --label orch.pr=<n> -q`. The CLI filters
  labels; the MCP list_agents does not.

## When an author or reviewer finishes

- Pipe its final message into `node ~/orch-kit/extract-questions.mjs --pr <n> --agent <id>`.
  It prints one ask payload per question (exit 1 on a missing or invalid block: send the
  agent one line asking it to fix the block). File each payload with ask_create and record
  the answer in the bead notes in the same turn.

### Questions block schema (copy this example)

Workers emit it FIRST in the final message (reviewers: right after `VERDICT:`). `[]` when
there are no questions. compose-brief.sh already puts this in every prompt.

    ```json questions
    [
      {
        "q": "Should a nested item reset flags its entry leaves unset?",
        "options": ["a: keep, entries write explicit false", "b: engine fix in sdk/"],
        "recommend": "b",
        "blocks": ["p6ga.60"],
        "if_unanswered": "a",
        "evidence": "tree-view golden nested-single, PR 2242",
        "kind": "decision"
      }
    ]
    ```

- `options`: 2 to 4 strings, each `"<key>: <text>"`. The parser also accepts
  `[{key?, label}]` objects and a `{"a": "text"}` map, and `question` or `title` in place of `q`.
- `recommend` and `if_unanswered` are option keys. `kind` is `decision`, `followup` or
  `source-conflict`. A source-conflict becomes a followup ask, and you file the gap bead.
- Output: actions come with the recommended option first. A decision with fewer than 2
  options becomes a followup with one send action.

## After each PR closes (merged, or abandoned)

The nightly `orch-retro-sweep` schedule (`retro-sweep.md`) does steps 1, 2 and 4 below.
Do them by hand only if the schedule is not set up or a PR needs a same-day retro.

1. Append a row to `metrics.csv`.
2. Spawn the retro agent with `retro.md` (Sonnet, read-only on the repo, writes only in
   `~/orch-kit`). Fold its candidate lessons into `lessons.md`.
3. When a candidate reaches 2 PRs of evidence, file one ask: "Promote lesson L-N into
   orchestrated-work.md?" with the exact proposed text. On approval, a quick-fix author
   opens the PR to the rule file.
4. Commit and push `~/orch-kit` (metrics, lessons, conflicts; never reports).

## Reports

Authors and reviewers write reports to `~/orch-kit/reports/<pr>-<role>-r<round>.md`.
That directory is gitignored because this repo is PUBLIC: reports can contain Figma
comparisons and unreleased design data. Never commit them. To give a Grenda author a
reviewer's findings, paste them into the round message (as today) or use a private channel.

Put `VERDICT:` and `Questions for Garth` at the TOP of every report and every final
message. Notifications are cut at about 4,000 characters, and the end gets lost.
