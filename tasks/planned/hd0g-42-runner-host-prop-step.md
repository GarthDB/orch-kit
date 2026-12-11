STATUS: needs-decision
HOST: grenda
VARIANT: sdk
CONFLICT: G4 (sdk/core/src/behavior.rs, behavior/session.rs), G5 (CLI-visible, check tag before bump); spec text = owner click

# Runner: assertable host-prop step and composed-session expectation (hd0g.42)

Goal: a behavior vector can close a composite (coach-mark) while its composed session is open, and can assert that `in: <alias>` or a `composed` expectation on a closed session is refused, instead of the vector failing.
Bead: spectrum-design-data-hd0g.42 (parent hd0g; source PR 2518 review). Bead: none on Grenda, this text is the brief.

Decision needed before start (recommended: A). Pick one:
- A (recommended): add a `set` step key that sets a host prop/state (e.g. `set: {isOpen: false}`), plus an `expectError` form on a step that names the refusal. Smallest change to the schema step shape.
- B: only the expect-failure form, no host-prop step; coach-mark stays unsteppable.

In scope: behavior.schema.json step + expect definitions, runner in sdk/core/src/behavior.rs (step execution near the `composed` handling ~line 1364, session.rs composed_session), spec text in the behavior spec, one coach-mark vector in packages/design-data/behaviors/coach-mark.json that closes the host with the menu open, schema test packages/design-data/scripts/behavior-composition-schema.test.mjs, a mutation test per new branch.
Out of scope: spec-sheet generator (hd0g.41), press-intent migration (PR 2557), other contracts.
Constraints: new rules registered in default_rules() with a disable-fails test; wasm-visual size delta reported, budget not raised; changeset for spec + cli; no requires.cli change.
Precedent: PR 2518 (coach-mark composes menu, source of this gap); composes/in: alias runner work, files sdk/core/tests/behavior_composition.rs and behavior_vectors.rs; replay PR 2365 (runner refactor, replay skips Status::Fail: do not repeat that bug).
Stop if: the change alters trace output of any existing vector (cli_behavior_trace.rs goldens must be byte-identical), or it needs a second engine file another author holds (visual wrapping-row author is in visual.rs only).
