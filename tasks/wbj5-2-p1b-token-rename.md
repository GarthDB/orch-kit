# Manifest P1b: token rename via overrides[].name on the same uuid
STATUS: blocked on PR 2569 (P1) merging; then ready
HOST: grenda
VARIANT: sdk
CONFLICT: G4 graph.rs + manifest schema + spec/manifest.md. Serial AFTER 2569. Do not run with P2a-S2 unless S2 has taken its graph.rs field already (then rebase).

Goal: a manifest can rename a foundation token: an `overrides[]` entry carries `name` (the new name) and targets the token BY UUID; the applied graph has the same uuid under the new name (identity kept; memo section 3.2: "a rename is a divergence on the name, keyed by uuid"). The old name must not resolve in the applied graph; references by uuid still work; collisions with an existing name are an error (a new MANIFEST code or SPEC rule; register it in default_rules() and add a test that fails when disabled).
Bead: wbj5.2. Not on this host.
Read: ~/orch-kit/reports/memo-manifest-as-delta-2026-12-11.md sections 3.1-3.3 and 7; the merged P1 (diagnose_manifest, MANIFEST-008/010/011/012, reason/basis). Spec text normative (MUST/SHOULD), schema, runner, a conformance vector and a rejection vector together. Promoting a rename into the foundation is a breaking `legacyKey` change: only document it, do not implement promote.
Out of scope: name-keyed records (P3), promote/demote/diff (P5), uuid on components.
Constraints: spec minor changeset; CLI-visible: follow the CLI version section (main is untagged-ahead: no bump). Mutation checks for the rename and the collision error. wasm-visual delta reported. pr-gate once on the final head.
