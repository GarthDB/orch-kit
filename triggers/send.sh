#!/bin/sh
# Message the current orchestrator (label orch.role=orchestrator) with no model call of our own.
# usage: send.sh <message-file>
export PATH="$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"
dir=$(dirname "$0")
id=$(paseo ls -g -a --label orch.role=orchestrator -q 2>/dev/null | head -1)
if [ -z "$id" ]; then echo "$(date) no orchestrator found for $1" >> "$dir/trigger.log"; exit 1; fi
paseo send "$id" --prompt-file "$dir/$1" --behavior queue --no-wait >> "$dir/trigger.log" 2>&1
echo "$(date) sent $1 to $id" >> "$dir/trigger.log"
