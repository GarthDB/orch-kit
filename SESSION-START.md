# Orchestrator: session start

Do these in order at the start of every session, before spawning anyone.

1. Sync and identify yourself:
   - `git -C ~/orch-kit pull --ff-only` and `(cd ~/orch-kit && bd dolt pull)` (orch-kit's
     own beads, prefix `orch`; first time on this host:
     `bd init --remote git+ssh://git@github.com/GarthDB/orch-kit.git -p orch --non-interactive`).
   - update_agent your own id: labels `{"orch.role": "orchestrator"}`, title
     "Orchestrator session N". Scheduled agents and other hosts find you by that label;
     session ids change, so nothing hard-codes them.
   - If the previous session is still running, it hands off to you (HANDOFF-PROTOCOL.md); do not
     start work it still owns.
   - You retire the previous session by AGENT id only, never by workspace (HANDOFF-PROTOCOL.md,
     "Archiving the old session"). Start scoping-memo agents in their own workspace, not the
     Orchestrator one.
2. Read, from origin/main of spectrum-design-data (`git show origin/main:<path>`, never the
   stale shared checkout):
   - `.ai/rules/orchestrated-work.md`: the standing author and reviewer rules. Do NOT
     retype these into prompts. Workers read the file from their own worktree.
   - `.ai/prompts/author-prompt-template.md` and `reviewer-prompt-template.md`.
3. Read `~/orch-kit/local-overlay.md` (hosts, capacity and CPU caps, schedules, merge
   policy), `conflicts.md`, and the `## Promoted` and `## Candidates` sections of `lessons.md`.
4. Read `~/orch-kit/handoff.md` (written by the previous session; HANDOFF-PROTOCOL.md says what is in it).
5. Health checks; report a failure in your first message to Garth:
   - asks: `asks_ask_list`. If the tools are missing, use `node ~/orch-kit/asks-cli.mjs`
     (section below) and keep going.
   - Grenda: `paseo --host "$PASEO_REMOTE_PAIR_URL" status` (env from `~/.paseo-remote.env`,
     never printed) answers. If not, Grenda is probably overloaded: start nothing there until
     it answers.
   - schedules: `orch-retro-sweep` on the MacBook and `grenda-build-dir-sweep` on Grenda both
     show as active (`paseo schedule ls`, with `--host` for Grenda), and their last runs
     succeeded (`paseo schedule logs <id>`).
   - There is NO Claude session on Grenda to do cleanup or fixes for you. Cleanup goes through
     the authors and the Grenda schedule (After each PR closes, step 5).
6. Count running authors per host (`paseo ls -g` and the same with `--host`), then fill to
   capacity from `bd ready` (next section), checking each start against `conflicts.md`.

## Grooming and planning: model metadata on every planned bead (2026-12-14)

When you groom or plan a bead (writing its slices, a task file, or choosing the next start), set its
run recommendation as bead metadata, so a handoff or a fresh session does not lose it:

    bd update <id> --set-metadata orch.variant=sdk|data|quick-fix \
      --set-metadata orch.host=grenda|local \
      --set-metadata orch.profile=sonnet|haiku|opus-plan \
      --set-metadata orch.reviewer=sonnet|haiku \
      [--set-metadata orch.brief=tasks/<slug>.md] [--set-metadata orch.note="..."]

- Defaults: engine, spec and anything judged: `sonnet` author and `sonnet` reviewer. Mechanical work
  (data regeneration, file moves, one-line fix rounds, tooling-only config): `haiku`. Haiku reviewer
  is a trial for data-only and tooling-only PRs; engine and spec PRs keep a Sonnet reviewer.
- `opus-plan` only for memos the owner asked for. Spikes are `sonnet`, read-only.
- Find work by recommendation: `bd list --metadata-field orch.profile=haiku`, or
  `bd list --has-metadata-key orch.profile --status open`.
- Use `--append-notes`, never `--notes` (it replaces the existing notes).
- When you start the author, read the metadata first (`bd show <id> --json`) and use it for the
  profile, host and variant; change it on the bead if you override it, with a reason in `orch.note`.
- Jira sync: not verified whether metadata reaches Jira; do not rely on it there.

## Fill to capacity (standing rule, 2026-11-28)

Keep every author slot busy: up to 4 authors on Grenda and 3 on the MacBook (see
local-overlay.md). Whenever an agent finishes, or you wake for any reason, count the running
authors per host and start the next ready beads until each host is full. Do not wait for a
previous review, merge or ask to land before starting unrelated work.

- Pick from `bd ready` by priority (P1 epics first), skipping beads whose files overlap an
  open PR or a running author (conflicts.md groups, plus the files the task names).
