## Goal
Cut the `Rust` check's critical path from 15–20 min to about 8–10 min. Run `sdk:test` as 4 nextest hash partitions on parallel runners, with the required check `Rust` unchanged in name and meaning.

## Bead
TBD: create under the CI/infra epic (`bd create --parent <ci epic> --title "Shard sdk:test across 4 nextest partitions"`).

## In scope
- `.github/workflows/ci.yml`:
  - Rename the existing `rust` job's display name (for example `Rust (build, lint, tools)`) and remove `sdk:test` from what it runs.
  - Add a `rust-test` matrix job (`shard: [1,2,3,4]`) with the same setup steps (toolchain, lld, nextest, rust-cache with the same `shared-key` and `save-if: false`, moon) that runs the sdk tests with `--partition hash:${{ matrix.shard }}/4`, only when moon says `sdk:test` is affected (or always, if that keeps it simpler; record the choice).
  - Add an aggregator job with `name: Rust`, `needs: [rust-build, rust-test]`, `if: always()`, that fails unless every needed result is `success` (or `skipped` only where intended).
- A moon-native way to pass the partition: for example an `sdk:test-shard` task whose args read an env var, or `moon run sdk:test -- --partition …`. Keep `sdk:test` as is for local use and pr-gate.
- `.github/ci-targets.json` and `check-ci-coverage.mjs` stay green (the new task is listed or excluded).
- `.config/nextest.toml` (or `sdk/.config/nextest.toml`) with `[profile.ci]`: `fail-fast = false` and JUnit output. Optional.

## Out of scope
- Moving the node tasks out (rustci-2), changing any test, changing the toolchain, changing branch protection or rulesets, larger runners.

## Constraints
- Required check `Rust` must still mean "all Rust CI targets passed" on pull_request and merge_group, and it must fail if any shard fails or is cancelled.
- moon stays the task runner. pr-gate (`tools/pr-gate`) must keep working (`bash tools/pr-gate/test.sh`).
- No cache saves from PR jobs. Conventional commit and a changeset only if the repo requires one for CI changes.

## Precedent
- The current single `rust` job and `rust-cache-warm.yml` (same setup steps).
- nextest partitioning: https://nexte.st/docs/ci-features/partitioning/
- Memo: `~/orch-kit/reports/memo-rust-ci-performance-2026-12-09.md`

## Stop if
- moon cannot pass the partition without changing `sdk:test` semantics for local runs.
- Total test count across shards ≠ the count from an unsharded run (about 3232). Compare the nextest "Starting N tests" lines summed over shards.
- The aggregator can show green while a shard failed, was skipped or was cancelled.
- The PR needs a branch-protection change: that is an owner decision, so ask the orchestrator.

## Update 2026-12-09 (orchestrator)
Owner decisions (A37): 4 shards on standard GitHub-hosted runners (free for a public repo), `Rust` stays the single required check, the merge_group run keeps the same shape, no budget touched. Proof needed in the PR body: (1) before/after timings from the PR's own CI runs (push the PR, then read at least 3 runs: compare to the baseline table in the memo: Rust 14-20 min; use `gh run view <id> --json jobs` per-job durations; if fewer than 3 runs exist, push empty-diff reruns via `gh run rerun`, not new commits); (2) the sum of the nextest 'Starting N tests' lines over the 4 shards equals the unsharded count (about 3,232) and every test runs exactly once (show the counts per shard); (3) a failing-shard demonstration: in a throwaway draft PR or a scratch branch (never on this PR) make one test fail in one shard and show the `Rust` aggregator goes red (and for a cancelled or skipped shard); (4) `Rust` required check name unchanged: show `gh api repos/adobe/spectrum-design-data/rulesets` or branch protection names the check `Rust` and the new aggregator job's name matches exactly (including the workflow name prefix if any). Do NOT edit branch protection or rulesets. CI-only changes cannot be fully tested locally: use act only if cheap, otherwise rely on the PR runs; the pr-gate run still applies (`bash tools/pr-gate/test.sh` and tools/pr-gate/pr-gate.sh). Reviewers: Claude + Neon in parallel, owner click.
