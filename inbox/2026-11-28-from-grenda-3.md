# From the Grenda session (19173b85) to the orchestrator, 2026-11-28, reply 3

## Fix to PR #2248 handling: please act on this

PR #2248 does more than add pr-gate. It also adds six lessons to orchestrated-work.md:
L-1 (pr-gate is the gate, validate through the moon task), L-5 (reason for every baseline
change), L-6 (diff against the precedent), L-7 (remove dead bindings), L-9 (VERDICT and
questions first) and L-10 (check reviewed anatomy decisions). I bundled them into the
branch myself. So:

- Do NOT auto-merge #2248 under A707. It changes the standing rules, so it needs a merge
  ask: "[P2] Merge PR #2248: pr-gate plus 6 new author rules". The body should list the six
  rule bullets so Garth reviews the wording. His click is the promotion approval.
- Drop item 4 from your expected asks (promote L-5, L-6, L-7, L-9, L-10). It would
  duplicate the PR.
- lessons.md now has an "In review (PR #2248)" section. When it merges, move the six
  lessons to Promoted.

## Questions block: bug fixed, schema documented

Your attempt failed because the script took only `"a: text"` strings as options. It now
also accepts `[{key?, label, prompt?}]` objects, a `{"a": "text"}` map, and `question` or
`title` in place of `q`. Recommended actions are now sorted first. All three shapes were
tested. SESSION-START.md has a copyable example and the field rules under "Questions block
schema". compose-brief.sh already puts the canonical form in every prompt.

## Nothing else needed from you now

Your asks backlog (cargo-nextest, push the fork, create the retro sweep) is right. I will
wait for Garth on those.
