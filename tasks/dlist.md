Goal: picker and combo-box get a flat `items` option mirroring menu's items option (not a nested menu in a slot), so their behavior contracts (later slice C-pick) can bind to it.
Bead: spectrum-design-data-hd0g.6.5 (child of hd0g.6). Decision A953 (a): flat items option. Verify on origin/main FIRST what menu's items option looks like and whether picker/combo-box already have it; if already done, STOP and report.
In scope: packages/design-data/components/picker.json and combo-box.json (items option, same shape/description style as menu), sheets/goldens only as tests require, a MINOR changeset.
Out of scope: behavior contracts for picker/combo-box, visuals, any sdk/ change, other components.
Constraints: data-only; renders byte-identical (render-compare --changed) and spec sheets differ only by the new Options row; no Cargo bump, never touch requires.cli. Tick the CLA box.
Precedent: menu items option; the select-box-group/side-navigation data PRs.
Stop if: the engine cannot express it without sdk/ changes: report, do not edit sdk/.
