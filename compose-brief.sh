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

round=r1
report="~/orch-kit/reports/${pr:-$slug}-${role}-${round}.md"
# Grenda has no ~/orch-kit: authors there (the default) report in the final message.
# Set HOST=local for an author on the MacBook, which can write the report file.
HOST=${HOST:-grenda}
if [ "$role" = author ] && [ "$HOST" = grenda ]; then
  report_line="This host has no ~/orch-kit: there is NO report file. Put the FULL report in the final message."
else
  report_line="Report: write the FULL $( [ "$role" = reviewer ] && echo review || echo report ) to ${report} (gitignored: this repo is public; never commit reports)."
fi

if [ "$role" = author ]; then
cat <<EOF
HARD RULES: never call asks_*, never run gh pr merge, never git stash. You are an AUTHOR in your own worktree only.
Read .ai/rules/orchestrated-work.md (from origin/main if your branch predates it) first and follow it. It is the full rule set; this prompt does not repeat it.
Env (Grenda): export PATH=\$HOME/.cargo/bin:\$PATH; export CARGO_TARGET_DIR=/Volumes/FERRIS-DATA/targets/${slug}. FIGMA_TOKEN is NOT available: list Figma checks as 'not verified'.
${variant_line}
Gate: tools/pr-gate/pr-gate.sh after your last commit and after every merge of origin/main; paste its summary table in the PR body.

$(cat "$task")

${report_line}
Final message ORDER: Questions for Garth (or 'none'), then PR URL, result, gate summary, top risks.
EOF
elif [ "$role" = reviewer ]; then
  [ -n "$pr" ] || { echo "reviewer needs a PR number" >&2; exit 2; }
cat <<EOF
HARD RULES: never call asks_*, never run gh pr merge, never git stash. You are a REVIEWER of PR #${pr}: no edits, additions or deletions inside the repo worktree; scratch under mktemp outside it.
Read .ai/rules/orchestrated-work.md (Reviewer section, and the Author gates it refers to) and follow it.
FIGMA_TOKEN: read it from /Users/garthdb/repos/spectrum-design-data/.env (never print it) and compare against Figma; differences are gap proposals, not data edits.
Variant: ${variant_line}
Run tools/pr-gate/pr-gate.sh on the PR head and compare its table with the one in the PR body.

$(cat "$task")

${report_line}
Final message ORDER: first line VERDICT: APPROVE | CHANGES | BLOCK; then severity-ranked findings, each tagged with a category from ~/orch-kit/retro.md; then Questions for Garth (or 'none'); then report path.
EOF
else
  echo "role must be author or reviewer" >&2; exit 2
fi
