STATUS: ready (queue behind the data slices; re-verify first)
HOST: grenda
VARIANT: sdk
CONFLICT: G4 engine (render path: sdk/core/src visual.rs / render options handling; one slice per source file); G5 CLI version (CLI-visible diagnostic)

Goal: rendering with an option the component does not declare returns a diagnostic instead of silently ignoring it (bead wwam.1.1, P1).
Repro (from the bead, 2026-12-02): small text-only action-button with {isQuiet:false, cornerRadius:0} keeps rounded corners and returns diagnostics: []; cornerRadius is not a declared action-button option.
First: re-verify on origin/main (sdk/core and sdk/cli render paths, wasm entry): reproduce with the current CLI; if a diagnostic already exists, stop and report.
In scope: a diagnostic (warning, not an error) naming each unknown option and the declared ones, in CLI render output and the wasm/MCP render result `diagnostics`; follow the CLI version section of orchestrated-work.md (new diagnostic is CLI-visible); tests (a failing test first; mutation-check); wasm-visual size delta reported, never raise the budget.
Out of scope: unsupported recipe props (p6ga.8.42 covered), making it an error, option aliases.
Constraints: no existing render output changes (render-compare sampled + goldens: 0 diffs; only the diagnostics field differs); owner click (engine).
Stop if: the diagnostics channel does not exist for render in wasm (report).
