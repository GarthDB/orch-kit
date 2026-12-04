STATUS: ready
HOST: grenda
VARIANT: sdk
CONFLICT: G4 (test harness only, no src change expected)

Goal: make the manifest-extensions conformance runner assert a token's fields, layer and provenance after apply, and add override fixtures.
Bead: p6ga.8.19. Verified on origin/main 2026-12-04: conformance/manifest-extensions/README.md predicates cover relationships, components, fields, modeSets, guidelines, token order only; overriddenFrom exists in sdk/core/src/graph.rs and legacy.rs.
In scope: new expected.json predicate (token fields, layer, overriddenBy/overriddenFrom) in the runner that reads packages/design-data-spec/conformance/manifest-extensions (find it from sdk/core/tests and sdk/cli/tests/cli_manifest.rs); README entry for the predicate; valid/ cases: override keeps $valueType, value changes to $ref, two overrides keep the FIRST overriddenFrom.
Out of scope: changing override behavior (a mismatch is a bug bead, not a fix here); p6ga.8.3 (override without uuid).
Constraints: no sdk/ src change (tests and fixtures only); no Cargo bump, no requires.cli; mutation-check each new predicate (break the behavior, see it fail).
Precedent: PR 2052 (extension fixtures and runner); PR 1585 for fixture layout.
Stop if: the runner needs more than test-file changes, or the engine does not keep the first overriddenFrom: report with the failing vector.
