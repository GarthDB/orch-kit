# hd0g Behavior contract rollout: weekly groom 2026-12-06 (P1 epic)

## Where it stands
38 open descendants; 9 direct children open (phases 4, 5, 5b, 6, 7 plus 4 P3 follow-ups), 29 closed; 47 closed this week (best pace of the three epics). origin/main has 69 behavior files including menu (#2447, hd0g.6.7 done), calendar and tabs. In flight: picker + combo-box contracts (author bb064b0, Grenda, hd0g.6.8), R-list part 6 combo-box virtual focus (b784998 idle, Grenda). No open hd0g PR yet. Version Packages #2440 is open (release window).

## Ready next (up to 6)
1. hd0g.6.8 C-pick picker + combo-box: running (Grenda, bb064b0). Data only; G1 per component. Conflicts: none.
2. hd0g.6.9 R-type typeahead (runner, prefix match, clock reset): Grenda; G4 behavior.rs; Cargo bump G5. One sdk/core slice at a time.
3. hd0g.6.13 group-level activate event when choose mode is none: Grenda; G4 behavior.rs. Do it right after or with hd0g.6.9 (same file: serialize).
4. hd0g.6.10 C-ovf menus inside button-group/action-group/breadcrumbs: MacBook; data. After hd0g.6.8 merges; conflicts with hd0g.4.13.
5. hd0g.7.13 C-tagfield: MacBook; data; G3 only if it touches intents.json/facets.json.
6. hd0g.5 children (hd0g.5.16 two-thumb slider isRange, hd0g.5.17 isReadOnly): MacBook; data; contract fields need schema/runner agreement (L-21).

## Blocked
- hd0g.36.3 (composition PR 3: date-picker contract) <- hd0g.36.4. Decided: A106 a, allow alias.event in transition.on (schema, owner click-merge). Path: author a schema+runner slice, size-check wasm-behavior headroom (~1.1 KB gz) first, owner merges.
- hd0g.17.7 (date-picker contract) <- hd0g.36.
- hd0g.4.13 (button-group overflowMode) <- hd0g.36 (A779 wants it after R-list and R-ovl, both done).

## Gaps (proposed beads, text only)
1. "Schema: allow alias.event in behavior transition.on (A106 a)". Parent hd0g.36, P2. Description: widen intent pattern at packages/design-data-spec/schemas/behavior.schema.json line 230 and the runner dispatch, size-check wasm-behavior. hd0g.36.4 is the source-conflict bead and carries the decision but no implementation bead; checked bd list --all, none found.
2. "Release window: cut CLI after R-type/hd0g.6.13 bumps" is orchestrator work, not a gap.

## Stale or suspect
- hd0g.8 (phase 7) shows READY but its notes say NOT STARTED; it depends only on a closed decision. Do not start until hd0g.5, hd0g.6, hd0g.7, hd0g.17 close.
- hd0g.6, hd0g.7, hd0g.5, hd0g.17 are phase umbrellas listed ready; real work is in children.
- hd0g.36.4 title says "source conflict" but it is decided (A106 a): retitle to the implementation.
- hd0g.34.17 "Hub behavior-map test fails on clean main (radio-group Space role)": recheck on current origin/main (not verified here).

## Questions for Garth
- Spec/schema merge: allow alias.event in transition.on.
  1. Merge the schema change when the author PR is green (recommended; A106 a)
  2. Hold until after the next release
  Blocks: hd0g.36.3, hd0g.17.7, hd0g.4.13. If unanswered: author proceeds, PR waits for your click. Evidence: packages/design-data-spec/schemas/behavior.schema.json:230, bead hd0g.36.4.
