STATUS: ready (queue behind the data slices; tiny)
HOST: macbook
VARIANT: quick-fix
CONFLICT: none

Goal: stop `pnpm install` from flipping tools/design-data-mcp/src/cli.js to mode 755 in every worktree.
Cause (checked on origin/main 2026-12-09): cli.js is tracked 100644 but is a package `bin` (shebang, tools/design-data-mcp/package.json "bin"); pnpm chmods bin targets to 755.
In scope: commit the file as 100755 (`git update-index --chmod=+x`); scan every package.json `bin` target in the repo for the same mismatch and fix those too; check whether a fresh `pnpm install` on the branch leaves a clean `git status`. Also try to reproduce the occasional one-line pnpm-lock.yaml rewrite after install (pnpm 10.17.1) and report the cause; fix only if it is a repo-level setting.
Out of scope: pnpm version changes, hooks.
Constraints: no changeset unless a published package's bin permission counts as user-facing (check .ai/rules/changesets.md); pr-gate; report.
Stop if: the mode change comes from something other than pnpm.
