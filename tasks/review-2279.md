# Review PR 2279: bump first-party GitHub Actions to node24 versions (f69w)

Goal: review PR 2279, branch ci/actions-node24. Workflow-only bump (19 workflow files, cache-pnpm-store composite action, one README example, one test regex update in test/releaseSnapshotPolicy.test.js).
Bead: f69w
In scope: every old to new version in the PR body table; evidence that each new tag declares node24 (check action.yml at the tag yourself with gh api, for at least checkout, download-artifact, upload-artifact, cache, setup-node, github-script, configure-pages, deploy-pages, upload-pages-artifact); consistent pairs (download-artifact v7 with upload-artifact v6: check the artifact name/pattern/merge-multiple usage and the upload/download compatibility across jobs and any v4-only behaviour changes in v5-v7 release notes); release.yml and release-snapshot.yml change ONLY action versions; docs deploy workflows (pages) inputs unchanged; the test regex update matches the new pins and still tests the policy; third-party actions untouched.
Out of scope: Node 20 to 22 toolchain move (hs36).
Focus: anything that CI on the PR cannot exercise (release.yml, docs deploy, snapshot): read each changed line there and judge breakage risk against release notes of the bumped majors; runner version requirements (e.g. Node 24 actions need runner >= 2.327.1; check any self-hosted runners in the workflows).
Required checks: CI green on the final head; pr-gate table vs CI.
Stop if: a changed line in a release or deploy workflow is not an action version bump.
