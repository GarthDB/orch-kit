# p6ga Component visual recipes: weekly groom 2026-12-06 (P1 epic)

## Where it stands
24 direct children open, 1 in progress (p6ga.68), 55 closed; 110 open descendants (many are iOS p6ga.8.* triage at P3/P4); 12 closed this week. Exit items still open: accordion recipe (p6ga.11), toggle mapping (p6ga.8.75), Dark Elevated (p6ga.8.8). In flight: #2449 nested with.icon literal icon (author 8324cd3, engine), #2448 calendar prev/next/help parts (author closed; review pending). Cover images in dialog/coach-mark merged.

## Ready next (up to 6)
1. p6ga.70 wasm-visual gzip 1 byte over (201,101 vs 201,100): do the p6ga.68 reductions (in progress, no live agent). Grenda; G4 sdk wasm-visual. Gate for every renderer-input PR, including #2449.
2. p6ga.21.24.3.2 flat scope fields on live records (card 21, menu done, tree-view parked): MacBook; G1 per component, G3 none. Unblocks p6ga.21.24.3.1 (final rule) and 21.17.
3. p6ga.36.4 wasm split (drop raster, add design-data-wasm-png): Grenda; published package change. Needs owner OK (see Questions).
4. p6ga.11 accordion recipe (+ .11.5 top divider, .11.4.1/.3 slots): MacBook; G1 accordion; engine gap 5m92.32.8 (per-item disabled) needs wasm budget.
5. p6ga.22 strengthen 63 draft anatomies: MacBook; anatomy, owner calls only where contested.
6. p6ga.8.96 manifest query key component= matches too much (bug): Grenda; G4 core query. Check against the running manifestquery author (94b08c7, idle).

## Blocked
- p6ga.21.24.3.1 <- 21.24.3.2; .21.24.4 <- 21.24.3; .5 <- .4; .6 <- .5; .7 <- .6; 21.24.9 <- 5m92.3 and 21.24.7; 21.17 <- 21.24.3. Linear chain; unblock by finishing 3.2 slices (tree-view after hzje.30.2, card qualifier register-or-exempt).
- p6ga.64 <- p6ga.63 (engine nested repeat reset): one engine slice, Grenda.
- p6ga.8.85 <- p6ga.8.90 (SWC --swc-* custom properties): plan decision.
- p6ga.8.6 <- 8.4, 8.7; p6ga.8.31 <- 8.4, 8.8; 8.18.3 <- 8.18.2; 8.18.5 <- 8.18.4.

## Gaps (proposed beads, text only)
1. "wasm-visual budget: raise or structurally relieve 201,100 gzip limit". Parent p6ga, P2. p6ga.70, .68, .69 and 5m92.32.8 all queue behind a 1 byte overage; no bead owns the strategy (rule is never raise budgets). Checked bd list --all: none.
2. "Chevron icons for calendar nav (qkj5.488)" is cited in handoff notes; exists in qkj5, no gap.

## Stale or suspect
- p6ga.68 in progress and p6ga.43.2 in progress: no running agent or open PR on either host (paseo ls). Reset to open or assign.
- p6ga.11 "Accordion visual recipe" and its P3 priority vs the epic notes calling it the one large exit item: raise to P2 or drop from exit list.
- Epic notes list p6ga.19 PNG as open but p6ga.36.2 (PNG plugin) is closed: reword.

## Questions for Garth
- Split wasm into design-data-wasm and design-data-wasm-png (published package change)?
  1. Yes, ship the split in the next release (recommended; frees raster size)
  2. Not now, only do p6ga.68 reductions
  Blocks: p6ga.36.4, p6ga.36.5, p6ga.69. If unanswered: only p6ga.68 reductions run. Evidence: bead p6ga.36.4 (queued A46), p6ga.70.
