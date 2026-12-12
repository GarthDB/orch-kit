# Manifest P2a-S1b: golden_dump exhaustive destructure plus a cached source closure
STATUS: ready
HOST: grenda
VARIANT: sdk
CONFLICT: G4 sdk/core/src/registry.rs and sdk/core/tests/registry_golden.rs (and the fixture) only. A P1 author (PR 2569) owns graph.rs, manifest.rs, doctor.rs, main.rs, validate/rules/mod.rs, rules.yaml, manifest.md, manifest.schema.json: touch none of them.

Goal: two low findings from the S1 review (PR 2570 merged: RegistryData::from_sources, per-registry fallback to embedded, golden over all 11 fields), fixed before S2-S4 build on it.
Bead: wbj5.4 (P2a). Not on this host.
Verified on origin/main (check): (1) `RegistryData::golden_dump()` is a `#[doc(hidden)] pub` method; nothing forces a NEW RegistryData field into the dump (no exhaustive destructure), so a later slice adding a field could skip the golden; (2) in `from_sources` the source closure is called once per map insert (about 70 times per build, the same stems repeat): S2/S3 will attach a closure that READS FILES, which would re-read the same file repeatedly.
In scope: (1) make `golden_dump` destructure `Self { ... }` exhaustively (no `..`) so adding a field is a compile error until it is dumped; add a test or comment-free proof: show that adding a dummy field to the struct in a scratch edit fails to compile, then revert; (2) resolve each stem's text ONCE per from_sources call (collect stems up front or memoize in a local map) so the closure runs at most once per stem; prove it with a test that counts closure calls (a Cell counter in the test closure) and asserts calls <= number of distinct stems; (3) everything else byte-identical: the golden fixture unchanged, `from_sources(&|_| None) == embedded()`, `validate`, `status`, `dump-legacy-keys`, `spec-sheet --all` identical base vs head.
Out of scope: carrying the handle on the graph (S2), the loader (S3), any call-site migration, the generator or registry_data.rs (unless the memoization truly needs the generated reg_text signature to change: then say so and keep it minimal), wasm, graph.rs, manifest.rs.
Constraints: no CLI bump (0.63.26 untagged-ahead, owner A43: S1-S3 do not bump), requires.cli untouched, no changeset needed unless the changeset rules require one (it is internal: check the linter and say). wasm-visual size delta measured and reported (expected 0), never raise the budget. CARGO_BUILD_JOBS=3, NEXTEST_TEST_THREADS=3. Run pr-gate on the final head and edit the PR body ONCE with the fresh `### pr-gate <sha> vs <base>` table.
Stop if: the closure-once change alters any registry output, or needs graph.rs.
