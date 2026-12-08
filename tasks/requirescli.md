Goal: raise packages/design-data/dataset.json requires.cli from 0.63.10 to 0.63.21 (the engine with literal icon + iconRotation; CLI 0.63.22 is tagged and released) so older CLIs refuse the dataset instead of mis-evaluating the picker/combo-box contracts (selectAndClose, virtualFocus) and the calendar recipe.
Bead: spectrum-design-data-hd0g.6.14 (release step, owner approved via ask A11).
In scope: dataset.json requires.cli and the layoutRevision bump the pr-gate rule demands for a requires.cli raise (currently 8: read the rule in sdk/ and the precedent for how it is bumped); any fixture or doc that pins the old value; one changeset for @adobe/design-data (minor or patch per the changeset rules; say which and why).
Out of scope: any Cargo or CLI version bump, engine changes, other data.
Constraints: the PR carries a changeset, so it must not merge during the weekday changeset hold (16:30 to release verified Denver); the orchestrator enqueues it, owner click not needed for the raise itself but state in the PR body that requires.cli changes and why. Run pr-gate and report.
Precedent: earlier requires.cli raises (search git log -- packages/design-data/dataset.json).
Stop if: the pr-gate rule needs more than layoutRevision plus requires.cli, or 0.63.21 does not contain iconRotation (check sdk/cli/Cargo.toml history and the tag design-data-cli@0.63.21).
