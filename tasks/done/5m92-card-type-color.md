# 5m92 card-type-color: card title typography, content-color and min-height identity
STATUS: ready after 5m92-card-spacing merges (D2 answered 2026-12-07, A18: pin to card option else deprecate)
HOST: macbook
VARIANT: data
CONFLICT: G1 card (relationships/card.json)

Goal: card reaches L2 (0 fused properties, 0 collisions).
Bead: propose bead: "card: decompose title font-size/line-height, content-color, min-height contexts (L1 to L2)" (parent 5m92.6). It also covers 5m92.22.23 item 5 and the card part of 5m92.5.5.
In scope: 12 title records font-size-50..300 and line-height-100 (b623bad7 ...) become property font-size or line-height with the size pin the token implies. The 3 content-color records (24d0c424, 9b11edac, ba1b99ee) become color + attribute. The description pair c7c628e0 / 9b11edac: keep one, pin or deprecate the stale one. Minimum-height: 3 contexts on 12 records, settled per D2.
Out of scope: type styles (5m92.25), new recipe.
Constraints: legacy output byte-identical; color split gate A32 a.
Precedent: #2468 (card min-height), identity slices 5m92.6.4 (body/heading typography).
Stop if: the size pins cannot be read from the tokens; D2 is not answered.
