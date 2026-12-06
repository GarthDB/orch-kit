STATUS: ready
HOST: local
VARIANT: quick-fix
CONFLICT: none (platform READMEs only; PR 2450 touches tools/platform-usage and usage.json, not READMEs)

Goal: add source dates next to the source ref in each platform README so the metrics freshness table stops showing "not recorded".
Bead: ohs0.13.5. Verified 2026-12-06: platforms/ios and react-spectrum and web-components READMEs carry refs (@8687fc911, spectrum-tokens-ios 352cd9d, @944367b88, @43dffef4f) with no date. platforms/android has no README on main yet: skip it.
In scope: write "tag ..., YYYY-MM-DD" (or commit date) beside each ref, dates from the implementation repos (iOS repos are local on this MacBook; others via gh api commits or local clone); check what sourceDetailFromReadme in tools/platform-usage (PR 2444 branch / main) actually parses and match its format exactly.
Out of scope: extractor stamping (follow-up), page or metrics code changes.
Constraints: docs-only PR; do not edit tools/platform-usage (PR 2450 open); verify the date with git show -s --format=%cs <sha>.
Precedent: PR 2431 README ref lines.
Stop if: the parser format is not on main yet: write dates in the format shown above and say so.
