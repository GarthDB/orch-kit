STATUS: ready (tiny tooling PR)
HOST: macbook
VARIANT: quick-fix
CONFLICT: tools/pr-gate/pr-gate.sh only

Goal: pr-gate stops false-failing the wasm-visual scene-latency test on loaded hosts (owner A33 b, 2026-12-09, bead g3fn).
Evidence: sdk/wasm-visual/test/budget.test.mjs:47 has MAX_SCENE_MS = process.env.CI ? 4 : 0.2. CI already uses 4 ms; locally 0.2 ms. The flake audit (~/orch-kit/reports/flake-audit-2026-12-09.md) found CI latencies 0.46-0.99 ms in the rust-integration job (about 4x under the CI budget), no failures in the last 30 runs; local pr-gate fails this test on any loaded host.
In scope: make tools/pr-gate/pr-gate.sh run that test with CI=1 (only for the sdk-wasm-visual:test target or the task that runs budget.test.mjs, not the whole gate environment, so other CI-conditional behaviour does not change); say in the output/summary when it ran with the CI budget; update the pr-gate selftest (tools/pr-gate selftest, 64 cases today) with a case for it; update tools/pr-gate docs/README if they mention the latency test; changeset only if the tools/pr-gate package requires one (check .ai/rules/changesets.md).
Out of scope: changing any budget (never), moving the test (bead mehl), other tests.
Constraints: nothing is loosened in CI; run pr-gate selftest (all pass) and pr-gate itself on the branch; paste the table in the PR body under '### pr-gate <sha> vs <base>'; NEVER git stash.
Stop if: the test is not run through a task pr-gate can set an env var on (report where).
