#!/bin/sh
# Month-end credit retro: pace and unattributed tables plus per-slice totals, saved to reports/credits-retro-YYYY-MM.md.
#   sh credits-retro.sh [YYYY-MM]   (default: the current month)
export PATH="$HOME/.proto/shims:$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"
dir=$(cd "$(dirname "$0")" && pwd)
month=${1:-$(date +%Y-%m)}
out="$dir/reports/credits-retro-$month.md"
{
  echo "# Credit retro $month"
  echo
  echo '## Pace and grade'
  echo '```'
  node "$dir/pace.mjs" --month "$month" --days
  echo '```'
  echo
  echo '## Account usage vs logged (unattributed)'
  echo '```'
  node "$dir/pace.mjs" --month "$month" --unattributed | sed '/^20.*[0-9]K \/ /,$d'
  echo '```'
  echo
  echo '## Logged slices (credits.csv)'
  echo '```'
  node "$dir/credits.mjs" report 2>&1
  echo '```'
  echo
  echo '## Lesson'
  echo
  echo '_Add one line: what changed the pace most this month._'
} > "$out"
echo "wrote $out"
