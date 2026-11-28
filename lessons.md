# Lessons

A candidate is promoted into `.ai/rules/orchestrated-work.md` (via a PR) when its Count
reaches 2 and Garth approves the ask. After promotion, move it to `## Promoted` with the
PR number. Keep each rule under 40 words.

Seeded 2026-11-28 from session 10 (orchestrator answers and 14 author timelines).

## Candidates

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

### L-11 pr-gate prints the failing target's errors
- Count: 1 (retro trial on #2242: the agent could not find round 1's failing step in a CI
  log full of SPEC-009 warnings). Category: env-friction.
- Proposed change (tooling, not a rule): pr-gate's summary prints, for each failed target,
  its `error` lines (up to 20) under the table, and `--log-failed`-style hints for CI.

### L-12 Point `$ref` at the token of the record's own scale or state
- Count: 2 (#2217, #2222). Category: meaning-wrong-render.
- Evidence: #2217 review H1: records `$ref` a stack-item relationship-record uuid, "inert in
  the real engine ... opaque emphasised blue"; #2222 M1: scale records `$ref` the concept id,
  "spec sheet then shows the DESKTOP value on mobile rows". Source: reviewer reports only.
- Proposed rule (Author: render changes): "Point each record's `$ref` at the token uuid of its own scale or state, not a concept or relationship-record id. Render without `--path` and open the goldens."

### L-13 No-key / no-emit test vectors must assert every step
- Count: 1 (#2223). Category: baseline-unjustified (vacuous test).
- Evidence: "`emit` is per step ... only `PageDown` is checked" (review-2223 M1).
- Proposed rule (Author: behavior contracts): "A vector asserting nothing fires needs an `expect` after every step, not only the last. Mutate: bind a key to submit and confirm the suite fails."

## Ignored rules (already in orchestrated-work.md, broken anyway)

- "Never `git stash`": 9315 "I ran `git stash` by mistake". 1 occurrence.
- "Report only commands you actually ran": 1b59 "I did not diff the list" (disclosed). OK.

- L-10 (anatomy against a reviewed decision): #2218 B4 added a `header` part changing reviewed anatomy; rule "Do not add anatomy parts against a reviewed decision". 1 occurrence.

## Not worker-caused (route to beads, not lessons)

- Stale hard-coded counts in tests (content-controls hosts===13, PR 2232).
- Changelog growth overflowing figma-spec-plugin payload (PR 2234).
- Load-sensitive timeouts: design-data-mcp AVA, design-data-glue, wasm-visual latency.
- Release PR #2200 failed CI 4 times for these.

## Promoted

Each is now in `.ai/rules/orchestrated-work.md`. If a retro finds one broken again, log it
under Ignored rules.

- L-1 Gate = pr-gate, not hand-picked commands: PR #2248, merged 2026-11-28 (f341108a9).
- L-5 Every baseline change needs a reason: PR #2248, merged 2026-11-28 (f341108a9).
- L-6 Copy the precedent exactly: PR #2248, merged 2026-11-28 (f341108a9).
- L-7 No dead or duplicate bindings: PR #2248, merged 2026-11-28 (f341108a9).
- L-8 Re-run after the final merge of main: PR #2248, merged 2026-11-28 (f341108a9).
- L-9 Report order: verdict and questions first: PR #2248, merged 2026-11-28 (f341108a9).
- L-10 Do not add anatomy parts against a reviewed decision: PR #2248, merged 2026-11-28 (f341108a9).
