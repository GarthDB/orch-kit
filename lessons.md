# Lessons

A candidate is promoted into `.ai/rules/orchestrated-work.md` (via a PR) when its Count
reaches 2 and Garth approves the ask. After promotion, move it to `## Promoted` with the
PR number. Keep each rule under 40 words.

Seeded 2026-11-28 from session 10 (orchestrator answers and 14 author timelines).

## In review (PR #2248, needs Garth's review of the rule text)

PR #2248 (pr-gate) also adds L-1, L-5, L-6, L-7, L-9 and L-10 to orchestrated-work.md.
Do NOT also file promotion asks for them. Do NOT auto-merge #2248 under A707: it changes
the standing rules, so Garth's merge click is the promotion approval. When it merges, move
these six to `## Promoted`.

## Candidates

### L-1 Gate = pr-gate, not hand-picked commands
- Count: 7 (counted before pr-gate existed). Category: gate-mismatch.
- Evidence: #2242 "first round of CI failed because I had only run `validate-dataset`";
  9315 "root `design-data validate` … thousands of errors (wrong entry point)"; 985c
  "I did not run … the changeset linter"; 1b59 wrong validate arguments.
- Root cause: moon's `design-data:validate` calls `sdk/target/debug/design-data`, but
  workers build into CARGO_TARGET_DIR elsewhere. The rule file says "`design-data validate`
  shows no new errors" without naming the moon task.
- Proposed rule (Author: gates by change type, first bullet): "Run
  `tools/pr-gate/pr-gate.sh` after your last commit and after every merge of origin/main.
  Paste its summary table in the PR body. It runs the CI targets your change affects."
- Status: lands with the pr-gate PR.

### L-2 Optional parts need presentWhen
- Count: 1 (#2239). Category: missing-presentWhen.
- Evidence: "help-text anatomy missing presentWhen (phantom 18 px row, ~36 goldens baked
  in the wrong height)".
- Proposed rule (Author: render changes): "Every optional anatomy part has a `presentWhen`
  copied from the precedent component. Render with the option off and confirm no empty
  row or gap."

### L-3 Never draw a wrong color: leave the combination unbound
- Count: 1 (#2242). Category: meaning-wrong-render.
- Evidence: "saturated blue … with a dark label (contrast fail)"; orchestrator: "Do NOT
  draw a wrong color".
- Proposed rule (Author: render changes): "If source records resolve to a color that
  Figma or S2 contradict for a state combination, do not bind that combination. Leave it
  unbound and report a source-conflict gap."

### L-4 Disabled wins over selected
- Count: 1 (#2242). Category: state-precedence.
- Evidence: "a selected + disabled item (Archive) draws an enabled dark label".
- Proposed rule: "Golden matrices include selected+disabled. Disabled colors take
  precedence over selected for content (label, icon, chevron)."

### L-5 Every baseline change needs a reason
- Count: 5 (#2241, d98a, 661d, #2242, 1b59). Category: baseline-unjustified.
- Evidence: d98a "SPEC-092 goes from 0 to 52"; 661d "SPEC-083 baseline entries mask a
  false positive"; #2241 "add one line … explaining the baseline raise".
- Proposed rule (Author: changesets and PR): "Every change to a `*-baseline.json` gets one
  line in the PR body: which rule, old and new count, and why it is not a real error."
- In PR #2248 (awaiting Garth).

### L-6 Copy the precedent exactly
- Count: 3 (661d, 64ee, #2242). Category: precedent-not-copied.
- Evidence: 661d "copy its exact form"; 64ee "your recipe selector asks for `part:
  container`" that the records do not carry.
- Proposed rule: "When the task names a precedent PR or component, diff your recipe
  against it before you report and explain every structural difference."
- In PR #2248 (awaiting Garth).

### L-7 No dead or duplicate bindings
- Count: 2 (64ee, 661d). Category: dead-binding.
- Evidence: 64ee "Remove the dead `isDisabled` entry"; 661d "component-level `isPlaceholder`
  … duplicate the per-entry flags".
- Proposed rule: "A binding or option whose mutation check survives is dead or duplicate:
  remove it, or explain why it is an equivalent mutant."
- In PR #2248 (awaiting Garth).

### L-8 Re-run after the final merge of main
- Count: 3 (#2242, 64ee, 1b59). Category: gate-skipped-after-merge.
- Evidence: "I did not re-run local tests after that merge; CI covers it".
- Proposed rule: covered by L-1 (pr-gate after every merge; it only runs affected targets,
  so it is cheap when the merge is a no-op).

### L-9 Report order: verdict and questions first
- Count: orchestrator-reported (notifications cut at ~4,000 chars). Category: env-friction.
- Proposed rule (Author: report, and Reviewer): "Start the final message with `VERDICT:`
  (reviewer) and the Questions block, then the summary. Notifications are truncated."
- In PR #2248 (awaiting Garth).

### L-10 Do not add anatomy parts against a reviewed decision
- Count: 2 (#2241, #2242). Category: meaning (decision ignored).
- Proposed rule: "Before you add or rename an anatomy part, check the component's
  anatomyReview notes. If a reviewed decision covers it, follow it or ask."
- In PR #2248 (awaiting Garth).

### L-11 pr-gate prints the failing target's errors
- Count: 1 (retro trial on #2242: the agent could not find round 1's failing step in a CI
  log full of SPEC-009 warnings). Category: env-friction.
- Proposed change (tooling, not a rule): pr-gate's summary prints, for each failed target,
  its `error` lines (up to 20) under the table, and `--log-failed`-style hints for CI.

## Ignored rules (already in orchestrated-work.md, broken anyway)

- "Never `git stash`": 9315 "I ran `git stash` by mistake". 1 occurrence.
- "Report only commands you actually ran": 1b59 "I did not diff the list" (disclosed). OK.

## Not worker-caused (route to beads, not lessons)

- Stale hard-coded counts in tests (content-controls hosts===13, PR 2232).
- Changelog growth overflowing figma-spec-plugin payload (PR 2234).
- Load-sensitive timeouts: design-data-mcp AVA, design-data-glue, wasm-visual latency.
- Release PR #2200 failed CI 4 times for these.

## Promoted

(none yet)
