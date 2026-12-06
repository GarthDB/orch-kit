STATUS: ready
HOST: local
VARIANT: quick-fix
CONFLICT: none

Goal: fix the clear-button implementations[] mapping: @react-spectrum/s2 exports no ClearButton.
Bead: 8pir.8. Verified 2026-12-06: components/clear-button.json lines 14-18 still name ClearButton from @react-spectrum/s2.
In scope: packages/design-data/components/clear-button.json implementations[] (remove the entry, or name the real public export if one exists in the installed s2 1.8.2); remove clear-button from the allow list used by packages/design-data/scripts/implementations-contract.test.mjs; changeset if the component record changes.
Out of scope: other components' mappings, recipe or anatomy changes.
Constraints: confirm the export list from node_modules (devDeps installed), not from memory; run the implementations-contract test; no sdk/ change.
Precedent: other implementations[] fixes in components/*.json (git log -S implementations); the allow-list file next to the test.
Stop if: the allow list is shared with unrelated entries you cannot separate, or removing the mapping breaks the Code Connect generator (PR 1482 is open): report.
