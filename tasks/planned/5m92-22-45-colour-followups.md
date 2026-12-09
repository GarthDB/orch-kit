STATUS: ready
HOST: local
VARIANT: data
CONFLICT: G2 (relationship_option_ties baseline, if item 2 changes it); radio-button relationships/visuals only. Wait for PR 2508 (colour split, remaining families) to merge first: it touches relationships/*.json.

Goal: clean up the PR 2511 colour-split review findings on radio-button, calendar and search-field.
Bead: 5m92.22.45 (parent 5m92.22, focus epic 5m92).
In scope: (1) delete the duplicate color/background/control selector arm in packages/design-data/visuals/radio-button.json (~lines 141-154 on origin/main, the checked+disabled arm priority 10; prove 0 render diffs before removing); (2) radio-button relationship 5e1814bf (isDisabled+isSelected vs isSelected+isEmphasized, same part control and attribute background): make the tie not depend on a separate context, or record why it is safe; (3) decide for the 8 new relationship uuids (calendar 4, radio-button 1, search-field 3): recompute to the backfill rule, or accept and say why in the PR body.
Out of scope: other families, engine tie-break, proposal 018.
Constraints: data-only, no Cargo bump, never touch requires.cli. Renders and spec sheets byte-identical (render-compare --sample 10 --jobs 2 on radio-button, calendar, search-field); every baseline change needs a one-line reason; changeset.
Precedent: PR 2511 (the colour slice and its Neon r1), PR 2496 (tie-break), PR 2513 (combo-box colour).
Stop if: removing the arm changes any render, or recomputing uuids breaks a $ref or changelog identity: report, do not force it.
