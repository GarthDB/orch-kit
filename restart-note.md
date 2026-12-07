# Restart note (written by Orchestrator session 14, 2026-12-02 ~10:00 MST, before Garth restarts the MacBook)

After the restart: the MacBook agent sessions (me, bcca1407, the S2 author and reviewer) show as CLOSED. Repos and branches are intact; Grenda agents kept running. First actions: (1) any message from Garth re-opens me; (2) sweep: `paseo ls -g` on both hosts (Grenda: `paseo --host "$PASEO_REMOTE_PAIR_URL" ls -g`), `gh pr list -R adobe/spectrum-design-data --author @me`, `asks_ask_list`; (3) re-prompt closed MacBook agents (send_agent_prompt to the full id revives a closed session); (4) check Grenda agent status/activity: their finish notifications went to the old session and are lost (get_agent_activity limit 1 holds the final message).

## MacBook agents (full ids)
- 8e69db0f-6411-4347-a534-bb02a53f4db0 Author validation S2 (PR #2355, bead 9fe.23), workspace wks_473f180089c43551, branch feat/validation-rule-options, build dir ~/sdd-targets/vs2. ROUND 2 in progress (rename claims: keep inputType; DROP pattern on text-area; no checkbox errorMessage; merge main; gate; full render-compare --expect; behavior test --all; short report). Re-prompt it with: continue round 2 of PR 2355 per the earlier message (head 9ebf87b64 at last look).
- 42efb5f2-01e3-4dfc-b995-d1b607004dca Reviewer #2355 (idle, round 1 CHANGES done), workspace wks_1911a54b9ba22aef (checkout-pr), build dir ~/sdd-targets/rev2355. After the author's round 2: narrow re-check, then merge under the data-only rule (A936: reviewer APPROVE + CLEAN, only advisory Render compare may be red) and clean up.
- bcca1407-e3fa-4f31-ab71-39b9591ab7bd = the OTHER session ('We are adding behavior contracts', owns the hub S4 author e5287e1c on Grenda). Not mine. It asked: message it ONLY about S4 or behavior.rs order.

## Grenda agents (serverId srv_LFXZuxIhxhb3; use `paseo --host "$PASEO_REMOTE_PAIR_URL"` for archive)
- c6c9b865-33be-4b9b-b83c-3e75ff694dc9 Author group-disabled (PR #2356, bead k3s3), workspace wks_5b937c43a75b1170, branch feat/behavior-group-disabled, build dir /Volumes/FERRIS-DATA/targets/groupdis. Doing a PREP round (final-head gate + full behavior test + render-compare + wasm size pair + CI + CLI-version case). Then: start a Grenda REVIEWER (checkout-pr 2356, brief like tasks/review-*.md; focus: skipAll opt-in design: group wins over an enabled item (decided), SPEC-119 skipAll check, mutations, existing vectors unchanged, tab-stop guidance in the spec, CLI version case), then a click-only merge ask (spec + schema). After merge: engine slice 796x (pins.parts must pin collection.item parts) and the disabled-group vector for the segment contracts.
- e5287e1c Author hub S4 behavior graph (other session's, wks_956716a634a5895e).

## PRs
- #2356 group skipAll: CLEAN at last look, unreviewed.
- #2355 validation rule options: BLOCKED (author round 2).
- #2348 Version Packages: OPEN: the 17:00 Denver release window: check `.changeset` on origin/main equals what it consumes (comm of `git ls-tree .changeset` vs `gh api repos/adobe/spectrum-design-data/pulls/2348/files` removed files), save the package list to ~/orch-kit/pk-2348.txt, file ONE release ask (P2 followup, send action 'Merge #2348 once checks pass, then verify', subscribe true). HOLD changeset-carrying merges from 16:30 until verified. CLI is 0.63.16 UNTAGGED: this release tags design-data-cli@0.63.16; after it run the requires.cli gate (CURRENT_CLI=<new binary> ASSET=... bash tools/cli-minimum-gate/gate.sh; requires.cli stays 0.63.10 unless it fails). npm publish is in the SECOND Release run (after the Homebrew bump merges). Verify with npm view per package.
- Old PRs not ours: #1482 #1174 #1108 #1105 #694.

## Open asks
- A40 this restart (resolve when done). No other open asks at the time of writing (A1-A39 resolved, A37 disk cleanup done).

## Rules in force (since this session)
- Merge only after the human's CLICK on the ask (an ask goes in_progress when clicked: check `asks_ask_list` status: open = NOT clicked; do not merge on a 'checks passing' notification alone). Data-only/docs PRs: merge myself under A936 after reviewer APPROVE + CLEAN. Engine PRs: auto-merge trial A813 until 2026-12-12 only when no spec text/schema/release/rule change; spec+schema = click-only.
- CLI version: bump sdk/cli/Cargo.toml + sdk/Cargo.lock only if main's current version is TAGGED (git ls-remote --tags origin 'design-data-cli@*'); release.yml tags only when no changesets are pending, so untagged-ahead is the normal state; a Cargo conflict = redo, never keep both. (bd memory cli-tag-rule-2026-12-02)
- Every merge makes the others BEHIND: `gh pr update-branch N` then wait for Rust+Node (16-25 min); update only the PR about to merge.
- MacBook cap 2 building agents (local-overlay.md), ONE heavy job at a time when load < 8 (a full pr-gate/nextest spikes load to 50). Grenda: wait while 1-minute load > 12 before each heavy job (load hit 106 once; outage at 144 in the past); Grenda's SYSTEM disk is ~99% full (18 GiB free): scratch on /Volumes/FERRIS-DATA, never ~ or /tmp; cause of the full 1.8 TB volume unidentified.
- MacBook temp: render-compare-* dirs under /private/var/folders/lv/cnbsxznj0z3c_3r74g6xr0h40000gq/T pile up (delete those older than 4h); the Paseo app restarted several times earlier (Garth updating Paseo).
- Workers have role=worker labels (no asks MCP). Compose briefs with ~/orch-kit/compose-brief.sh and PASTE the text (never $(...)); Grenda prompts inline; no internal ids in public PR bodies.
- Beads: Grenda checkout has its own beads DB: agents there must NEVER run bd; I write beads on the MacBook.

## Queued work (not started)
- A2UI: 9fe.21 summary document block (SPEC-128+, sdk validate rules + MCP, Grenda author; heavy), 9fe.18 registry/events.json (ask before: may touch behavior.rs), 9fe.24 validation engine (after S4 merges; builds on S4's Session; edits the runner). 0hq5 error-row fix (any-of presentWhen or recipe binding; needs Figma). dw89 inputType vs S2 `type` source conflict. 0ybo checkbox errorMessage. 
- Behavior: R-list (hd0g.6.6) after group-disabled merges (group.rs), then C-pick (hd0g.6.8), C-menu, R-type; C-cal (calendar contract, hd0g.17.6), table/tag-field (5m92.22.5 context collision first). Segment disabled-group vector + 796x pins after #2356.
- State-pin chain hzje.30: H4 fields (about 38 records, serialize with 5m92.5.3.4), H5 default-not-a-state, H6 tail; H3b gxla (5 render-changing pins); 4kjy sheet generator block id nit.
- Process beads: uzz8 relative latency budget, 8no8 confirm the mcp AVA flake is gone (watch ~30 Rust runs), k3s3 done in PR.
- Engine trial review reminder 2026-12-12 (A813/A945): file a P4 ask then. orch-kit bead .1 metrics review.
