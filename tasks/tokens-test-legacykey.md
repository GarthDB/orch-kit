# Fix: packages/tokens tests broken on main by the legacyKey pin removals

Goal: `moon run tokens:test` (pnpm --filter @adobe/spectrum-tokens test) passes on main again.
Bead: spectrum-design-data-p6ga.21.24.12 (claim it; it asked whether the failure is pre-existing on main: it is).
Why now: it blocks PR 2359 (S5, sdk/wasm-behavior), which edits .moon/workspace.yml and so makes CI run every task; main's own CI doesn't run tokens:test because nothing there marks it affected.

Evidence from the S5 author: on a clean origin/main worktree, tokens:test fails sizeRefinements (15 tests) and checkComponentProps (1 test). The tests look up `name.legacyKey` on canonical token records, but PRs #2190 and #2197 removed the redundant live legacyKey pins (bd memory: 5m92.42 deleted ~358 redundant pins with byte-identical legacy output; legacy names are now derived, see 5m92.43.2 extract_legacy_key / token_label).

In scope: the failing tests in packages/tokens/test (and only test helpers they use). Make them find tokens by their derived legacy name the way the product does now (reuse the existing derivation: the legacy output files in packages/tokens, or the same helper the legacy generator / verifyLegacyOutput uses), not by re-adding pins. Keep every assertion's intent; do not delete tests to go green. If an assertion is genuinely obsolete after the pin removal, say which and why in the PR body.
Out of scope: any data change in packages/design-data (no re-pinning), sdk/ code, the legacy output files themselves.
Constraints: data/test-only PR (no sdk/ change, no Cargo bump, never touch requires.cli). Changeset: none unless a published package's behavior changes (tests only: none). Run tokens:test and tokens:verifyLegacyOutput. MacBook load rule: one heavy job at a time, wait while the 1-minute load is above 10. No render-compare needed (say so).
Stop if: the failures show real legacy-output drift (a token's legacy name or value actually changed), not just the lookup: report which tokens.
