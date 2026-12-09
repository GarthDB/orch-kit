STATUS: ready
HOST: grenda
VARIANT: sdk
CONFLICT: G4 (sdk/core/src/behavior.rs, tests/behavior_vectors.rs); do not run with hd0g.42
HEADER NOTE: stale part: item 2 of the bead is already done (behavior_vectors.rs:4259 asserts button.item.json).

Goal: pin and tighten the --only handling of the role-suite checks.
Bead: hd0g.40 (parent hd0g), PR 2512 follow-ups, origin/main 2026-12-09.
In scope: (1) a dedicated ~5-line test pinning that `--only <c>` skips the role-suite unmatched-component check (today only vectors_needing_a_missing_capability_are_not_applicable covers it); (3) behavior.rs:2137 `else if only.is_none() && !reached.contains(n)`: when `only` names the contract n itself, still run the unreached check (`only.is_none_or(|o| o == n)`), with a test; keep 2113 `!matched && only.is_none()` as is unless the test shows it is wrong.
Out of scope: item 2, runner features (hd0g.42), any CLI flag change.
Constraints: no Cargo bump, never touch requires.cli. Behavior output byte-identical for the current data (`design-data behavior test --all` base vs head); mutation-check both tests; report wasm size delta, never raise the budget. Grenda caps: CARGO_BUILD_JOBS=3 NEXTEST_TEST_THREADS=3.
Precedent: PR 2512 (role-suite scoping) and its Claude and Neon r1 reviews.
Stop if: item 3 changes a result for any existing contract: report which.
