#!/bin/sh
# Run by hand on Mon 2027-01-04. Does not resume the half-hourly sweep (it stays off).
export PATH="$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"
for id in 87572da5 6271033f 9955b2c5 158a4066; do paseo schedule resume "$id"; done
for l in release-window weekly-focus usage-report; do launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/com.garthdb.orch-$l.plist; done
