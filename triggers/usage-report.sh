#!/bin/sh
# Daily Copilot plan usage: drive the interactive CLI in tmux, run /usage, parse the Plan line.
# No token handling. A run costs a few AI credits (the CLI session start), so keep it to 2 a day.
export PATH="$HOME/.proto/shims:$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"
dir=$(cd "$(dirname "$0")/.." && pwd)
csv="$dir/usage.csv"
s=usage-report-$$
tmux new-session -d -s $s -x 120 -y 60 -c "$HOME/repos/spectrum-design-data" 'copilot -i "/usage"' || exit 1
sleep 25
out=$(tmux capture-pane -t $s -p -S -80)
tmux kill-session -t $s 2>/dev/null
line=$(printf '%s\n' "$out" | grep -E '[0-9,]+ / [0-9,]+ AIC' | tail -1)
[ -n "$line" ] || { echo "$(date) usage-report: no Plan line found" >> "$dir/triggers/trigger.log"; exit 1; }
used=$(printf '%s' "$line" | sed -E 's/.*[^0-9,]([0-9,]+) \/ ([0-9,]+) AIC.*/\1/' | tr -d ',')
cap=$(printf '%s' "$line" | sed -E 's/.*[^0-9,]([0-9,]+) \/ ([0-9,]+) AIC.*/\2/' | tr -d ',')
[ -f "$csv" ] || echo "date,time,used,cap" > "$csv"
prev=$(tail -1 "$csv" | cut -d, -f3)
echo "$(date +%F),$(date +%H:%M),$used,$cap" >> "$csv"
delta=""; case "$prev" in ''|used) ;; *) delta=" (+$((used - prev)) since last)";; esac
echo "Copilot plan: $used / $cap AIC$delta"
node "$dir/pace.mjs" --oneline 2>/dev/null
