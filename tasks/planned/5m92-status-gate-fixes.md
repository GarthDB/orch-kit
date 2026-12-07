# 5m92 status-gate-fixes: L2 check skips deprecated components and value-only stop records
STATUS: blocked (owner decision D4 in reports/memo-5m92-exit-2026-12-07.md)
HOST: grenda
VARIANT: engine (sdk/core, owner click-merge)
CONFLICT: G4 (sdk/core/src/status.rs only); G1 per-component fixtures for avatar, floating-action-button, form-item

Goal: avatar, floating-action-button and form-item pass L2 without data changes.
Bead: 5m92.6.14 (undefer) + propose bead: "status: skip deprecated components in the L2 check".
In scope: in sdk/core/src/status.rs:128-226, (a) leave out components whose declaration has lifecycle.deprecatedIn, the same idea as SPEC-073 in #1975; (b) do not count a record with no $ref (value-only) as a collision with the record that shares its identity (avatar gradient stops 8d9e0c2d/1f7c3dd4 and the others). Unit tests in status.rs tests. Raise the baselines (UPDATE_COMPONENT_STATUS_BASELINE=1).
Out of scope: data changes, the identity gate (S7), other components.
Constraints: CARGO_BUILD_JOBS=3 NEXTEST_TEST_THREADS=3; check that no other component's level changes (diff design-data status --format json before and after).
Precedent: #1975 (SPEC-073 skips deprecated), #1951 (status report).
Stop if: (b) needs a spec definition of a value-only record; any other component's level drops.
