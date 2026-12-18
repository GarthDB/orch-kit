# Lessons

A candidate is promoted into `.ai/rules/orchestrated-work.md` (via a PR) when its Count
reaches 2 and Garth approves the ask. After promotion, move it to `## Promoted` with the
PR number. Keep each rule under 40 words.

Seeded 2026-11-28 from session 10 (orchestrator answers and 14 author timelines).

## Candidates

### L-2 Optional parts need presentWhen
- Count: 1 (#2239). Category: missing-presentWhen.
- Evidence: "help-text anatomy missing presentWhen (phantom 18 px row, ~36 goldens baked
  in the wrong height)".
- Proposed rule (Author: render changes): "Every optional anatomy part has a `presentWhen`
  copied from the precedent component. Render with the option off and confirm no empty
  row or gap."

### L-3 Never draw a wrong color: leave the combination unbound
- Count: 1 (#2242). Category: meaning-wrong-render.
- Evidence: "saturated blue … with a dark label (contrast fail)"; orchestrator: "Do NOT
  draw a wrong color".
- Proposed rule (Author: render changes): "If source records resolve to a color that
  Figma or S2 contradict for a state combination, do not bind that combination. Leave it
  unbound and report a source-conflict gap."

### L-4 Disabled wins over selected
- Count: 1 (#2242). Category: state-precedence.
- Evidence: "a selected + disabled item (Archive) draws an enabled dark label".
- Proposed rule: "Golden matrices include selected+disabled. Disabled colors take
  precedence over selected for content (label, icon, chevron)."

### L-11 pr-gate prints the failing target's errors
- Count: 1 (retro trial on #2242: the agent could not find round 1's failing step in a CI
  log full of SPEC-009 warnings). Category: env-friction.
- Proposed change (tooling, not a rule): pr-gate's summary prints, for each failed target,
  its `error` lines (up to 20) under the table, and `--log-failed`-style hints for CI.

### L-13 No-key / no-emit test vectors must assert every step
- Count: 1 (#2223). Category: vacuous-test.
- Evidence: "`emit` is per step ... only `PageDown` is checked" (review-2223 M1).
- Proposed rule (Author: behavior contracts): "A vector asserting nothing fires needs an `expect` after every step, not only the last. Mutate: bind a key to submit and confirm the suite fails."

### L-14 PR body claims come from output of this head
- PROMOTED 2026-11-29 (A887, PR #2288 merged).
- Count: 3 (#2244, #2246, #2250). Category: pr-body-or-changeset.
- Evidence: #2250 "PR body '1116 warnings before and after' is not true ... 1389 vs 1393"; #2246 "body says 'no new warning mentions select-box-group'. Validate gives two"; #2244 "body numbers differ from what I measured" (all reviewer reports).
- Existing rule nearby: "Gates, with the commands actually run" (orchestrated-work.md); too general. #2250 also lacked a pr-gate table and left stale anatomyReview.notes.
- Proposed rule (Author: PR body): "Every number or 'no new X' claim in the PR body is pasted from a command run on the final head, before and after. Re-check after merging main. Update anatomyReview.notes when the data reverses them."

### L-16 Strip GitHub autolinks pasted into rule files
- Count: 1 (#2314). Category: pr-body-or-changeset.
- Evidence: "contain `[`3600000`](https://github.com/adobe/spectrum-design-data/commit/3600000)`: GitHub's commit-hash autolink got pasted into the rule file" (2314-reviewer-r1).
- Proposed rule (Author: rule/doc edits): "After pasting text from GitHub, grep the diff for `](https://github.com/` autolinks around bare numbers and replace them with plain text before `pnpm ai:sync`."

### L-17 No internal ids in the PR body
- Status: PROMOTED 2026-12-05 (PR 2424 merged, ask A51/A52).
- Count: 3 (#2327, #2398, #2399). Category: decision-id-leak.
- Evidence: "should-fix (process/public-repo hygiene): PR body contains internal ids (A953, bead id); pr-gate body scan fails" (2327-reviewer-r1). Reviewer verdict APPROVE, so cost was a fix, not a round. #2398: "pr-gate row 'PR body scan FAIL internal id in PR body (hd0g.17.8)'" (2398-reviewer-r1, CHANGES). #2399: "BLOCKER (process): PR body names bead spectrum-design-data-p6ga.21.24.3.2; pr-gate PR body scan FAIL" (2399-reviewer-r1, CHANGES; a round).
- Proposed rule (Author: PR body): "The repo is public: no ask ids (A###), bead ids or decision ids in the PR body or changeset. Run the pr-gate body scan and read its result before opening."

### L-18 render-compare FAILs on an expected new spec-sheet row
- Count: 4 (#2327, #2399, #2422, #2442). Category: engine-gap. #2442: Render compare red on the head; claude r1: "Reported FAIL only because of scene 1207 + sheet row/pages diffs (expected, owner-accepted metadata gate)" (2442-reviewer-r1), no round cost. #2422: render-compare job red on two runs, no error line in the failed log; reviewer: "Tool prints FAIL for those, intended" (36 date-picker sheet scenes differ by design; 2422-reviewer-r1), no round cost. #2399 r2: "Render compare CI FAIL ... spec-sheet rows lost 12 / gained 6, all in illustrated-message; harness needs expectations" (2399-reviewer-r2); fix was a render-compare-expect block, and it cost round 2.
- Evidence: "render-compare --changed ... FAIL flag comes only from picker and combo-box spec sheets gaining one row (`items | array`)" (CI Render compare job red, run 46668528141).
- Proposed change (tooling, not a rule): render-compare treats a gained Options row as expected when the PR adds the option, or accepts an EXPECTED block in the PR body, so a new option does not turn CI red.

### L-19 Every PR body edit re-runs Render compare
- Count: 2 (#2379 and #2385, 2026-12-03). Category: env-friction.
- Evidence: render-compare.yml reruns on `edited` events when the body changed (it carries the Expected diffs) and cancels the previous run (concurrency cancel-in-progress). Engine PRs take 14 to 22 minutes, so each body fix restarted a long run; several runs were cancelled; #2379 had already passed on its exact head when a later body edit started a second run.
- Proposed rule (Author): "Edit the PR body only before the last push, or batch your body edits in one `gh pr edit`: every body edit re-runs Render compare and cancels the run in progress."
- Status: PR 2386 merged 2026-12-03 (ask A37, no workflow change). Promoted.

### L-20 Flat scope field wins over scope.options in every reader
- Count: 1 (#2399). Category: state-precedence.
- Evidence: "row_conditions() inserts flat keys first, then scope.options (overwriting) ... scope::descriptive() lets flat win" (2399-neon-r1 and reviewer-r1: precedence untested, swap kept all 18 tests green).
- Proposed rule (Author: engine/data readers): "A new reader of scope fields lets the flat field win over scope.options, as scope::descriptive() does. Add a test with the same key in both holding different values."

### L-22 Update component baselines.json when recipe lint counts move
- Count: 1 (#2442). Category: gate-mismatch.
- Evidence: "`Rust` failed on recipe_lint_baseline ... SPEC-130 switch: 9 warnings, baseline allows 0 ... baselines.json was not updated in the PR" (2442-reviewer-n-r1, CHANGES; cost round 2). Claude r1 APPROVED and missed it.
- Proposed rule (Author: data/recipe changes): "After a recipe or visuals change, run `cargo test -p design-data-core --test recipe_lint_baseline` and update the component's baselines.json (UPDATE_RECIPE_BASELINE=1) for lowered and new SPEC counts."

### L-23 Extractors need guards against silent under-extraction
- Count: 1 (#2446). Category: vacuous-test (silent under-extraction).
- Evidence: "Renaming `token(` to `tk(` ... leaves names=1771 ... exit 0, with tokenCalls falling from 465 to 0 (reproduced)" (2446-reviewer-r1, CHANGES); neon: "`export const <name>Token` silently under-extracts" (2446-reviewer-n-r1, CHANGES).
- Proposed rule (Author: extractors/scanners): "Every scanner that parses source by pattern fails (nonzero exit) when a known construct, import alias or helper form is present but unmatched. Add a test that renames or aliases a helper and expects failure."

### L-24 Run the selftest of every tool whose output classification you change
- Count: 1 (#2542). Category: gate-mismatch.
- Evidence: "tools/render-compare/selftest.sh:38,46-48 still expects 0 for an accessibility-only sections change (now fails)" (2542-reviewer-n-r1-final, CHANGES; cost round 2). Claude r1 APPROVED and missed it.
- Proposed rule (Author: tooling/engine changes): "When a change alters what a tool reports (a section no longer neutral, a new FAIL), run that tool's own selftest (for example tools/render-compare/selftest.sh) and update its expectations in the same PR."

### L-25 Adding a field to a shared tool output: grep its consumers and regenerate snapshots
- Count: 2 (#2546, #2651). #2651: a changed CLI default (#2649, `query` compact) missed a caller in tools/platform-usage/report.mjs; reviewer r1 CHANGES, the PR title said "every caller". Category: precedent-not-copied (consumer not updated).
- Evidence: "adding `attribute` to `statesView` rows breaks `lookup.mjs` (treats it as a state) and leaves the checked-in skill snapshot failing snapshot.test.js" (2546-reviewer-n-r1, CHANGES; cost round 2). Claude r1 APPROVED.
- Proposed rule (Author: tool output changes): "When a tool or view gains a field, grep every consumer of that output (for example design-data-skill lookup.mjs) and regenerate checked-in snapshots built from it, in the same PR."

### L-26 pr-gate must run the repo-built design-data CLI
- Count: 3 (#2563, #2564, #2614). Category: env-friction.
- Evidence: "pr-gate warned 'no built CLI in target dir', PATH had design-data 0.63.16 and the test needs 0.63.21+" (2563-reviewer-r1); "pr-gate had no built design-data CLI on PATH ... platform-capture:test FAIL, moon ci FAIL" (2564-reviewer-r1); "pr-gate on my run used a stale CLI (`/opt/homebrew/bin` 0.63.16, because the target dir was empty), so `root:test-swc-manifest-tokens` failed with ENOENT" (2614-reviewer-r1). All were env, not PR-caused.
- Proposed change (tooling, not a rule): pr-gate puts the worktree's built CLI first on PATH for platform-capture:test, or stops with the version it needs. Until then, the author runs `moon run platform-capture:test` with the repo CLI first.

### L-27 Reword a normative sentence: re-read every MUST and MUST NOT
- PROMOTED 2026-12-13 (owner click, PR 2594 merged).
- Count: 4 (#2565, #2579, #2582, #2620). Category: spec-text (new; no existing category fits).
- Evidence: rules.yaml SPEC-062 assert "MUST ... NOT name `context`": the first clause lost its "MUST" in a major spec release (2565-reviewer-r1 finding 1). #2579 spec/manifest.md said "a reference by uuid (... a recipe pin) still resolves", but recipes pin by name selectors, not uuid (2579-reviewer-r1 finding 5, fixed in r2). #2582 wrote a NORMATIVE MUST that 200 and "200" are one name part for `basis.name`; the engine compares them strictly (manifest_canonical.rs:212-222), so the claim was false (2582-reviewer-r1 finding 1, HIGH; the PR was closed unmerged). #2620 r1 finding 4: manifest.md said a recipe matches by uuid, but recipes have no uuid and follow the component name (2620-reviewer-r1 finding 4, nit); its swap_name MUST named only component-bearing fields while the code replaces any string equal to the name (2620-reviewer-r1 finding 3).
- Proposed rule (Author: spec text): "After rewording a normative clause in rules.yaml or a spec doc, read each MUST and MUST NOT back against the code and the conformance fixture before pushing."

### L-29 A new validation rule needs a valid layered case
- Count: 1 (#2569). Category: false-positive (new; no existing category fits).
- Evidence: "MANIFEST-012 false positive ... A query override `property=gap` followed by an exception for one uuid it covers warns 'both change <uuid>' (reproduced). That is a legitimate broad-then-specific layering" (2569-reviewer-r1 finding 1; round 2 narrowed the rule).
- Proposed rule (Author: validation rules): "Every new validation rule ships with one valid input that uses the layering the spec allows (a broad query override plus a specific uuid exception) and asserts no diagnostic."

### L-30 Re-run the studio-guide e2e after changing manifest validation
- Count: 1 (#2569). Category: gate-mismatch.
- Evidence: failed log of CI run 48928681032 (head 0650ddc69, job Rust integration tests): "not ok 3 - limit: No collision check ... got exit 1" and "not ok 5 - limit: No `reason` anywhere (variant 1) ... got exit 0". Main had just gained PR 2575, which made the guide executable.
- Proposed rule (Author: manifest and validation changes): "After changing manifest validation or diagnostics, run `node --test .github/scripts/studio-guide-examples.e2e.test.mjs` on the head you will merge; its limit cases assert exit codes."

### L-28 A rename or write whose target matches several records must fail
- Count: 1 (#2579). Category: silent-failure (new; no existing category fits).
- Evidence: "a legacy-slug target on a scale or colorScheme set renames one member and leaves the set split ... `Ok`, no warning" (2579-reviewer-r1 finding 1; fixed in round 2 by MANIFEST-013, "renames 2 tokens; a rename targets one token").
- Proposed rule (Author: data writers): "A write whose target resolves to several records fails with an error naming the count. Test a multi-match target; a silent first-match is a bug."

### L-31 Keep formatter and lockfile churn out of the diff
- PROMOTED 2026-12-13 (owner click, PR 2595 merged).
- Count: 2 (#2579, #2582). Category: scope-churn (new; no existing category fits).
- Evidence: "studio-guide-examples.e2e.test.mjs has about 16 unrelated lines changed (trailing commas removed in unrelated calls) ... prettier --check fails on the head" (2579-reviewer-r1 finding 3). #2582: "pnpm-lock.yaml gains a `deprecated:` line for glob@13.0.6 ... a pnpm install side effect" (2582-reviewer-r1 finding 2).
- Proposed rule (Author: all): "Before the final push, `git diff origin/main --stat` lists only files your slice needs. Revert formatter or lockfile churn you did not mean to change."

### L-32 Compare tool versions by exact token, not substring
- Count: 1 (#2580). Category: correctness (new; no existing category fits).
- Evidence: "Version check is a substring match: `[[ "$3" == *"$4"* ]]`. Repo 0.63.2 accepts PATH 0.63.26 or 10.63.2x; repo 0.63.26 accepts '0.63.26-beta.1'" (2580-reviewer-r1 finding 1; r2 switched to an exact token match).
- Proposed rule (Author: tooling): "Compare version strings by equality on the parsed token, never by substring. Test a prefix pair (0.63.2 against 0.63.26) and expect a failure."

### L-33 A loader must not swap a non-empty source for an empty one silently
- Count: 1 (#2593). Category: silent-failure.
- Evidence: "a registry that parses and has the right shape but `values: []` is accepted silently, replacing the embedded vocabulary with nothing (`states` empty adds 541 validate warnings and breaks `behavior test` vectors with no registry warning)" (2593-reviewer-r1 F2; r2 added the empty-values fallback with one warning).
- Proposed rule (Author: data readers): "A reader that replaces a built-in vocabulary with a file warns and falls back when the file is empty or unreadable. Test an empty file and check that every command reading it shows the warning."

### L-34 A destructive --out must refuse the source dataset
- Count: 1 (#2605). Category: data-loss (new; no existing category fits).
- Evidence: "`apply --out <the source dataset> --force` (by reading, not run): the dirs are deleted after load, then fields/ and registry/ are copied from a source that no longer exists" (2605-reviewer-r1, Low 2). Fixed in r2: "all refused before deletion with 'unsafe --out ... overlaps the dataset'" for the root, a child, the parent, a `..` path and a symlink (2605-reviewer-r2).
- Proposed rule (Author: commands that delete or overwrite a directory): "A command that deletes or overwrites its output dir refuses an output that is, contains, or sits inside its source, after resolving symlinks. Test each overlap form."

### L-35 Run mutants in a real copy, never through a symlink
- Count: 1 (#2605). Category: env-friction.
- Evidence: "My first mutant run used a scratch tree whose `packages/` was a symlink to the real worktree, so the author's own failure repeated: the mutated apply overwrote tracked files under packages/design-data in the PR worktree (336 files)" (2605-reviewer-r2). The author's earlier failure is named there but its report is not on disk.
- Proposed rule (Reviewer and author): "Mutation runs use a copy of each data dir, never a symlink into the worktree. Check `git status` in the worktree after every mutant."

### L-36 Bump the cache schema when a cached table's shape changes
- Count: 1 (#2606). Category: correctness (new; no existing category fits).
- Evidence: "No CACHE_SCHEMA_VERSION bump is not safe ... Reproduced: base CLI builds the cache ... then the head CLI reads that cache ... and reports every mode set with no modes" (2606-reviewer-r1, finding 1, should-fix). r2 bumped to 5 (2606-reviewer-r2).
- Proposed rule (Author: cache and index writers): "A change to what a cache stores bumps the cache schema version, even when the source format is unchanged. Test an old-binary cache read by the new binary."

### L-37 Rename many entries in two phases, and refuse reserved target keys
- Count: 1 (#2621). Category: engine-gap.
- Evidence: "`IdentitySide::rename_mode_set` is applied one entry at a time over a HashMap ... swap [A->bb, B->aa]: identity ends `bb -> B's id` and `aa` has none" and "renaming platform set `aa` to `property` rewrites a token ... token data destroyed" (2621-reviewer-r1, CHANGES). Fixed in r2 (two-phase, MANIFEST-013).
- Proposed rule (Author: engine renames): "A rename over several entries applies in two phases (remove all old keys, then insert all new), with a test for a swap and a chain. A new name must not be a reserved or existing key of the name object; refuse it with a rule ID and never overwrite."

### L-38 Compare a rerun's target copy without the operation's own bookkeeping
- Count: 1 (#2627). Category: engine-gap.
- Evidence: "rerunning an interrupted token move with any different `--version`, `--proposal` path or `--date` ... is BLOCKED as 'already holds a token with different content (MANIFEST-009)'" (2627-reviewer-r1 finding 2). r2 fixed it: the copy is compared minus its own move entries, and the rerun completes.
- Proposed rule (Engine changes): "A multi-file operation that is rerun after an interrupt must compare the target copy with its own bookkeeping entries removed, so new flags can finish it. Test the rerun with different flags."

## Ignored rules (already in orchestrated-work.md, broken anyway)

- "Never `git stash`": 9315 "I ran `git stash` by mistake". 1 occurrence.
- "Report only commands you actually ran": 1b59 "I did not diff the list" (disclosed). OK.
- "Mutation check for every new behavior or binding" (rule since #2205, 2026-11-26): #2244 opened 2026-11-28; survived mutations in check_relations (2244-reviewer-r1). 1 occurrence.
- "Every number or 'no new X' claim in the PR body is pasted from a command run on the final head" (L-14, promoted 2026-11-29): #2375 (opened 2026-12-03) 2375-reviewer-r2: "'behavior test --all: 1272 passed' is stale; head gives 1273 passed ... pr-gate table header says 9d5611aaf, but the head is 480e5b423 after the main merge". 1 occurrence.
- "Mutation check for every new behavior or binding": #2419 (2026-12-05) 2419-neon-r1: `start_composed_sets_a_composed_option` "survives mutating `start.composed` away" (vacuous-test; fixed in r2). 2 occurrences with #2244.
- L-14 PR body numbers: #2421 (2026-12-05) 2421-reviewer-r1: "PR body omits SPEC-066/069/071 deltas" (low, no round). 2 occurrences with #2375.
- L-6 Copy the precedent exactly: #2426 (2026-12-05) 2426-reviewer-r1: deprecatedIn "15.9.1" is the released version; precedent #1503 used the NEXT release (nit, no round). 1 occurrence.
- L-14 PR body claims: #2447 (2026-12-06) 2447-reviewer-r1: "PR body says it 'gains key rows'" but the Keyboard block lost rows (medium, fixed in round 2 via container handles). 3 occurrences with #2375, #2421.
- L-14 changeset/PR text: #2442 r2 (2026-12-06) 2442-reviewer-r2: changeset "Rendered output is unchanged" stale after the stroke drop (medium). 4 occurrences.
- L-14 PR body claims: #2466 (2026-12-07) 2466-reviewer-n-r2: "Paragraph 1 ... still says 537 join endpoints ... while the Mismatch report has round-2 counts" and a stale pr-gate header sha (low, no round). #2471 (2026-12-07) 2471-reviewer-r1: "'resolve to a declared part' in the PR body overstates card and coach-mark" (low, no round). 6 occurrences.
- Mutation check for every new behavior or binding: #2488 (2026-12-08) 2488-reviewer-r1-neon: "Dropping the `when` guard in `Group::trace()` survives all tests" (vacuous-test, medium, fixed in r2). #2501 (2026-12-08) 2501-reviewer-r1: removing the undeclared-component `.filter(...)` "completely passes all 7 unit tests" (medium, fixed in r2). 4 occurrences with #2244, #2419.
- L-14 PR body claims: #2488 2488-reviewer-r1-neon: pr-gate header "omits head SHA" and test checkbox unticked (low). #2501 2501-reviewer-r1: "PR body still shows `### pr-gate (33ac59290 vs 34f7ba6cf)` from before commits" (medium, stale after merge of main; fixed r2). 8 occurrences.
- Mutation check for every new behavior or binding: #2522 (2026-12-09) 2522-reviewer-r1: M4 "drop schema field ... SURVIVES" (vacuous-test, fixed r2); r2 nit: merge-instead-of-replace and hardcoded-source mutants survive the sheet test. 5 occurrences.
- L-6 Copy the precedent exactly: #2522 2522-reviewer-r2: top-level `intents` uses `#/$defs/name` while every other intent field uses `#/$defs/intent` (nit, no round). 2 occurrences with #2426.
- Mutation check for every new behavior or binding: #2523 (2026-12-09) 2523-reviewer-r1: author's default-staticColor test "is shadowed by the earlier explicit-pin step ... dropping the non-default condition passes all author tests" (vacuous-test, fixed in r2 commit b0b03fb34); r2 M5 (static_pin moved before explicit_pins) still survives. 6 occurrences.
- L-14 PR body claims: #2523 2523-reviewer-r1: "body's wasm-visual FAIL / moon ci FAIL rows are stale/load-caused; body should be refreshed with a passing table" (nit, no round). 9 occurrences.
- L-14 PR body claims: #2508 (2026-12-09) 2508-reviewer-r1: "body says 37 lines remain without listing them" (card.json records 3-5 and drop-zone 47 unlisted; low, no round); body pr-gate table showed sdk:test/wasm-visual FAIL from host load. 10 occurrences.
- L-14 PR body claims: #2524 (2026-12-09) 2524-reviewer-r1: "Body lacks a pr-gate table for the head (pr-gate WARN)" (nit, no round). 11 occurrences.
- "Never `git stash`": avatarsel author (2026-12-10, S3b) ran `git stash -q` once and popped it within seconds, stash list unchanged (self-reported). 2 occurrences with 9315.
- L-14 PR body claims: #2542 (2026-12-10) 2542-reviewer-n-r1-final: "PR body counts 6 equal/53 ratchet; Neon measured 8 equal/51 ratchet" (low, fixed in r2); r2 "body says 30 tests, now 31" (nit). 12 occurrences.
- Mutation check for every new behavior or binding: #2542 2542-reviewer-r1-final: "surviving mutant M4 (tab-stop in root rule)" (low, no round). 7 occurrences.
- L-14 PR body claims: #2544 (2026-12-10) 2544-reviewer-n-r2: "PR body ## Description is corrupted mid-sentence with a duplicate pr-gate table" (medium, body-only round 2). 13 occurrences.
- Mutation check for every new behavior or binding: #2544 2544-reviewer-r1 / n-r1: "drop r=0 reset -> NO test fails" (low, fixed by test(pr-gate): cover sep reset across headings). 8 occurrences.
- L-14 PR body claims: #2545 (2026-12-10) 2545-reviewer-r1: changeset "Two conformance vectors cover the open and closed cases" while the PR adds one (medium, round 2); 2545-reviewer-r2: pasted pr-gate table ends "PR body freshness | FAIL ... PR head is ec80c0ee6" (medium, round 3 body-only). 14 occurrences.
- L-14 PR body claims: #2546 (2026-12-10) 2546-reviewer-n-r2: "| PR body freshness | FAIL: PR body table is for 6298b67eb but the PR head is 4f53587ec |" pasted into the body (low, body-only). 15 occurrences.
- Mutation check for every new behavior or binding: #2546 2546-reviewer-n-r1: new JS tests do not cover componentBindings or seen key dedup (both mutations survive; fixed r2). 9 occurrences.
- Mutation check for every new behavior or binding: #2565 (2026-12-11) 2565-reviewer-r1 mutation 3: schema `anyOf [part|between]` deleted and "SURVIVES (cli_platform 51 + doctor 9 pass)" (should-fix/test-gap, no round). 10 occurrences.
- "Every baseline change needs a reason" (L-5, promoted 2026-11-28): #2563 (2026-12-11) 2563-reviewer-r1 finding 1: body gives reasons for 2 of 4 SPEC-067 lines; counter colour and action-group gap unexplained (nit, no round). 1 occurrence.
- "No dead or duplicate bindings" (L-7, promoted 2026-11-28): #2563 2563-reviewer-r1 finding 3: `align: center` on container and content survives removal (nit, no round). 1 occurrence.
- L-14 PR body claims: #2554 (2026-12-11) 2554-reviewer-r1 findings 1-2: body says render-compare "4 sheets differ ... floating-action-button is outside its set" (5 on head) and pasted pr-gate table has "PR body freshness FAIL" from an older run (low, no round). 16 occurrences.
- L-14 PR body claims: #2563 2563-reviewer-r1 finding 2: pr-gate table has no `### pr-gate <sha> vs <base>` heading; body says "PR body scan: skipped: no PR yet" (nit, no round). 17 occurrences.
- L-14 PR body claims: #2564 2564-reviewer-r1: body table not headed by sha; claims "design-data:validate cached", "sdk:test cached" instead of runs on the final head (nit, no round). 18 occurrences.
- L-14 PR body claims: #2565 2565-reviewer-r1 finding 8: body says "render-compare was not run" and "AJV was not run"; CI ran render-compare and reviewer ran AJV (nit, no round). 19 occurrences.
- Mutation check for every new behavior or binding: #2569 (2026-12-11) 2569-reviewer-r1: mutants 010 `all`->`any` and the 011 name-subset branch survive the full suite (vacuous-test, round 2). r2: one mutant (dropping `t == target`) still survives.
- Mutation check for every new behavior or binding: #2579 (2026-12-12) 2579-reviewer-r1: four mutants survive the 1638-test suite (legacy-key-and-axes collision arm, MANIFEST-010 ignoring `name`, MANIFEST-013 removed from the diagnose list, non-object `name` guard). r2 kills them; one survivor remains (`concept_id_index` branch) (vacuous-test).
- L-14 PR body claims: #2580 (2026-12-12) 2580-reviewer-r1 finding 3: the table row "WARN: no built CLI in target dir (target not affected)" is not the run's output; the real line names both versions. CLA and tests boxes unticked (low, fixed in r2).
- Mutation check for every new behavior or binding: #2593 (2026-12-13) 2593-reviewer-r1 F1: the cache-hit `load_dataset_registry` call and the migrated `behavior::run_dir` both survive the whole core suite (fixed in r2). The rule predates the PR; 1 round lost.
- L-14 PR body claims: #2592 (2026-12-13) 2592-reviewer-r1: body headline "5x" holds for `platform doctor ios` only; `validate ios` is unchanged (1.57 s both), and the pr-gate table still says "PR body scan: skipped: no PR yet". Rule: "Every number ... is pasted from a command run on the final head."
- L-14 PR body freshness: #2593 (2026-12-13) 2593-reviewer-r2 (5): the body table was written before the final push (freshness WARN, "22 min" moon ci); body needed one more edit. Rule: "Re-check after merging main" and final-head paste.
- L-14 PR body freshness: #2594 (2026-12-13) merged with pr-gate row "PR body freshness FAIL: table is for 4a0184abb but the head is bd3eb77e1" after a merge of main. Rule: "Re-check after merging main."
- Mutation check for every new behavior or binding: #2580 (2026-12-12) 2580-reviewer-r1: pr-gate.sh glue has no test; dropping the no-CLI echo, the `exit 1` and the `cli_missing_result` call all survive (vacuous-test). r2 kills the last two; the built-branch echo still survives.

- Mutation check for every new behavior or binding (rule since #2205): #2604 (2026-12-14) 2604-reviewer-r1: surviving mutants on TokenIndex::build, facet_counts and specificity::refinements (vacuous-test; fixed in r2). #2605 (2026-12-14) 2605-reviewer-r1: `write_registry` skip filter and `--force` cleanup mutants survive (vacuous-test; fixed in r2). Both are in the same PR family as the rule's earlier hits.
- L-14 PR body claims (4 more, 2026-12-14): #2604 r1 body lacked the `### pr-gate <sha>` heading (freshness WARN); #2605 r1 body still said "skipped (no PR yet)" after the rows passed; #2606 r1 body pr-gate ran before the PR existed; #2607 r1 body rows stale ("skipped: no PR yet" now PASS, CLI row differs). Each fixed without a new round or with the body-only fix in r2.
- "Re-read every MUST against the code after rewording spec text" (L-27 rule, commit 3962a100e 2026-12-13, before PR 2607 opened 2026-12-14): #2607 2607-reviewer-r1 finding 1 (MEDIUM): manifest.md says an applied facet term reaches "the behavior rules and `behavior test`", but `run_behavior_test` and `validate-dataset --platform` read foundation registries only; the author did not check the CLI path. Cost round 2 (CHANGES;APPROVE). 1 occurrence since promotion.
- L-14 changeset/PR text: #2625 (merged 2026-12-16) 2625-reviewer-r1 finding 1 (should-fix): the changeset and manifest.md say an unknown `impliesTokenTier` is MANIFEST-018 on the CLI; the CLI printed the bare schema error. Fixed in r2 with a CLI test. 1 round lost.
- L-27 spec text (rule commit 3962a100e, 2026-12-13): #2626 (merged 2026-12-16) 2626-reviewer-r1 finding 1 (medium): manifest.md says "SPEC-137 reports a value of the wrong type" for manifest values, but validate-manifest, validate --platform and query never run it. Overstated until #2625 landed. 1 round lost.
- "Mutation check for every new behavior or binding" (rule since #2205, 2026-11-26): #2626 2626-reviewer-r1 finding 5: the scaleIndex fallback branch survives (M3, dead code with the embedded registry). Fixed r2 with a test.
- CLI bump (conflicts.md G5, check `git ls-remote --tags origin 'design-data-cli@*'`): #2626 2626-reviewer-r1 (finding 9) approved "no CLI bump" on the author's "0.64.2 untagged" claim without checking the tags. r2 found design-data-cli@0.64.2 tagged and required the 0.64.3 bump. 1 round lost.
- "Mutation check for every new behavior or binding" (rule since #2205, 2026-11-26): #2627 2627-reviewer-r1 finding 1 (should-fix): mutants 12 (source still points at the record), 13 (scope.component check) and 14 (default version taken from the source) all survive. Fixed r2 with tests.
- "Mutation check for every new behavior or binding" (rule since #2205, 2026-11-26): #2647 2647-reviewer-r1 finding 1 (should-fix): mutants M7 (replacedBy as array) and M8 (empty-string deprecatedIn filter) survive. Author timeline unreadable, so the round fix is unverified.
- "Mutation check for every new behavior or binding" (rule since #2205, 2026-11-26): #2649 2649-reviewer-r1 finding 2 (should-fix): alias loop, ctx.insert and seen guard mutants all survive the 8 tests. Author timeline unreadable.
- L-27 spec text (rule commit 3962a100e, 2026-12-13): #2627 2627-reviewer-r1 finding 3 (minor): artifact-moves.md says MANIFEST-009 is info when copies are equal and error when they differ; for a token the interrupted state is the error case. Fixed r2.

## Not worker-caused (route to beads, not lessons)

- Stale hard-coded counts in tests (content-controls hosts===13, PR 2232).
- Changelog growth overflowing figma-spec-plugin payload (PR 2234).
- Load-sensitive timeouts: design-data-mcp AVA, design-data-glue, wasm-visual latency.
- Release PR #2200 failed CI 4 times for these.

### L-39 A CLI-visible default change needs a changeset in the same PR
- Count: 1 (#2649). Category: pr-body-or-changeset. Rule check: not confirmed in orchestrated-work.md; reviewer r1 cited AGENTS.md ("pnpm changeset").
- Evidence: "`git diff origin/main --name-only -- .changeset` is empty; the PR changes CLI-visible default output (breaking, per its own body)" (2649-reviewer-r1, CHANGES).
- Proposed rule (Author: changeset): "A change to default CLI output or flags gets a changeset in the same PR, naming the new default and the flag that restores the old output."

## Promoted

Each is now in `.ai/rules/orchestrated-work.md`. If a retro finds one broken again, log it
under Ignored rules.

- L-1 Gate = pr-gate, not hand-picked commands: PR #2248, merged 2026-11-28 (f341108a9).
- L-5 Every baseline change needs a reason: PR #2248, merged 2026-11-28 (f341108a9).
- L-6 Copy the precedent exactly: PR #2248, merged 2026-11-28 (f341108a9).
- L-7 No dead or duplicate bindings: PR #2248, merged 2026-11-28 (f341108a9).
- L-8 Re-run after the final merge of main: PR #2248, merged 2026-11-28 (f341108a9).
- L-9 Report order: verdict and questions first: PR #2248, merged 2026-11-28 (f341108a9).
- L-10 Do not add anatomy parts against a reviewed decision: PR #2248, merged 2026-11-28 (f341108a9).
  Later evidence (before the rule existed, so not an ignore): #2218 B4 added a `header` part
  against reviewed anatomy (review-2218.md).
- L-12 Point `$ref` at the token uuid of its own scale or state: PR #2254, merged 2026-11-28.
- L-15 Each new runner assertion or validation branch needs a failing fixture or tmp-suite test: PR #2403, merged 2026-12-04.
- L-21 Schema, spec text and runner agree on each new contract field; run validate-behaviors.js: PR 2549 (open, owner click), approved A6 2026-12-10.
- "Delete exactly your own paths, never a glob": fsfr author (2026-12-16, PR 2632 clean-up) ran a delete by extension (*.log *.sh *.py *.mjs *.md) directly in the shared /Volumes/FERRIS-DATA/t/ and did not list what it removed. Other agents use subfolders t/<slug>, so likely no loss; 1 occurrence.
