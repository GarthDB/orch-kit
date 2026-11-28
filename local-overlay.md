# Local overlay (Garth's hosts)

Facts that are true for this setup but do not belong in the public repo.

## Hosts

| Host | Paseo server | Repo root | Worktrees | Target dirs | Free disk |
|---|---|---|---|---|---|
| MacBook Pro (orchestrator, reviewers) | srv_m6cq7xem9UUY | /Users/garthdb/repos/spectrum-design-data (stale shared checkout: NEVER edit) | ~/.paseo/worktrees/059m7b51/<branch> | per worktree | ~68 GB; stop below 15 GB |
| Grenda (authors) | srv_LFXZuxIhxhb3 | /Volumes/FERRIS-DATA/Spectrum/spectrum-design-data | ~/.paseo/worktrees/32yt44j8/<branch> | /Volumes/FERRIS-DATA/targets/<slug> | 1.8 TB |

- From the MacBook, reach Grenda with `paseo --host "$PASEO_REMOTE_PAIR_URL"` (from
  `~/.paseo-remote.env`, never printed or passed to workers) or MCP `serverId`.
- beads are not synced to Grenda. Put the task text in the prompt and say "Bead: none on
  this host". Never `bd dolt push` from Grenda.

## Secrets and tools

- FIGMA_TOKEN exists only in the MacBook repo `.env`. Figma comparison happens at the
  reviewer. Authors on Grenda list Figma checks as "not verified".
- cargo-nextest: needed by `pr-gate` when `sdk:test` is affected. Install on Grenda once
  (`cargo install cargo-nextest --locked`; CI pins 0.9.114).

## Models and limits

- Authors and reviewers: opencode, github-copilot/claude-sonnet-5.5. Opus only for
  read-only plan memos (owner rule 2026-11-19).
- At most 3 cold cargo builds at once across hosts; at most 4 authors on Grenda.
- One engine (`sdk/core`) slice at a time; see `conflicts.md`.
- Paseo agent titles: at most 60 characters.

## Merge policy (A707, 2026-11-26)

Auto-merge (`gh pr merge --squash`) only when all hold: reviewer APPROVE; data, docs or
tooling only (no sdk/ engine change, no Cargo bump, no requires.cli, not a release PR);
mergeStateStatus CLEAN and checks green, re-checked right before; no open decision ask.
Everything else is a merge ask. Releases and requires.cli bumps are always Garth's click.

## Variant lines for compose-brief.sh

- data: "Data-only PR: no sdk/ source change (sdk/core/tests fixtures are fine), no Cargo
  bump, never touch requires.cli. If the engine truly cannot do it, STOP and report."
- sdk: "CLI-visible sdk/ work: follow the CLI version section of orchestrated-work.md. Every
  new or changed rule is registered in default_rules() and disabling it fails a test.
  wasm-visual budget: report the size delta, never raise it."
- quick-fix: "Quick fix: no sdk/ change, no render matrix. Run pr-gate and report."
