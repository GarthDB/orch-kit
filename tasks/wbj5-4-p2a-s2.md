# Manifest P2a-S2: carry the registry handle on the graph; migrate production call sites
STATUS: blocked on PR 2569 (P1) merging; then ready
HOST: grenda
VARIANT: sdk
CONFLICT: G4, many files, runs ALONE (no other engine slice). Starts from origin/main AFTER 2569 merges (it needs a one-line field in graph.rs and the main.rs:2516 site, both P1 territory).

Goal: today validation rules read `RegistryData::embedded()`. Put an `Arc<RegistryData>` (default = embedded) on the loaded graph/dataset result, make run_rules read `graph.registry()` (the one seam, `ValidationContext.registry` built in `run_rules`, validate/rules/mod.rs), and migrate the ~25 production sites (core: naming.rs, status.rs, behavior.rs, context_*.rs, anatomy_suggest.rs, authoring/session.rs; CLI main.rs:2516; 3 plugins; TUI 5; wasm/src/registry.rs) module by module as separate commits. Test-only `embedded()` sites stay. Behaviour-neutral: the default stays embedded.
Bead: wbj5.4 (P2a, slice S2). Not on this host.
Read first: ~/orch-kit/reports/spike-p2a-runtime-registry-2026-12-11.md (section on S2: only the handle placement is hard; keep wasm on embedded as its only source; leave wasm-behavior and its parity test alone, but RUN wasm-behavior/test/parity.test.mjs). The S1/S1b code is merged (RegistryData::from_sources, golden over all 11 fields, exhaustive golden_dump, memoised source closure). The graph.rs:1604 platform-extensions crosswalk call stays for P2b unless the handle makes it trivial.
Prove: sdk/core/tests/registry_golden.rs unchanged; `validate`, `status`, `naming`, `spec-sheet --all`, `dump-legacy-keys` byte-identical base vs head; `render-compare --changed` (engine-adjacent); `cargo test --workspace`; wasm-visual size delta reported (budget 528,000 raw / 201,100 gzip, never raise). Carry the S1 review nits: the memo caches None too (document it), no behaviour change.
Constraints: no CLI bump (0.63.26 untagged-ahead, A43: the bump belongs to S4); requires.cli untouched; CARGO_BUILD_JOBS=3 NEXTEST_TEST_THREADS=3, render-compare --jobs 2. pr-gate on the final head, one body edit.
Stop if: the handle needs a public API break outside sdk/, or any output byte changes.
