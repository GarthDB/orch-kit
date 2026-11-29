# Review PR 2277: nested component icon override + calendar icon

Goal: review PR 2277 (bead 5m92.49), branch feat/nested-icon-override. Author report: use paseo_get_agent_activity on b6e788ed-110a-44ae-8ed6-b6e93dd9c79b (serverId srv_LFXZuxIhxhb3), limit 1, or read the PR body.
Bead: 5m92.49
In scope: with.icon:true on component parts (forwards request icon to nested component; none not forwarded); combo-box and date-picker set it; engine drops rotation only when a request icon replaces a content icon; SPEC-089 accepts true only; calendar icon in icons/workflow.json (20 px, drawn); spec text component-visuals.md.
Out of scope: golden cases (port after fixture split PR 3 #2274 merges); harness matrix gap.
Focus: byte-identical renders of every existing component without --icon (run render-compare yourself on origin/main base vs head, sampled is fine, plus combo-box, in-field-button, date-picker full); wasm size (author: +14 B raw, headroom ~3.9 KB against main at 528,000: verify with scripts/build.mjs); mutation checks (rotation drop, forwarding no-op, SPEC-089 branch in isolation); icon looks right at 20 px; Figma compare for the calendar icon (FIGMA_TOKEN available).
Required checks: pr-gate on final head vs CI (wasm-visual latency flake locally is known; CI=1 passes); no Cargo bump, no requires.cli change.
Stop if: any existing component render changes without --icon.
