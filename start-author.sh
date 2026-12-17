#!/usr/bin/env bash
# start-author.sh: claim the bead AND start the author in one step, so a running author
# always has a claimed bead and the note naming it.
#
#   start-author.sh <bead-id> <local|grenda> <branch> <prompt-file> "<title <= 60 chars>" [haiku|sonnet]
#
# Bead id: short or full (wbj5.53). For a grenda author the prompt-file should say "Bead: none".
# local: new worktree off origin/main in the Orchestrator's repo (MacBook).
# grenda: new worktree in the Grenda repo via ~/.paseo-remote.env (never printed).
# Prints the agent id. Worker profile (modeId worker). No finish notice reaches the caller for
# CLI-started agents: check them at every wake (bd list --status in_progress).
set -euo pipefail
bead=${1:?bead}; host=${2:?local|grenda}; branch=${3:?branch}; pf=${4:?prompt file}; title=${5:?title}; prof=${6:-sonnet}
[ -f "$pf" ] || { echo "no prompt file: $pf" >&2; exit 2; }
[ ${#title} -le 60 ] || { echo "title over 60 chars" >&2; exit 2; }
case "$prof" in haiku) model=opencode/github-copilot/claude-haiku-5.5 ;; sonnet) model=opencode/github-copilot/claude-sonnet-5.5 ;; *) echo "profile haiku|sonnet" >&2; exit 2 ;; esac
id=$bead; case "$id" in spectrum-design-data-*) ;; *) id=spectrum-design-data-$bead ;; esac
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
repo=${SDD_ORCH_REPO:-$HOME/.paseo/worktrees/059m7b51/orchestrator-session-27}

bd_in() { (cd "$repo" && bd "$@"); }
status=$(bd_in show "$id" --json | python3 -c 'import sys,json;print(json.load(sys.stdin)[0]["status"])')
[ "$status" != closed ] || { echo "$id is closed" >&2; exit 3; }
bd_in update "$id" --claim >/dev/null || [ "$status" = in_progress ] || exit 3

args=(run --no-wait -q --title "$title" --provider "$model" --mode worker --new-workspace worktree
      --new-branch "$branch" --base origin/main --label role=worker --label orch.role=author --label "orch.bead=$bead")
if [ "$host" = grenda ]; then
  repo_path=/Volumes/FERRIS-DATA/Spectrum/spectrum-design-data
  out=$(set -a; . "$HOME/.paseo-remote.env"; set +a; paseo --host "$PASEO_REMOTE_PAIR_URL" "${args[@]}" --cwd "$repo_path" "$(cat "$pf")")
else
  out=$(cd "$repo" && paseo "${args[@]}" --cwd "$repo" "$(cat "$pf")")
fi
agent=$(printf '%s\n' "$out" | grep -oE '[0-9a-f]{8}-[0-9a-f-]{27}' | head -1)
if [ -z "$agent" ]; then
  bd_in update "$id" --status open >/dev/null; echo "agent did not start, bead reopened: $out" >&2; exit 4
fi
bd_in update "$id" --append-notes "Author $agent ($host, branch $branch, $prof) started $(date '+%F %H:%M')." >/dev/null
echo "$agent"
