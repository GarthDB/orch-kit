STATUS: planned (after hd0g-phase7-2; Q6, Q7, Q8)
Goal: remove the `accessibility` blocks from the 22 exempt components and settle card and color-handle.
Bead: hd0g.8 child "Phase 7 M-ex".
In scope: components/{avatar,badge,body,code,coach-indicator,color-handle,color-loupe,detail,divider,field-label,heading,help-text,illustrated-message,opacity-checkerboard,standard-panel,status-light,thumbnail,title,card}.json, plus the deprecated bottom-navigation-android, scroll-zoom-bar and tray if Q8 (a); the sheet section for exempt components per Q6; skill regen; changeset.
Out of scope: writing contracts for exempt components (unless Q7 says card gets one; then use a separate PR).
Constraints: byte-identical sheets if Q6 (a); principle 15: touch deprecated records only under Q8 (a).
Precedent: hd0g.6.1 (tray exemption); registry/behavior-exemptions.json.
Stop if: Q7 has no answer, or a sheet changes without Q6 (b).
