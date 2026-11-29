# CLI: render and site honor manifest mode-set restrictions (load_visual_env)

STATUS: ready
HOST: grenda
VARIANT: sdk
CONFLICT: G5 (CLI-visible fix: bump only if no other CLI bump is in flight, else do not bump). G4 not touched (sdk/cli/src/main.rs only).

Goal: a mode-set restriction in a platform manifest takes effect for render and site, as it already does in other commands.
Bead: p6ga.8.43. Bead is not on Grenda: this text is the task. Verified on origin/main 2026-11-29: sdk/cli/src/main.rs line ~1621 (load_visual_env_for) calls manifest::apply_configured and drops the returned restrictions; lines ~2011, ~3632, ~3761, ~4905 capture them and loop over `for (mode_set, allowed) in &restrictions`.
In scope: apply the same restriction handling in load_visual_env_for (or a shared helper that those call sites already imply, if one exists); a test where a manifest restricts a mode set and render/site rejects or narrows as the other commands do; changeset per the CLI version section of orchestrated-work.md (read with git show origin/main:.ai/rules/orchestrated-work.md).
Out of scope: p6ga.8.54, p6ga.8.19 and other platform beads; sdk/core changes; requires.cli.
Constraints: follow the sdk variant line (rule registration only if a rule is added: none expected); wasm-visual budget: report size delta, never raise; 4 build jobs, 4 test threads, CARGO_TARGET_DIR=/Volumes/FERRIS-DATA/targets/<slug>; run pr-gate before the PR.
Precedent: copy the restriction loops at the call sites above; PR 2291 for a small CLI fix flow.
Stop if: the restrictions type differs between callers (report); render output without a platform changes by one byte.
