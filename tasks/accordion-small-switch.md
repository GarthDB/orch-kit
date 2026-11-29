# accordion: Small direct actions use the Medium switch (sizeMap s to m)

Goal: accordion Size=Small draws the Medium switch in direct actions, as Figma does.
Bead: qkj5.141 (bd show qkj5.141: notes carry the decision)
Decision (Garth A880 (b), 2026-11-28): the Figma override is deliberate.
Evidence: Figma Web POC node 10093:5812 at Size=Small is 58 wide (24 + 8 + 26x18, the Medium switch); ours (s to s) gives 54; M, L, XL already match Figma (66, 78, 90).
In scope: packages/design-data/visuals/accordion.json: set the switch sizeMap s to m for the Small size (one-line recipe change; read the file for how sizeMap is written); add an accordion Small direct-actions golden case in sdk/core/tests/fixtures/components/accordion/golden-cases.json (golden cases are per-component data).
Out of scope: any sdk/ change, other sizes, the accordion divider/gap findings (5m92.5.1.4/.5), anatomy.
Constraints: accordion Small render changes by design (+4 px: 54 to 58 wide): say so; every other render byte-identical (render-compare accordion full matrix + --changed --sample 10); spec sheet changes explained; compare the render to Figma at Size=Small (FIGMA_TOKEN in the MacBook repo .env, never print it); validate and legacy output unchanged; mutation: revert the sizeMap and show the new golden fails.
Precedent: #2280, #2271.
Stop if: sizeMap cannot express s to m for a single part.
