# Focus rule (owner decision 2026-12-06, asks A1, A2, A3)

Why: backlog grew about 120 beads a week (created 150 to 360 a week, closed 90 to 250) while
the roadmap never shrank. We close plenty; we create faster.

## 1. Two epics only

Author agents start only on beads under these epics until each meets its exit criterion:

- `spectrum-design-data-hd0g` Behavior contract rollout (exit: see the epic notes)
- `spectrum-design-data-5m92` Structured data system (exit: see the epic notes)

Everything else (other epics, p6ga, qkj5, ohs0, vyjw, 9fe ...) waits. Exceptions: a fix for
main CI, a release step, a security issue, or a bead the owner names in an ask.

## 2. Intake

A new finding (review nit, author follow-up, gap, idea) becomes roadmap work ONLY if it blocks
a focus epic's exit criterion. Otherwise file it, one bead per finding as before, with:

    bd create --priority 4 --label triage --defer 2027-01-15 ...

Do not give it a parent in a focus epic (it would inflate the epic's "left" count). Reviewers
and authors put such findings in their report as "Triage findings"; the orchestrator files them.
The gaps epic qkj5 is a log, not a roadmap row: findings still go under it, always with label
`triage`.

## 3. Weekly numbers

Every Sunday the orchestrator reports: created, closed, net (goal: net below zero), open under
hd0g, open under 5m92. A positive net two weeks running means tighten the intake rule.

## 4. Weekly triage and decision session

Once a week (Monday), the orchestrator reviews label `triage` beads: close, merge into a focus
epic bead, or leave deferred. It also files the top 15 `needs-decision` beads, ranked by what
they unblock in hd0g and 5m92, as asks with recommendations: that is the owner's 45-minute
decision session. Decisions under the focus epics come first.

## 5. Bulk defer record

On 2026-12-06 the open P3/P4 beads untouched since 2026-11-22 (outside the focus epics'
exit lists) were deferred to 2027-01-15 with label `triage`. List and undo command:
`~/orch-kit/reports/bulk-defer-2026-12-06.txt` (`xargs bd undefer < that file`).

## 6. Trigger

Paseo schedule `orch-weekly-focus` (Mondays 08:00 America/Denver) messages the orchestrator
with sections 3 and 4 of this file: created/closed/net for the last 7 days, open under hd0g and
5m92, triage review, and the top 15 `needs-decision` beads as asks. Prompt is in
`weekly-focus-prompt.txt`.
