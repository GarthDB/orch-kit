# 5m92 Structured data system: weekly groom 2026-12-06 (P1 epic)

## Where it stands
49 direct children: 25 open, 1 in progress (5m92.22), 23 closed; 107 open descendants, 16 closed this week. The two P1 leaves left are 5m92.22 (fused-name decomposition + color split) and 5m92.5 (anatomy review, owner-gated). Switch color split merged (#2442); checkbox (13) and radio-button (7) records still carry background-color/border-color on origin/main (packages/design-data/relationships/checkbox.json, radio-button.json). In flight: no 5m92 PR open. Authors running now: none on this epic (running work is platform-usage, nested icon, picker contracts). #2448 calendar parts (qkj5, closed author) is the only design-data data PR open.

## Ready next (up to 6)
1. 5m92.22.31 (checkbox 13 + radio 7 color split, mark model): MacBook (needs Figma/sheet compare). Groups G1 (checkbox, radio-button fixtures), G2 baselines. Conflicts with .22.10, .22.18 (duplicates, see Stale), .22.19.
2. 5m92.22.24 (codemod role inference: attribute from recipe binding): MacBook; tooling only (packages/design-data/scripts). Conflicts: none; do it before .31 if the codemod drives it.
3. 5m92.22.20 (render-compare permanent sheet-vs-batch check): Grenda; tools/render-compare. No conflicts.
4. 5m92.3.1 / 5m92.3.2 (platform_impact.rs binds structured selectors): Grenda; G4 sdk/core platform_impact.rs only. Serial sdk/core queue: one engine file at a time.
5. 5m92.5.3 / 5m92.5.4 (anatomy A2 fields, A3 collections): owner decisions (Garth), data plus anatomy; G1 per component. Start only with Garth's calls.
6. 5m92.43.3 (engine slice 2: legacy name derivation): Grenda; G4, G5 (CLI bump). Queue behind the running sdk/core slice.

## Blocked
- 5m92.6 (per-family migration) <- 5m92.3. Stale edge: 5m92.3 title says "Slice 2 MERGED"; only 3.1/3.2 remain and migration slices already run. Shortest path: drop the dep (bd dep remove) or close 5m92.3 after moving 3.1/3.2. Orchestrator decision.
- 5m92.6.10, .12, .13, .14, .17, .18 (follow-ups) <- 5m92.6 only; free when the edge above goes.
- p6ga.21.24.9 (also in p6ga) <- 5m92.3 and p6ga.21.24.7.
- wwam.1.3 <- 5m92.22 and qkj5.158.

## Gaps (proposed beads, text only)
1. Close-out bead for 5m92.3: "Retire 5m92.3 umbrella: re-parent 3.1.1/3.2 under 5m92.6, close umbrella". Parent 5m92, P3. Removes the false block on 5m92.6. Checked bd list: no such bead.
2. "Checkbox and radio-button color split: spec-sheet attribute reader parity" is already .22.30; no gap there.
No other gaps found.

## Stale or suspect
- 5m92.22.9 (switch color split slice 1): switch.json now has 0 background-color/border-color records on origin/main (#2442 5f88d475). Close, with .22.19 deciding whether verify remains.
- 5m92.22.10 and 5m92.22.18 duplicate 5m92.22.31 (same 13+7, mark model); .31 was filed 2026-12-06. Close two of the three.
- 5m92.22 title says "36 live fused records left (checkbox 13, radio 7, switch 16)": now 20; retitle.
- 5m92.22.23 is in_progress with no agent or PR visible (paseo ls both hosts): likely stale; reset to open.
- 5m92.3.1 notes: #1966 merged 2026-11-19, kept open only for 3.1.1 (P4).

## Questions for Garth
none