- Engine work is serial PER SOURCE FILE, not globally: two sdk/core slices may run at once if
  they edit different files (for example visual.rs and behavior.rs).
- Placement: Figma or data and recipe work on the MacBook (HOST=local), engine and heavy Rust
  on Grenda (HOST=grenda).
- A slice blocked on a decision parks (WIP branch, bead note, dependency edge) and frees its
  slot; it does not hold the slot while waiting.
- If you cannot brief fast enough, that is the bottleneck: brief several task files at once
  (tasks/<slug>.md) and start them together.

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
- Start every author with `~/orch-kit/start-author.sh <bead> <local|grenda> <branch> <prompt-file> "<title>" [haiku|sonnet]`
  (2026-12-16): it refuses a closed bead, claims it (`bd update --claim`), starts the Worker author in a new
  worktree off origin/main with labels (role=worker, orch.role=author, orch.bead), appends the agent id to the
  bead notes, and reopens the bead if the agent fails to start. Do not start authors by hand. It prints the agent id.
  CLI-started agents send no finish notice: check them at every wake. On merge `bd close <id>`; if an author is
  abandoned, `bd update <id> --status open`. Each row of `bd list --status in_progress` needs a running or idle author.
- `watch-authors.py` (launchd com.garthdb.orch-watch-authors, every 10 min, no model; expires itself 2026-12-18 18:00) starts a Sonnet round-1 reviewer for every idle author whose open PR has never had one, and logs to reports/watch-authors.log. Read the log at each wake; it never messages you. Round 2+ and hand-tuned engine focus stay manual. Test: `python3 watch-authors.py --ignore-reviewed` (dry run).
- To find a PR's agents later: `paseo ls -g -a --label orch.pr=<n> -q`. The CLI filters
  labels; the MCP list_agents does not.

## When the asks tools are missing

The Asks fork attaches its MCP tools only at session open, so a session can lose them.
Do not stop or hand off for that. Use the shell, which calls the same plugin as you:

    node ~/orch-kit/asks-cli.mjs ask_list '{"scope":"mine"}'
    node ~/orch-kit/asks-cli.mjs ask_create '{"kind":"decision","title":"[P2] ...","actions":[...]}'
    node ~/orch-kit/asks-cli.mjs ask_resolve '{"id":"A812"}'

It uses your `PASEO_AGENT_ID`, so the asks are yours and the answers come back to you as
[asks] messages. It works only on the MacBook, where the plugin runs.

## When an author or reviewer finishes

- Save its full final message (from `paseo_get_agent_activity`, limit 1, or the notification
  plus the rest) to `~/orch-kit/reports/<pr>-<role>-r<N>.md`, and each round message you
  send to `<pr>-orchestrator-r<N>-message.md`. The retro reads these files first: closed
  opencode agents' timelines often cannot be read later (first sweep, 2026-11-28).

- File its questions in one step: put its final message (from `paseo_get_agent_activity`,
  limit 1) in a file, then
  `node ~/orch-kit/extract-questions.mjs --pr <n> --agent <id> < msg.txt | node ~/orch-kit/asks-cli.mjs create-many`.
  The extractor exits 1 on a missing or invalid block: send the agent one line asking it to
  fix the block. Each payload is a valid ask_create input (checked against the fork's zod
  schema). Record each answer in the bead notes when it arrives.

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
5. Cleanup, in this order, when a PR merges or is abandoned:
   a. Send its author (if it is not archived) exactly: "PR merged: clean up". Its brief tells it
      to delete its own CARGO_TARGET_DIR and scratch and report the GB freed. Wait for that
      one-line reply (one turn).
   b. Then archive its workspace (removes the worktree and archives its agents). NEVER the shared
      Orchestrator workspace or any workspace containing your own agent (HANDOFF-PROTOCOL.md,
      "Archiving the old session"); check the cwd first. MacBook
      `paseo_archive_workspace <wks>`; Grenda `paseo --host "$PASEO_REMOTE_PAIR_URL" workspace
      archive <wks>`.
   c. If the author was already archived, MacBook: `rm -rf ~/sdd-targets/<slug>` (exact path).
      Grenda: leave it; the nightly Grenda build-dir sweep (`sweep-targets.sh`) deletes dirs
      whose worktree is gone. Never depend on the Grenda Claude session for cleanup.

## Reports

Authors and reviewers write reports to `~/orch-kit/reports/<pr>-<role>-r<round>.md`.
That directory is gitignored because this repo is PUBLIC: reports can contain Figma
comparisons and unreleased design data. Never commit them. To give a Grenda author a
reviewer's findings, paste them into the round message (as today) or use a private channel.

Put `VERDICT:` and `Questions for Garth` at the TOP of every report and every final
message. Notifications are cut at about 4,000 characters, and the end gets lost.
