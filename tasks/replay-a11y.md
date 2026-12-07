# Hub replay a11y polish

Goal: the hub behavior replay's live region tells a screen-reader user what the current step did, and the vector docs stop carrying `needs: null`.
Bead: spectrum-design-data-hd0g.34.9 (parent hd0g.34). Follow-up from the PR 2345 review (merged; report ~/orch-kit/reports/2345-reviewer-r1.md).

In scope:

- sdk/plugins/site/assets/behavior-replay.js: the aria-live=polite text announces this step: "Step N of M: <step text>. <alt text of the resulting state, e.g. 'checkbox, checked, keyboard focus'>. <step pass/fail if the page shows one>". Reuse the existing alt-text builder; do not add a second one. Identical text on a repeated click must be re-announced (clear the region then set it on the next frame, or the pattern the explorer already uses). Keep it throttled/polite.
- sdk/plugins/site/src/behavior.rs: do not write `needs` on a vector doc when it is absent (same strip already applied to steps).
- Update docs/hub-prototype/test/behavior-replay.test.mjs and sdk/plugins/site/tests/behavior_files.rs for both.

Out of scope: per-check verdicts (bead hd0g.34.8), any core/behavior.rs change, layout or visual changes, other explorer sections.

Constraints:

- MacBook is near its limits: at most ONE heavy job at a time (cargo build/test, hub build, pr-gate); check uptime first and wait while the 1-minute load is above 8. No render-compare (no pixel can move: say so).
- CLI version: sdk/plugins/site is part of the CLI. Decide at FINALIZE time: compare `git show origin/main:sdk/cli/Cargo.toml | grep ^version` with `git ls-remote --tags origin 'design-data-cli@*'`; bump to the next patch (Cargo.toml + Cargo.lock design-data-cli only) only if main's version is already tagged. Never touch requires.cli.
- No spec or schema text. No new dependencies.

Stop if: the alt text builder is not reusable without restructuring the replay module.
