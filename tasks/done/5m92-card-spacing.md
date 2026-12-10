# 5m92 card-spacing: structured identity for card spacing records
STATUS: ready (D1 answered 2026-12-07, A17: add parts header, footer, action-button to card)
HOST: macbook
VARIANT: data
CONFLICT: G1 card (relationships/card.json, maybe components/card.json); run before 5m92-card-type-color

Goal: card has no records without a part and no fused edge-to-content property.
Bead: propose bead: "card: structure spacing identity (edge-to-content, unparted spacing records)" (parent 5m92.6; card leftovers from 5m92.5.5).
In scope: 15 records with property edge-to-content-{compact,spacious}-{size} or card-edge-to-content-default-{size} (44afe4a4 ...) become space-between with between edge→content (the content part from #2471), with options size/density kept. The 7 records with no part (869f3fe6, 290f3457, 9979f36e, e97d11c2, 5bf89756, bd6f2b01, 07207a7e) get between pairs mapped per D1, or are deprecated if D1 says so. This clears the space-between and spacing collisions.
Out of scope: typography, color and min-height records (card-type-color); new recipe.
Constraints: legacy output byte-identical (records have no legacyKey; check that anyway); SPEC-134 and SPEC-135 must not rise.
Precedent: #2471, #2473 (endpoint repointing), field host migrations (65094d9ba).
Stop if: D1 is not answered, or an endpoint needs a new anatomy part (owner click).
