# CI: bump first-party GitHub Actions to Node 24 versions

Goal: no 'Node.js 20 is deprecated' warning from first-party actions. Bump actions/checkout, download-artifact, upload-artifact, cache, setup-node, github-script, configure-pages, deploy-pages and upload-pages-artifact in .github/workflows to the releases whose action.yml declares node24 (verify each version's action.yml with gh api / git show; do not guess). Pin style stays as the repo uses today (tag or sha: keep consistent).
Bead: f69w (none on this host)
In scope: .github/workflows/*.yml and any composite action under .github/actions that references these actions; changeset only if a published package changes (it will not: none).
Out of scope: the Node 20 to 22 toolchain move (hs36, separate), any sdk/ or packages/ change, third-party actions, release.yml publish logic.
Constraints: a workflow-only PR; CI on the PR must pass; list every action with old and new version and the node24 evidence in the PR body; release workflows (release.yml, release-*.yml) change only the action versions, nothing else; open the PR as a draft-free normal PR.
Precedent: any earlier workflow bump PR in git log (search 'bump actions').
Stop if: a needed action has no node24 release yet (list it and leave it) or a bump changes inputs/outputs the workflow uses.
