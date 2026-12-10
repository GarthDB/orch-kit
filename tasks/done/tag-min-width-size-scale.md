STATUS: ready (small data slice; any host)
HOST: macbook
VARIANT: data
CONFLICT: G1 tag (relationships/tag.json, fixtures/components/tag/)

Goal: the spec sheet and the batch render agree on tag min-width (bead mv5p.7; closes the tag half of 5m92.22.26).
Evidence (memo ~/orch-kit/reports/memo-mv5p-debt-2026-12-09.md, item 2): tag.json has six `minimum-width` records whose scope has no size or scale; each aliases a size- and scale-specific token. 27px is the medium-desktop token, 33px the large-desktop token. A size-M sheet shows 33px (it picks the large-desktop token); the batch render follows the token's own size and gets 27.
In scope: add `size` and `scale` to the scope.options of those six records so each pins what its token already means; re-run the sheet vs batch check (5m92.22.20) and the tag render matrix. Check Figma: the tag hugs its content (no min-width defined), M is 32 high with item spacing 6; React Spectrum has no tag min-width number: list as not verified or gap.
Out of scope: menu (not reproduced; separate re-check), other components.
Constraints: sheet rows for tag change (33 -> 27 where size M): list them; renders byte-identical (render-compare tag full, 0 diffs) unless a record was the wrong pick (explain any); SPEC-066/option ties pass; baselines with reasons; changeset.
Stop if: a record's token is not actually size/scale-specific.
