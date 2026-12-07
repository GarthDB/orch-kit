Goal: validation slice S1 (data only) for text-field and text-area behavior contracts. Owner decisions (2026-12-01), paste-level:
- A16: the `invalid` facet = isError OR shownInvalid (rules arrive in a later engine slice; in S1 it derives from `isError` only). isError true always wins. Help text shows errorMessage while invalid and a message exists, otherwise helpText (matches S2 HelpText).
- A17: aria vs native validation is an adapter choice, not data. The contract fixes the AT outcome: aria-invalid, aria-required, aria-describedby pointing at the help text.
- A18: land vectors V1-V3 (isError, help text, describedby; no new intents) in this slice; V4-V5 wait for the engine slice. CHECK the memo's vector `emit` shape against the runner (`{ "change": {...} }`, behavior-contract.md "Parts, transitions, semantics, vectors") before landing.
- A19: text-field and text-area only in this slice.
- A20: one errorMessage per field (no per-rule messages).
- A14/A15 (later slices): rules are component options named by a contract `validation` block; errors shown as a snapshot on commit/validate. Do not implement them here.
Work (from the design memo, section 6, S1):
- Facets: `invalid` from `isError`; `hasHelpText` and `hasErrorMessage` (any-of plus `otherwise`, like the `hasValue` facet in behaviors/patterns/text.json). Register new facets in packages/design-data/registry/facets.json.
- Semantics: switch `aria-invalid` on the field part to the `invalid` facet map (today text-field.json copies isError with absentWhen).
- Relation: `describedby` from field to help-text, `when` = any[ all[invalid, hasErrorMessage], all[not invalid, hasHelpText] ].
- WCAG 3.3.x criteria (3.3.1 Error Identification, 3.3.2 Labels or Instructions, 3.3.3 Error Suggestion as fits) on the contract or facet.
- Vectors V1-V3 in packages/design-data-spec/conformance/behavior/ (text-field suite; text-area if its suite exists).
- Spec: update the Text inputs section of packages/design-data-spec/spec/behavior-contract.md and the description in behaviors/patterns/text.json (validation display is now modeled; rules are not yet).
Known data bug to NOTE, not fix here (it belongs to slice S2): text-field anatomy `help-text` presentWhen requires helpText, so an errorMessage-only field never shows its error.
Bead: spectrum-design-data-9fe.22
In scope: packages/design-data/behaviors/text-field.json, text-area.json, patterns/text.json (description only unless a facet belongs in the pattern), registry/facets.json, conformance/behavior/ suites, spec/behavior-contract.md.
Out of scope: sdk/ source (no runner change: if the runner cannot express a relation `when` or a facet as needed, STOP and report), component option changes (S2), number/date/time fields, groups, the bound-value `value` field (another PR in flight touches behavior.schema.json: do not edit the schema).
Constraints: data-only PR. Changesets: @adobe/spectrum-design-data minor, @adobe/design-data-wasm patch, @adobe/design-data-spec minor for spec text. Pin each new facet with a vector. List every spec-sheet diff and classify it (expected none). No internal ids in the PR body.
Precedent: the feedback pattern's politeness/liveRole facets and aria-live semantics (behaviors/patterns/feedback.json, behaviors/in-line-alert.json); `relations` with `when` in spec/behavior-contract.md.
Stop if: the runner cannot evaluate the describedby `when` guard or an any-of facet as written.
Context (for the PR body): GitHub discussion https://github.com/adobe/spectrum-design-data/discussions/2337 gap G9. Design memo is local-only; summarize, do not link it.
