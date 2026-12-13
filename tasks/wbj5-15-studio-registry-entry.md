# Manifest: add `studio` to the platform-implementations registry
STATUS: ready
HOST: local
VARIANT: data
CONFLICT: packages/design-data/registry/platform-implementations.json only (and a fixture or count it moves). PR 2569 (P1) owns graph.rs, manifest.rs, doctor.rs, main.rs, rules.yaml, validate/rules/mod.rs, manifest.md, manifest.schema.json: touch none.

Goal: Studio is a platform (owner A34, platforms/studio/). `platform doctor` / validate-manifest only WARN that `studio` is not in registry/platform-implementations.json. Add the entry so the warning goes away.
Bead: wbj5.15 (priority 4 triage; do it now).
In scope: add the `studio` entry copying the shape of an existing entry (read the file and the registry schema: kind, display name, description, whatever the siblings carry). Check whether the embedded RegistryData copy needs regenerating (`moon run sdk:codegen-check`; if it fails run the codegen it names) and whether any golden or fixture (for example sdk/core/tests/fixtures/registry golden, registry_golden.rs) counts the entries; update them with one line each in the PR body.
Out of scope: platforms/studio/ content, any engine change, doctor behaviour.
Constraints: no CLI bump, requires.cli untouched; changeset only if the changeset rules need one for a registry data change (run the linter, say what it says). Run `design-data:validate` and pr-gate on the final head; paste the real table in the PR body once. Show before/after: `design-data platform doctor` (or validate-manifest) on a manifest that names studio, and the warning count.
Stop if: the entry needs a schema change.
