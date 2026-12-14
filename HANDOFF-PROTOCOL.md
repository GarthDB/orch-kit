# Orchestrator handoff

How one orchestrator session hands over to the next. Use it when the context is long, the
asks tools are gone for good in a session, or Garth asks for a fresh session.

## 1. Outgoing session: write `~/orch-kit/handoff.md`

`handoff.md` is gitignored (it names hosts, agents and decisions), so it lives only on the
MacBook. Rewrite the top section; keep older sessions below it. Every heading is required.
Write "none" rather than leaving one out.

```
## SESSION <N+1> STARTS HERE (written by session <N>, <date time>)

### In flight
One line per agent that is running or idle and not archived: id (full), host, role, bead,
branch or PR, state (writing / waiting for review / round N / parked), and the next step.

### Open PRs
One line each: PR, bead, author, reviewer verdict, merge path (A707 auto, A813 engine trial,
or Garth's click), and what it waits on.

### Waiting on Garth
Ask ids with one-line summaries. Answers that came in but were not acted on yet.

### Decisions this session
Owner rules or answers that changed how things run (ask id, rule, bd memory key if saved).

### Chains and freezes
Serial chains in progress (for example the fixture split) and any conflict group held, with
when it ends.

### Capacity
Authors running per host at handoff, and anything that limits starts (Grenda load, engine
files busy).

### Problems seen
Tool or host trouble this session (asks tools, Grenda reachability, flaky CI) and the
workaround in use.

### Next actions
The first three things the new session should do, in order.
```

Before you write it, also:
- Commit and push `~/orch-kit` (metrics, lessons, conflicts; never reports) and run
  `bd dolt push` in spectrum-design-data and in `~/orch-kit`.
- Send each running author or reviewer a short note: "the orchestrator session is changing;
  finish your current step and report as usual" (reports reach the new session by label).
- Heartbeats belong to the agent that created them: yours stop working when you are
  archived. List each one in handoff.md (id, cadence, prompt) so the new session recreates it,
  then delete yours. Prefer a schedule that messages the orchestrator found by label, which
  survives every handoff.
- Finish notifications go to an agent's creator, so the new session does NOT get them from
  agents you started. List those agents under In flight; the new session checks them with
  get_agent_status / get_agent_activity whenever it wakes, until each one reports. Never give a
  Grenda agent the pair URL to message the MacBook.
- Take the `orch.role=orchestrator` label off yourself (update_agent: labels
  `{"orch.role": "orchestrator-retired"}`), so nothing routes to you after the new session
  labels itself.

Bead metadata (`orch.profile`, `orch.variant`, `orch.host`, `orch.reviewer`, `orch.brief`, `orch.note`) carries each planned bead's run recommendation across sessions (SESSION-START.md, "Grooming and planning"). The outgoing session makes sure every bead it groomed has it set, and does not copy it into handoff.md.

## Archiving the old session (read before you archive anything)

Every orchestrator session lives in the SAME Paseo workspace ("Orchestrator", the repo checkout),
and that workspace also holds scoping-memo agents. Archiving a workspace archives every agent in
it, so one wrong call retires the old and the new session together (it has happened).

- Archive the old session ONLY with `paseo_archive_agent <old agent id>` (agent id, never a
  workspace). Do it from the NEW session, after the old one has confirmed it retired its label.
- NEVER call `paseo_archive_workspace` (or `paseo workspace archive`) on the Orchestrator
  workspace, and never on any workspace that contains your own agent. Check
  `paseo_list_workspaces` first: if the target is the workspace whose cwd is the shared repo
  checkout, stop.
- Do not archive the old session until its last open ask is answered or moved (an ask answers to
  its creator); the old session may be needed to forward one answer.
- After archiving, confirm yourself with `paseo_get_agent_status <your id>` (not archived) and
  `paseo ls -g` shows your agent running. If you are archived, Garth can restore you from the app.
- Put scoping-memo and other helper agents in their own workspace, not the Orchestrator one, so
  archiving them (agent or workspace) can never touch an orchestrator.

## 2. Start the new session

Garth starts it (a new agent on the MacBook, same provider and model as before), or the outgoing
session does with create_agent. Put the successor in its OWN new workspace (paseo_create_workspace,
local checkout of the repo or a worktree), NOT in the shared "Orchestrator" workspace: sessions that
share a workspace can be archived together, and every slice workspace is a child of the
"Orchestrator" workspace (parentWorkspaceId), which `workspace archive` ("archive a workspace and
everything it owns") may take with it. First prompt:

```
You are Orchestrator session <N+1> for spectrum-design-data. Follow ~/orch-kit/SESSION-START.md
from step 1, in order. handoff.md has the previous session's state. When you have done steps 1
to 5, before starting any author, send Garth the self-check below, then continue with step 6.
```

## 3. Self-check (the new session's first report)

```
Self-check, session <N+1>
- Label orch.role=orchestrator set: yes/no. Previous session retired: yes/no.
- orch-kit at <commit>; orch beads synced: yes/no; spectrum-design-data beads ready: <count>.
- Read: orchestrated-work.md (origin/main <sha>), local-overlay.md, conflicts.md, lessons.md,
  handoff.md (session <N> section): yes/no each.
- Asks: MCP tools / asks-cli / broken.
- Grenda reachable: yes/no. Schedules: orch-retro-sweep <state, last run>,
  grenda-build-dir-sweep <state, last run>.
- Running authors: MacBook <n>/3, Grenda <n>/4. In flight from the handoff: <n> agents, <n> PRs
  (checked by status, since their notifications go to the old session).
- Heartbeats recreated from the handoff: <ids>, or none needed.
- Standing rules I will apply: fill to capacity; engine serial per file; CPU caps in briefs;
  author self-cleanup on "PR merged: clean up"; questions block to asks; nightly retro.
- First three actions: ...
```

Anything marked "no" or "broken" is fixed before the new session starts authors.
