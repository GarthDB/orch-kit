STATUS: ready
HOST: local
VARIANT: data
CONFLICT: none (behaviors date-picker/contextual-help/breadcrumbs/date-field/time-field/text-field.json)

Goal: the data-fixable PR 2519 review follow-ups.
Bead: hd0g.45 (parent hd0g). Decided (A28 b, 2026-12-09): re-picking the selected day stays a no-op; do NOT change the calendar activate guard.
In scope: (2) popover trigger `controls` relation: present in picker.json and combo-box.json, omitted in date-picker.json, contextual-help.json, breadcrumbs.json: align them to the picker form; (3) model isReadOnly in the field contracts that need it (date-field, time-field, text-field, date-picker; components/date-picker.json:47 notes it): add only where the component data declares the option; vectors; changeset.
Out of scope: (4) disabled propagation to a composed session and (5) Tab trap/aria-modal are engine limits: list each as a one-line follow-up in your report, no edits.
Constraints: data-only, no Cargo bump, never touch requires.cli. Renders and spec sheets byte-identical except the intended Keyboard/ARIA rows (list them); `behavior test --all` base vs head; mutation-check new vectors.
Precedent: PR 2519 (date-picker contract, 07c8446a7), PR 2518 (coach-mark, e0b03e613).
Stop if: isReadOnly needs a new facet, intent or runner support: report, do not invent it.
