STATUS: ready (re-verified 2026-12-04: 20.17.0 still pinned; PRs 2279 and 2305 merged)
HOST: local
VARIANT: quick-fix
CONFLICT: none of G1-G6; touches .github/workflows (same files as ci-actions-node24 and release-setup-node-v5-fix: start after both merge)

Goal: move the repo toolchain from Node 20.17.0 to Node 22 LTS.
Bead: hs36 (Node 20 EOL April 2026). Verified on origin/main 2026-12-01: package.json engines.node, .moon/toolchains.yml node.version and setup-node pins in _tdiff.yml, release.yml, release-snapshot.yml are all "20.17.0"; .prototools has npm 11.6.2.
In scope: engines.node, .moon/toolchains.yml (keep a comment that npm 11.6.2 is needed for OIDC), every setup-node node-version pin, .prototools if needed, a changeset only if a published package's engines change.
Out of scope: GitHub Actions runtimes (ci-actions-node24), sdk/, packages/ data, dependency upgrades beyond what Node 22 forces.
Constraints: confirm npm 11.6.2 works on the chosen Node 22 patch before editing; moon run test and CI must pass; no remaining 20.x pins (grep). Check each published package's engines range before raising it and list them in the PR body. Do not change the global ~/.proto default.
Precedent: PR #2279 (workflow pin change) for how the setup-node edits are reviewed.
Stop if: CI fails on Node 22 for a reason outside the pins (native module, tool incompatibility); report the failure, do not patch dependencies.
