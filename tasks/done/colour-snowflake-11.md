# colour-snowflake-11: close out background-color / border-color term deprecation
STATUS: ready (after 2508 and combo-box merge)
HOST: macbook
VARIANT: spec
CONFLICT: registry/property-terms.json, sdk/core/src/registry_data.rs

Goal: the A17 a deprecation is finished: terms marked deprecated and a guard keeps new live records off them.
Bead: spectrum-design-data-5m92.22.11
In scope: confirm 0 records on origin/main use scope.property background-color/border-color (true 2026-12-08); set the `deprecated` flag the description promises (registry/property-terms.json:12,21 already governance.status deprecated, replacedBy color); edit description; regenerate registry_data.rs; add a relationship-scoped rule (or extend an existing SPEC rule) that warns when a live record uses a deprecated property term; one test; changeset.
Out of scope: the 31 unattributed legacyKey colour records (5m92.22.33), the 4 live tokens with background-color in name.property (legacy-bound, keep valid), the 8 compound terms (.12).
Constraints: tokens and legacy output byte-identical; do not delete the terms.
Precedent: governance.status deprecated entries already in property-terms.json.
Stop if: any live record still uses the terms after 2508/combo-box; the rule would fire on tokens.
