STATUS: ready (small data slice; any host)
HOST: macbook
VARIANT: data
CONFLICT: G1 combo-box, tree-view (relationships, visuals, fixtures/components/<name>/); G2 option-ties baseline (shared: rebase on main)

Goal: convert the three remaining unconverted colour records (bead mv5p.9).
Evidence: ~/orch-kit/reports (this session's check): content-color and shadow-color are still registered non-deprecated terms; background-color and border-color are deprecated.
Records:
 (1) combo-box relationships: part field, property content-color, uuids 2022c35c-f614-5857-9eb8-8b8c16fdc590 and 09815126-53aa-5b09-98ae-dde9adc6e2f7 (isDisabled true); context 'Background and border', contextRole [background, border], but the $refs are the text colours: 7a058b23 (neutral-subdued-content-color-default) and 8bf69fd3 (disabled-content-color). Wrong context and no attribute. Find what the recipe binds them to (visuals/combo-box.json: is it the field's text/placeholder/value colour?), then convert to property color + scope.attribute content with the right context (match text-field's equivalent records and the sibling combo-box records), keeping the uuids and $refs. combo-box was left out of the fields slice by decision A28 c; see closed bead 5m92.22.41 for what was settled.
 (2) tree-view relationships: part row, property content-color WITH attribute border, options selectionStyle highlight and isSelected true, uuid 185a04cb-a1ad-54f8-887a-75a2ee8ba194, context 'Border': contradictory. Convert to property color + attribute border; check the recipe binding and that the pick does not change.
Out of scope: card description 9b11edac (deprecated duplicate) and floating-action-button shadow-color (L0 draft): leave.
Constraints: renders byte-identical (render-compare combo-box and tree-view full, 0 diffs; scene JSON may change property name only: list); no new option tie, SPEC-128/SPEC-066 do not rise; baselines with one-line reasons; changeset; check status/validate 0 errors; NEVER git stash; no CPU burners.
Stop if: converting changes a render or creates a tie; a record is bound to something other than text colour (report).
