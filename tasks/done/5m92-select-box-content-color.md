# 5m92 select-box-content-color: 4 content-color records to color + attribute content
STATUS: ready
HOST: macbook
VARIANT: data
CONFLICT: G1 select-box (relationships/select-box.json, visuals/select-box.json, fixtures/components/select-box/)

Goal: select-box goes back from L1 to L3. #2471 added a `content` part, so status.rs:75 now reads `content-color` as a fused property.
Bead: propose bead: "select-box: content-color records to color + attribute content (L1 to L3)" (parent 5m92.6).
In scope: records ad9b0287, aa550547, b5797c9d (illustration) and 3bb56d85 (label) get property color + scope.attribute content. Use packages/design-data/scripts/decompose-fused-properties.mjs (#2421) scoped to select-box. Update the recipe selector at visuals/select-box.json:294 in the same PR (A25 a). Raise the status baseline to 3.
Out of scope: other components' content-color records.
Constraints: color split gate A32 a (SVG/PNG and resolved values identical; review scene/sheet metadata diffs); quote the render-compare --changed summary.
Precedent: #2442, #2459 (color plus attribute), #2471.
Stop if: render or legacy output changes.
