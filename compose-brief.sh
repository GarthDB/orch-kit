#!/usr/bin/env bash
# compose-brief.sh: print an author or reviewer prompt. Standing rules stay in
# .ai/rules/orchestrated-work.md; the prompt carries only the task and parameters.
#
#   compose-brief.sh author   <data|sdk|quick-fix> <slug> <task.md> [pr]
#   compose-brief.sh reviewer <data|sdk|quick-fix> <slug> <task.md> <pr>
#
# <slug>     short name: CARGO_TARGET_DIR (Grenda) and report file names
# <task.md>  Goal / Bead / In scope / Out of scope / Constraints / Precedent / Stop if,
#            plus Focus and Required checks for a reviewer. Paste decisions, not ids.
# Env: HOST=grenda|local (where the agent runs: build dir, Figma, report location),
#      ROUND=1.., BEAD=<id> (labels only). Reviewers default to local, authors to grenda.
# stdout is the prompt. stderr prints the labels JSON to pass to create_agent.
# Example:
#   compose-brief.sh author data datepicker tasks/date-picker.md | pbcopy
set -euo pipefail

role=${1:?role}; variant=${2:?variant}; slug=${3:?slug}; task=${4:?task file}; pr=${5:-}
[ -f "$task" ] || { echo "no task file: $task" >&2; exit 2; }

case "$variant" in
  data) variant_line="Data-only PR: no sdk/ source change (sdk/core/tests fixtures are fine), no Cargo bump, never touch requires.cli. If the engine truly cannot do it, STOP and report." ;;
  sdk) variant_line="CLI-visible sdk/ work: follow the CLI version section of orchestrated-work.md. Every new or changed rule is registered in default_rules() and disabling it fails a test. wasm-visual budget: report the size delta, never raise it." ;;
  quick-fix) variant_line="Quick fix: no sdk/ change, no render matrix." ;;
  *) echo "variant must be data, sdk or quick-fix" >&2; exit 2 ;;
esac

ROUND=${ROUND:-1}
round=r${ROUND}

# Labels for create_agent. Keep role=worker: the Asks fork gives role=worker agents no
# asks MCP. orch.* labels let `paseo ls -g -a --label orch.pr=<n>` find every agent of a PR.
labels=$(printf '{"role":"worker","orch.role":"%s","orch.kind":"%s","orch.slug":"%s","orch.round":"%s","orch.pr":"%s","orch.bead":"%s"}' \
  "$role" "$variant" "$slug" "$ROUND" "${pr:-}" "${BEAD:-}")
echo "labels: $labels" >&2
# Bead run recommendation (orch.* metadata), if the bead has one: informational, set by grooming.
if [ -n "${BEAD:-}" ] && command -v bd >/dev/null 2>&1; then
  (cd ~/repos/spectrum-design-data 2>/dev/null && bd show "spectrum-design-data-$BEAD" --json 2>/dev/null | python3 -c 'import json,sys; d=json.load(sys.stdin); d=d[0] if isinstance(d,list) else d; m={k:v for k,v in (d.get("metadata") or {}).items() if k.startswith("orch.")}; print("bead metadata:", m) if m else None' >&2) || true
fi

# Machine-readable questions: extract-questions.mjs turns this block into ask payloads.
read -r -d '' questions_spec <<'Q' || true
a fenced block that starts with ```json questions and ends with ```, holding a JSON array ([] when you have no questions). One object per question, never bundled:
{"q": "one-line question", "options": ["a: ...", "b: ..."], "recommend": "a", "blocks": ["bead or PR ids"], "if_unanswered": "a", "evidence": "file:line, PR or bead", "kind": "decision|followup|source-conflict"}
options: 2 to 4. kind source-conflict is a Figma/S2 vs token gap proposal.
After the questions block add a line 'Triage findings:' with non-blocking follow-ups, nits and gaps (one line each, or none). Do not create beads for them.
Q
report="~/orch-kit/reports/${pr:-$slug}-${role}-${round}.md"
# Reports go to the MacBook's ~/orch-kit/reports (gitignored, never synced). Agents on
# Grenda cannot reach it, so they put the FULL report in the final message instead.
if [ "$role" = reviewer ]; then HOST=${HOST:-local}; else HOST=${HOST:-grenda}; fi
case "$HOST" in
  grenda) env_line="Env (Grenda): export PATH=\$HOME/.cargo/bin:\$PATH; mkdir -p /Volumes/FERRIS-DATA/t/${slug} && export TMPDIR=/Volumes/FERRIS-DATA/t/${slug} (for render-compare and browser steps ONLY: render-compare and Chrome temp files go on the big volume because the system volume is full; run cargo test, sdk:test and pr-gate with TMPDIR unset: three CLI tests fail when TMPDIR is on another volume, seen on PR 2506); export CARGO_TARGET_DIR=/Volumes/FERRIS-DATA/targets/${slug} RUSTC_WRAPPER=sccache SCCACHE_DIR=/Volumes/FERRIS-DATA/sccache SCCACHE_CACHE_SIZE=60G (shared compile cache on the build disk: a cold build reuses compiled crates). Share the machine: also export CARGO_BUILD_JOBS=3 NEXTEST_TEST_THREADS=3, and pass --jobs 2 to tools/render-compare/render-compare.mjs (Grenda runs at most 3 build-running agents on 8 cores / 16 threads; uncapped builds overloaded it on 2026-11-28 and cut it off from the MacBook). FIGMA_TOKEN is NOT available: list Figma checks as 'not verified'." ;;
  local)  env_line="Env (MacBook): export PATH=\$HOME/.cargo/bin:/opt/homebrew/bin:\$PATH; export CARGO_TARGET_DIR=\$HOME/sdd-targets/${slug} RUSTC_WRAPPER=sccache (shared compile cache: a cold build reuses compiled crates). Share the machine: also export CARGO_BUILD_JOBS=3 NEXTEST_TEST_THREADS=3, and pass --jobs 2 to tools/render-compare/render-compare.mjs (the MacBook runs at most 3 build-running agents at once: it is Garth's working machine). This is Garth's personal disk: pr-gate stops below 15 GB free; the orchestrator deletes \$HOME/sdd-targets/${slug} when the PR merges. FIGMA_TOKEN: read it from /Users/garthdb/repos/spectrum-design-data/.env (never print it) and compare against Figma yourself; differences are gap proposals, not data edits." ;;
  *) echo "HOST must be grenda or local" >&2; exit 2 ;;
