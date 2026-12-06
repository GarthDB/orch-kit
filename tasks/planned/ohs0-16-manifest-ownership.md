STATUS: ready
HOST: local
VARIANT: quick-fix
CONFLICT: none (docs, CODEOWNERS, platform tests)

Goal: manifest ownership basics (A86 a): CODEOWNERS, accurate platforms/README.md, onboarding stub, invariant tests.
Bead: ohs0.16. Verified 2026-12-06: no CODEOWNERS file exists on origin/main (platforms/README.md line 87 says to update it).
In scope: add CODEOWNERS with an entry per platforms/<id>/ dir (owner: monorepo maintainers, as README says for iOS); fix platforms/README.md to match the real dirs; short platform-team onboarding doc in platforms/; replace hard-coded exact-count assertions in platform tests (for example 2761-680+44, 2761-1442) with invariant checks (every name resolves, no duplicates, counts derived from the manifest).
Out of scope: baseline blocking rules, foundation-CI impact summary (separate slice), any token or manifest data change.
Constraints: use only GitHub handles already in the repo (git log, existing owners); no handle guessing; tests must still fail on a real regression (show one mutation); data/docs/tooling only, no Cargo bump.
Precedent: PR 2431 (iOS manifest README Known limits), PR 2415.
Stop if: you cannot tell who the owners are: write the file with the maintainer group and list the open question.
