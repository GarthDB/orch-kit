#!/bin/sh
# Winter break: stop everything that spends credits or messages the orchestrator.
export PATH="$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"
for id in 87572da5 6271033f 9955b2c5 158a4066; do paseo schedule pause "$id"; done
for l in release-window weekly-focus watch-authors; do launchctl bootout gui/$(id -u)/com.garthdb.orch-$l; done
echo "$(date) break-start done" >> "$(dirname "$0")/trigger.log"
launchctl bootout gui/$(id -u)/com.garthdb.orch-break-start