esac
echo "labels+host: $HOST" >&2
echo "profile: create_agent with the Paseo profile \"Worker (Sonnet)\" (settings.modeId=worker, model github-copilot/claude-sonnet-5.5); mechanical work: \"Cheap build\" (Haiku 5.5, modeId worker)" >&2
if [ "$HOST" = grenda ]; then pre_review=/Volumes/FERRIS-DATA/orch/pre-review.sh; else pre_review=~/orch-kit/pre-review.sh; fi
if [ "$HOST" = grenda ]; then
  report_line="This host cannot reach ~/orch-kit/reports: there is NO report file. Put the FULL report in the final message."
else
  report_line="Report: write the FULL $( [ "$role" = reviewer ] && echo review || echo report ) to ${report} (gitignored: this repo is public; never commit reports)."
fi

if [ "$role" = author ]; then
cat <<EOF
HARD RULES: never call asks_*, never run gh pr merge, never git stash. You are an AUTHOR in your own worktree only.
Read .ai/rules/orchestrated-work.md (from origin/main if your branch predates it) first and follow it. It is the full rule set; this prompt does not repeat it.
${env_line}
${variant_line}
Long jobs: the shell tool moves a command that exceeds its timeout to the background. For anything that can run longer than 2 minutes (render-compare, pr-gate, builds) pass an explicit long timeout (milliseconds, e.g. 3600000) or start it with nohup writing to a log and poll with sleep inside the SAME turn until it exits, then read the log. NEVER end your turn while a job runs: the result is lost and the orchestrator must re-prompt you.
Gate: tools/pr-gate/pr-gate.sh after your last commit and after every merge of origin/main; paste its summary table in the PR body.
Before asking for review: run ${pre_review} <pr> (needs gh and jq; it checks the PR body and changeset for internal ids, a stale head sha, a pasted FAIL row and missing mutation-check evidence) and fix every FAIL.
Cleanup: keep your build dir and worktree between rounds. When the orchestrator sends "PR merged: clean up", delete exactly your CARGO_TARGET_DIR (rm -rf on that one path, never a glob) and your own mktemp scratch, report the GB freed and df -h of that volume in one line, and end your turn. The orchestrator then archives your workspace, which removes the worktree.

$(cat "$task")

${report_line}
Final message, FIRST: ${questions_spec}
Then: PR URL, result, gate summary, top risks.
EOF
elif [ "$role" = reviewer ]; then
  [ -n "$pr" ] || { echo "reviewer needs a PR number" >&2; exit 2; }
cat <<EOF
HARD RULES: never call asks_*, never run gh pr merge, never git stash. You are a REVIEWER of PR #${pr}: no edits, additions or deletions inside the repo worktree; scratch under mktemp outside it.
Read .ai/rules/orchestrated-work.md (Reviewer section, and the Author gates it refers to) and follow it.
${env_line}
Variant: ${variant_line}
Long jobs: the shell tool moves a command that exceeds its timeout to the background. For anything that can run longer than 2 minutes (render-compare, pr-gate, builds) pass an explicit long timeout (milliseconds, e.g. 3600000) or start it with nohup writing to a log and poll with sleep inside the SAME turn until it exits, then read the log. NEVER end your turn while a job runs: the result is lost and the orchestrator must re-prompt you.
Run tools/pr-gate/pr-gate.sh on the PR head and compare its table with the one in the PR body.

$(cat "$task")

${report_line}
Final message: the VERY FIRST line is VERDICT: APPROVE | CHANGES | BLOCK (nothing before it; a message without it is re-requested). Next: ${questions_spec}
Then severity-ranked findings, each tagged with a category from ~/orch-kit/retro.md, then the report path.
EOF
else
  echo "role must be author or reviewer" >&2; exit 2
fi
