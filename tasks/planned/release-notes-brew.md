STATUS: ready
HOST: local
VARIANT: quick-fix
CONFLICT: none

# Release notes: point at Homebrew, not cargo install

Goal: the GitHub Release notes written by release.yml stop advising the unpublished `cargo install design-data-cli`.
Bead: spectrum-design-data-8om7 (read on the MacBook; checked on origin/main 2026-11-29: line 478 still has the text)
In scope: .github/workflows/release.yml `gh release create --notes` string (~line 478): say "Install via Homebrew (`brew tap adobe/spectrum-design-data https://github.com/adobe/spectrum-design-data && brew install adobe/spectrum-design-data/design-data`) or download below." Match sdk/cli/README.md lines 7-11. Check the comment at line 39 for the same stale advice and fix it.
Out of scope: rewriting existing release notes (0.13.0), any other workflow change, sdk/ source, Cargo bump, requires.cli.
Constraints: keep the shell quoting intact (the string sits inside a bash step with escaped backticks). Changeset only if repo rules require one for workflow files (they do not for .github).
Precedent: ci-actions-node24 task (4mrp) for workflow-only edits; sdk/cli/README.md is the source of the install text.
Verify: actionlint if installed; run pr-gate.
Stop if: release.yml has been restructured so the notes string moved to a file, or the README no longer lists Homebrew.
