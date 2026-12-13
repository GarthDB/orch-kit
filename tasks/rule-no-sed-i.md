# Rule: edit files with the edit tool or python3, not sed -i
STATUS: ready
HOST: local
VARIANT: quick-fix
CONFLICT: .ai/rules/orchestrated-work.md only (plus the generated copies pnpm ai:sync writes: never hand-edit .github/instructions/, .cursor/rules/ or the .claude/.cursor symlinks).

Goal: authors keep losing a round to a failed in-place edit: macOS ships BSD sed, where `sed -i`, `\n` in replacements and `-E` behave differently from GNU sed, so an edit of a PR body or a spec file fails (or silently changes nothing) and the agent reports stale text. Add ONE bullet to the "Hard rules (author and reviewer)" list in .ai/rules/orchestrated-work.md: edit files with the edit tool (or a short python3 script), not `sed -i`; macOS sed is BSD and differs from GNU on `-i`, `\n` and `-E`; after an edit that matters (a PR body, a changeset, spec text), re-read the file or `gh pr view --json body` to confirm the change landed.
In scope: that one bullet, matching the surrounding style (a single bullet, plain wording, no em dashes, US spelling), then `pnpm ai:sync` and commit the generated outputs it produces. Read the file first and put the bullet where it fits (near the other tool-use rules).
Out of scope: any other rule, installing GNU sed, scripts.
Constraints: quick-fix: no sdk/, no render matrix; run the changeset linter and say whether a changeset is needed (rule files usually need none: confirm what the repo does for a .ai/rules change); `pnpm ai:check` (or the repo's ai-check target) must pass; no internal ids (bead, ask or PR numbers) in the rule text, PR body or commits: describe the problem in words. pr-gate on the final head with its REAL table pasted once; CLA ticked; ONE body edit. This PR is a rule file change: it needs the owner's merge click.
