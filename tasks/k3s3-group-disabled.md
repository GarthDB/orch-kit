# k3s3: a group's isDisabled disables every item
STATUS: ready
HOST: grenda
VARIANT: sdk
CONFLICT: G4 (sdk/core/src/behavior/group.rs only; open PR 2419 edits behavior.rs and behavior/session.rs, so rebase after it merges)

Goal: a disabled group skips every item in traversal (React Aria drops the tab stop).
Bead: k3s3 (hd0g epic; bead not on Grenda, this text is the brief). Verified on origin/main 2026-12-05: group.rs skipped() (line ~430) evaluates traversal.skip over self.items[i].facets() only; no group facet merge.
In scope: evaluate the skip guard over item facets merged with group facets, item wins; spec text for the rule in behavior-contract.md; conformance vectors (disabled group, item overriding); mutation checks (drop the merge, flip precedence) each failing a test.
Out of scope: other behavior files, the segment contracts (hd0g.17.4), composition.
Constraints: follow the CLI version section of orchestrated-work.md for any bump (CLI-visible if behavior output changes; main is 0.63.26 untagged, and PR B sets 0.64.0 deliberately); never touch requires.cli; wasm-visual size delta reported, never raise the budget.
Precedent: R-grid hd0g.17.5 (PR 2350, group.rs traversal); R-wrap author's finding that produced this bead.
Stop if: PR 2419 or another PR has moved group.rs skipped(); or the fix needs a schema change.
