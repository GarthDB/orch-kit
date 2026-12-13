# Manifest spec text: scaleIndex string-vs-number mismatch
STATUS: ready
HOST: local
VARIANT: quick-fix
CONFLICT: packages/design-data-spec/spec/manifest.md and, only if needed, schemas/manifest.schema.json. No sdk/ change. P2a-S2 (Grenda) edits many sdk/ files: stay out of sdk/.

Goal: found in the P1 and P1b reviews: `nameObject.scaleIndex` is typed as a STRING in the schema, but foundation token data and the legacyKey derivation use NUMBERS (the engine reads it with as_i64 only; 18 foundation tokens carry a string scaleIndex, so both forms exist today). The rename collision check already treats 200 and "200" as the same name part. The spec text for the manifest (name objects in overrides[].name, basis.name, collision rules) does not say which form a writer should use or how the two are compared.
Bead: wbj5.13. Not a decision for you: REPORT the meaning questions.
Verified first (do this, report the facts): grep the schemas (nameObject in token.schema.json and manifest.schema.json), spec/manifest.md and spec/*.md for scaleIndex; count tokens under packages/design-data/tokens with a numeric vs string scaleIndex (jq); find the engine sites (sdk/core/src/graph.rs rename collision, legacy-key derivation: grep scaleIndex in sdk/core/src) and read them, do not edit.
In scope: spec text only (spec/manifest.md, and spec/token-format or wherever nameObject is specified if that text is the one that misstates it): state (1) what the schema accepts, (2) that implementations compare scaleIndex by its decimal text so 200 and "200" are the same name part (the rename collision rule), (3) which form a writer SHOULD emit (propose: match the form the foundation record uses; if a manifest names a foundation token, copy its form). If the right answer needs a schema change (for example allowing integer as well as string), do NOT make it: list it as a question with options.
Out of scope: schema or engine changes, the token data, MANIFEST-013 behaviour.
Constraints: spec patch changeset only if the changeset rules need one for non-normative clarifying text (run the linter; say what it says); no internal ids (bead, ask or decision ids) in the PR body, commits or changeset; US spelling check (root:check-us-spelling) and design-data-spec:check pass. Run pr-gate on the final head and paste its REAL table once (never hand-edit a row), heading `### pr-gate <sha> vs <base>`; tick the CLA box.
Stop if: the engine disagrees with the collision claim (then report it as a source conflict instead of writing the text).
