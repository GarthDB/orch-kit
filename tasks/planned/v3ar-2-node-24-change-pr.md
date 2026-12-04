STATUS: ready
HOST: local
VARIANT: quick-fix
CONFLICT: none of G1-G6; touches .github/workflows, package.json, .moon/toolchains.yml. Start after the 17:00 Denver release and after PR 2390 (Version Packages) and open workflow PRs merge (A47).

Goal: move CI and dev/private pins from Node 20.17.0 to Node 24 LTS; published packages keep engines >=20.12.0; no MAJOR changesets.
Bead: v3ar.2 (parent v3ar). Memo: ~/orch-kit/reports/memo-node24-inventory.md (read it first; it lists every pin).
In scope: .moon/toolchains.yml node.version, setup-node pins in _tdiff.yml, release.yml, release-snapshot.yml and others the memo lists, root package.json engines/volta if present, .prototools (keep a comment that npm 11.6.2 is needed for OIDC), a changeset only if a published package's engines change (it must not).
Out of scope: Node 22 step (tasks/planned/node-22-toolchain.md is SUPERSEDED by this: do not run both); bumping dependencies for Node 24; release workflow behavior changes.
Constraints: full CI green on the PR (the point of this slice); pnpm install --frozen-lockfile and moon run :test locally under Node 24 before pushing; re-verify every pin against origin/main, the memo may be a few days old.
Precedent: PR 2279 (first-party Actions to Node 24 versions); PR 1714 (aligned _tdiff.yml Node version).
Stop if: a published package needs an engines change (MAJOR), or the OIDC publish step fails under Node 24 npm.
