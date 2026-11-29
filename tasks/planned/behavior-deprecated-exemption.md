STATUS: ready
HOST: local
VARIANT: sdk
CONFLICT: G4 (sdk/core/src/registry_data.rs embeds the registry; no behavior.rs/visual.rs edit), G5 only if the CLI must bump

# Behavior exemptions: add a `deprecated` reason

Goal: a registered `deprecated` exemption reason, and the three deprecated calendars plus scroll-zoom-bar listed in behavior-exemptions.json with it.
Bead: spectrum-design-data-hd0g.27 (decided by Garth 2026-11-27, A777)
In scope: packages/design-data/registry/exemption-reasons.json (new value id `deprecated`, label, description: "Deprecated component kept for legacy data; new work uses its replacement"); packages/design-data/registry/behavior-exemptions.json (single-calendar, double-calendar, triple-calendar, scroll-zoom-bar; confirm the exact component ids in packages/design-data/components/); spec text in packages/design-data-spec/spec/behavior-contract.md#exemptions (reason list); regenerate the embedded copy in sdk/core/src/registry_data.rs the way the repo does it; conformance fixture if the SPEC-123 fixtures list reasons.
Out of scope: behavior contracts for any component, other exemptions, changing SPEC-123 severity.
Constraints: SPEC-123 must stay clean (no component both contract and exemption; each reason registered). If the reason list is only in data, ship data-only; if registry_data.rs is generated into a CLI-visible change, follow the CLI version section of orchestrated-work.md and report whether a bump is needed. Never touch requires.cli.
Precedent: PR 2148 (exemptions registry), PR 2221 (color control exemption, sub-part reason).
Stop if: any of the four components already has a behavior contract or an exemption on origin/main, or the registry is not embedded in sdk.
