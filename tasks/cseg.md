Goal: behavior contracts for segment navigation in segmented-text-field, time-field and date-field (the R-seg engine slice hd0g.17.1 is merged: item keys the item role does not bind fall through to the container role).
Bead: spectrum-design-data-hd0g.17.2 (child of hd0g.17). Decisions: A919 (a) the contract only says a segment is empty (hasValue false), the platform supplies the localized text; A920 (a) every editable segment is a Tab stop; verify against React Aria useDateSegment (react-spectrum checkout) and note SWC if it differs; A921 segment limits are data (later slice D-seg, out of scope here). Verify on origin/main FIRST what exists in packages/design-data/behaviors/ for these components; if done, STOP and report.
In scope: packages/design-data/behaviors/<component>.json for the three components, conformance vectors with mutation checks, bindings if needed, exemptions entry changes if required, MINOR changeset.
Out of scope: segment type/value/min/max data (D-seg), calendar, date-picker, any sdk/ change.
Constraints: data-only; renders and spec sheets differ only where behavior sections are expected; render-compare --changed. No Cargo bump, never touch requires.cli. Tick the CLA box.
Precedent: side-navigation contract (hd0g.7.1), action-group #2256, the R-seg PR.
Stop if: the contract needs a runner change or a new role: report, do not edit the engine.
