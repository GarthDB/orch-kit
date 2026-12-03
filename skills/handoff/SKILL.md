---
name: handoff
description: Hand the spectrum-design-data orchestrator over to a fresh session. Use when Garth types /handoff or asks for a new orchestrator session, when your context is long, or when your asks tools are gone for good. Writes handoff.md, starts the next orchestrator session, hands it the label, and checks its self-check. Only the session holding the orch.role=orchestrator label runs this.
---

# Orchestrator handoff

You are the OUTGOING orchestrator. This skill follows `~/orch-kit/HANDOFF-PROTOCOL.md`; read it
first and treat it as the source of truth if the two ever differ. Do the steps in order and
do not skip the checks: the last handoff nearly lost the 17:00 release ask and every in-flight
agent's finish report.

## 0. Preconditions

- You hold the label: `paseo_list_agents` shows you with `orch.role=orchestrator` (local tools
  need FULL agent ids). If another agent also holds it, stop and tell Garth.
- `git -C ~/orch-kit pull --ff-only`, then read HANDOFF-PROTOCOL.md.
- Note your own provider, model, thinking option, mode, cwd and workspace
  (`paseo_get_agent_status` on yourself). Session N+1 uses the same ones. As of session 11:
  provider `opencode/github-copilot/claude-sonnet-5.5`, mode `build`, thinking default,
  cwd `/Users/garthdb/repos/spectrum-design-data`, workspace `wks_3b7af42b984297c8` (the
  shared "Orchestrator" local-checkout workspace: do NOT put the successor in it), background false.
- Not the same as the generic `paseo-handoff` skill: this one is the orchestrator protocol
  (label, schedules, in-flight agents). If both match, use this one.

## 1. Write the handoff

1. Gather state: running and idle agents on both hosts (`paseo_list_agents`, plus `serverId` for
   Grenda), open PRs (`gh pr list -R adobe/spectrum-design-data --state open`), open asks
   (`asks_ask_list`, or `node ~/orch-kit/asks-cli.mjs ask_list '{"scope":"mine"}'`), schedules on
   both hosts (`paseo schedule ls`, with `--host` for Grenda), and `bd ready`.
2. Rewrite the top of `~/orch-kit/handoff.md` with a `## SESSION <N+1> STARTS HERE` section that
   has ALL eight headings from HANDOFF-PROTOCOL.md section 1 (In flight, Open PRs, Waiting on
   Garth, Decisions this session, Chains and freezes, Capacity, Problems seen, Next actions).
   Write "none" rather than leaving a heading out.
3. Check the section before going on:
   - Every running or idle agent you started is under In flight with its FULL id, host,
     state and next step. Their finish notifications come to you, not to the next session.
   - Every recurring duty is a schedule that finds the orchestrator by label, not a heartbeat
     of yours (heartbeats die with you). If you still have a heartbeat, convert it to a
     schedule now, test it, and delete the heartbeat.
   - Each schedule is listed with its id, host and cadence.
   - No tokens, pair URLs or personal data. handoff.md is gitignored, but keep it clean anyway.
4. Push: `git -C ~/orch-kit add -A && git commit && git push` (never reports/, never
   handoff.md), and `bd dolt push` in spectrum-design-data and in `~/orch-kit`.
5. Send each in-flight agent one line: "The orchestrator session is changing; finish your
   current step and report as usual."

## 2. Hand over the label, then start session N+1

Only one agent may hold `orch.role=orchestrator` at a time: the schedules message whoever
holds it.

1. Retire yourself: update_agent your own id, labels `{"orch.role": "orchestrator-retired"}`.
2. Create a NEW workspace for the successor first (paseo_create_workspace, isolation local on the repo
   checkout or a worktree; NEVER reuse your own shared "Orchestrator" workspace: sessions that share a
   workspace can be archived together; HANDOFF-PROTOCOL.md section 2). Then start session N+1 with
   create_agent: provider (as above), workspaceId = the NEW workspace,
   title "Orchestrator session <N+1>", settings `{ modeId: "build" }`, no labels (it labels
   itself in SESSION-START step 1), and this initialPrompt, exactly:

   ```
   You are Orchestrator session <N+1> for spectrum-design-data. Follow ~/orch-kit/SESSION-START.md
   from step 1, in order. handoff.md has the previous session's state; the session <N> section
   is at the top. When you have done steps 1 to 5, before starting any author, send Garth the
   self-check in ~/orch-kit/HANDOFF-PROTOCOL.md section 3, and send a copy to session <N>
   (agent <your full id>). Then: tell each agent under In flight that it now reports to you,
   archive session <N>, and continue with step 6.
   ```
3. Tell Garth in one short message: session <N+1> id, that you retired your label, and that
   its self-check will follow.

## 3. Check the self-check

When session N+1's self-check arrives (its copy to you):
- Every line should say yes, or name what it found. If something is "no" or "broken" (label not
  set, a schedule missing, handoff.md not read), reply to session N+1 with the fix and do
  not stop until it confirms.
- Confirm it lists the in-flight agents and the schedules from your section.
- Then end your turn. Session N+1 archives you; do not archive yourself, so you can still
  answer it if something is missing.

If session N+1 never reports within a few minutes, tell Garth (the start may have failed),
put your label back (`orch.role=orchestrator`) and stay in charge until he decides.
