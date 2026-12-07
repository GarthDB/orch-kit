# 5m92 identity-gate-error: the identity check becomes an error at zero
STATUS: blocked (after status-gate-fixes, select-box-content-color, date-picker-contexts, card-type-color; owner decision D3)
HOST: grenda
VARIANT: engine/test (owner click-merge)
CONFLICT: G4 (sdk/core tests or validate rules); G5 only if implemented as a CLI-visible rule

Goal: any live, non-deprecated component that fails L2 fails CI.
Bead: propose bead: "Identity check is an error at zero: every live component passes L2" (parent 5m92.6).
In scope (recommended D3): in sdk/core/tests/component_status_baseline.rs, assert checks[1] (L2) for every component status_report returns, with a message naming the component and the failing counts. Alternative if the owner picks a rule: a new SPEC rule (error) in rules.yaml, the spec and sdk/core/src/validate/rules/, plus conformance cases.
Out of scope: L3/L4 gates, the SPEC-128 attribute rule severity.
Constraints: design-data status shows 0 components with checks[1] false on main before opening the PR.
Precedent: #1951 (ratchet), spec062.rs:72 (per-component error).
Stop if: any component still fails L2.
