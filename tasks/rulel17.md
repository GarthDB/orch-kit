Goal: add one bullet to .ai/rules/orchestrated-work.md under "Author: changesets and PR", right after the PR body bullet that starts "PR body: fill every section" (and before "Edit the PR body only before your last push"): "The repo is public: no ask ids (A###), bead ids or decision ids in the PR body, commit messages or changeset. Run the pr-gate body scan and read its result before opening, and again after your last body edit." Adjust wording only to fit the surrounding style, keep the facts. Then run `pnpm ai:sync` (never edit the generated copies by hand) and commit the generated copies it produces (.cursor/rules/orchestrated-work.mdc and .github/instructions/orchestrated-work.instructions.md and anything else it regenerates for this file).
Bead: none needed (retro lesson L-17, owner decision 2026-12-05).
In scope: that rule file and the files pnpm ai:sync regenerates. No changeset (same as the earlier rule-file PRs 2403 and 2413: confirm with .ai/rules/changesets.md).
Out of scope: everything else, including other lessons.
Precedent: PR 2413 (render-compare rule text) and PR 2403 (L-15 rule promotion).
Stop if: a pr-gate body scan pattern or the existing text already covers this (report it).
Merge path: rule-file PR = owner click-merge. Your own PR body must obviously pass the scan: no bead/ask/decision ids (write plain words).
