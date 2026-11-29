Goal: review PR #2250 date-picker closed-state visual recipe (data-only; adds visuals/date-picker.json, component options/slot/anatomy part `value`, 56 cloned relationship records, re-points 3 existing field-border records from background token to border tokens).
Bead: p6ga.60
In scope: the PR diff and its renders.
Out of scope: open state (popover/calendar), time-field, calendar icon (author reports them as gaps).
Constraints: render from the REPO ROOT with the default data path; test text options and every state; deprecated records are a frozen archive (check every bound record's lifecycle.deprecatedIn); no decision ids in published data.
Precedent: date-field/time-field recipes (#2239), combo-box recipe.
Stop if: a finding needs an engine change; report it.
Focus: (1) look at the PNGs (sizes, states, error, disabled, placeholder, dark/mobile/wireframe) against date-field and combo-box; (2) the 3 re-pointed border records: truly wrong before (white border?) and does legacy output stay unchanged (legacy-verify, tools parity); (3) cloned relationship records: uuids unique, no cloned deprecated targets, same-pin-set baseline; (4) presentWhen on label/error-icon/help-text; (5) mutation check claims (spot-check 3 groups); (6) is the `value` part consistent with the A9 anatomy review notes (anatomyReview in components/date-picker.json); (7) PR body honesty (warnings count, NEUTRAL render-compare); (8) does it add a changeset and avoid Cargo/requires.cli changes.
Required checks: pr-gate (tools/pr-gate/pr-gate.sh) table vs PR body, validate-dataset, legacy-verify, render-compare --changed.
