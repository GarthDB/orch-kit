# rustci-4: Measure a dev-profile opt-level for the workspace crates

STATUS: ready after PR 2530 (rustci-3) merges; run on a quiet host (timings)
HOST: grenda (only when no other build agent is running) or macbook idle
VARIANT: sdk (Cargo.toml profile only; no CLI-visible change, no bump)

## Goal
Owner A11 a. Lower summed nextest time and per-shard wall time by testing `[profile.dev.package.<crate>] opt-level` 1 and 2 for sdk/core and sdk/cli (and other workspace crates that dominate), keeping the existing `"*"` opt-level=2 precedent for dependencies.

## In scope
- sdk/Cargo.toml profile entries; measure before/after with `cargo nextest run --workspace` (same host, quiet, 3 runs each), plus build time and target dir size; report CI JUnit timings of the four shards if CI numbers are available.
- Keep the change only if the net (build + test) wall time falls by a clear margin on a cold and a warm cache; otherwise report and close with no PR.

## Out of scope
- Release profile, wasm size budget, test code, CI workflow changes.

## Constraints
- No assertion changes; wasm-visual size delta reported (never raise budget); no Cargo.toml version bump, no requires.cli.
- Debuggability: note that opt-level>0 hurts debug stepping; record in the profile comment (precedent comment in sdk/Cargo.toml:29).

## Stop if
- Cold-cache CI build time rises more than the test time falls.
