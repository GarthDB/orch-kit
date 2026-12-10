STATUS: ready (queue behind the data slices; report-first)
HOST: macbook (read-only first) then grenda for any fix that needs timing
VARIANT: sdk for any fix; the audit itself is read-only

Goal: find and fix wall-clock assertions that flake on loaded runners (they ejected PR 2508 from the merge queue and failed pr-gate on PRs 2526 and 2528).
In scope: (1) list every test with a wall-clock or latency assertion (start with sdk-wasm-visual `a scene solves within its latency budget` in sdk/ ... and the design-data-mcp AVA timeouts, bead 8no8: check the last ~30 CI runs for 'Timed out while running tests' and the longest silent gap); (2) for each, say whether it should be a gating test, a quiet-job test (bead mehl) or a measured-not-asserted benchmark; (3) propose changes with the measured numbers (host load, CI runner times from run history); fix only the clear ones in separate small PRs.
Out of scope: loosening any budget (never), changing the wasm size budget.
Constraints: no assertion weakened without an owner decision (file a question); report the current CI timing of the latency test in the rust-integration job (rustci-2) which was never measured.
Stop if: a fix needs a budget change.
