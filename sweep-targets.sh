#!/usr/bin/env bash
# sweep-targets.sh: delete Grenda build dirs (CARGO_TARGET_DIR) that no work needs any more.
#
#   sweep-targets.sh            dry run: print what would be deleted and why
#   sweep-targets.sh --apply    delete
#
# A dir under /Volumes/FERRIS-DATA/targets is deleted only if ALL hold:
#   - its build files name the worktree it was built from (unmapped dirs are kept);
#   - that worktree no longer exists;
#   - no running, idle or initializing agent on this host has that worktree as its cwd;
#   - nothing in it changed in the last 24 hours.
# An UNMAPPED dir (a base-CLI or review scratch build from a temporary source copy) is deleted
# only when nothing in it changed in the last 7 days.
# Kept always: rc-cache (render-compare base CLIs), anything that is not a directory.
# Runs on Grenda (paseo ls is the local daemon). Prints one summary line at the end.
set -uo pipefail

ROOT=/Volumes/FERRIS-DATA/targets
apply=0; [ "${1:-}" = "--apply" ] && apply=1
[ -d "$ROOT" ] || { echo "sweep-targets: $ROOT not found"; exit 2; }
command -v paseo >/dev/null || { echo "sweep-targets: paseo not on PATH"; exit 2; }

live=$(paseo ls -g --json 2>/dev/null \
  | jq -r '.[] | select(.status=="running" or .status=="idle" or .status=="initializing") | .cwd' \
  | sed "s#^~#$HOME#") || { echo "sweep-targets: cannot list agents; nothing deleted"; exit 2; }

freed=0; deleted=0; kept=0
for path in "$ROOT"/*/; do
  path=${path%/}; d=${path##*/}
  case "$d" in rc-cache|""|.|..) kept=$((kept+1)); continue;; esac
  w=$(find "$path" -path '*/deps/*.d' -type f 2>/dev/null | head -60 \
      | xargs grep -h -o -E '(worktrees/[a-z0-9]+/[^/ ]+|Spectrum/[^/ ]+)/sdk' 2>/dev/null \
      | sort | uniq -c | sort -rn | head -1 | awk '{print $2}' | sed 's#/sdk$##')
  if [ -z "$w" ]; then
    if [ -n "$(find "$path" -maxdepth 3 -newermt '-7 days' -print -quit 2>/dev/null)" ]; then
      echo "keep   $d (unmapped, used in the last 7 days)"; kept=$((kept+1)); continue
    fi
    w="unmapped, unused for 7 days"; wt=""
  else
  case "$w" in worktrees/*) wt="$HOME/.paseo/$w";; Spectrum/*) wt="/Volumes/FERRIS-DATA/$w";; *) wt="";; esac
  fi
  if [ -n "$wt" ] && echo "$live" | grep -qxF "$wt"; then echo "keep   $d (live agent: $w)"; kept=$((kept+1)); continue; fi
  if [ -n "$wt" ] && [ -d "$wt" ]; then echo "keep   $d (worktree exists: $w)"; kept=$((kept+1)); continue; fi
  if [ -n "$(find "$path" -maxdepth 3 -newermt '-24 hours' -print -quit 2>/dev/null)" ]; then
    echo "keep   $d (changed in the last 24 h)"; kept=$((kept+1)); continue
  fi
  kb=$(du -sk "$path" 2>/dev/null | cut -f1)
  if [ "$apply" = 1 ]; then
    rm -rf -- "$ROOT/$d" && { echo "delete $d ($((kb/1048576)) GB, worktree gone: $w)"; freed=$((freed+kb)); deleted=$((deleted+1)); }
  else
    echo "would  $d ($((kb/1048576)) GB, worktree gone: $w)"; freed=$((freed+kb)); deleted=$((deleted+1))
  fi
done
# render-compare temp dirs (system TMPDIR and per-author TMPDIRs on the big volume), older than 60 min, none in use
for base in "${TMPDIR:-/private/var/folders/gx/ns1hn8zj0xlgdgnrg20tx4hh0000gn/T}" /Volumes/FERRIS-DATA/t/*; do
  [ -d "$base" ] || continue
  while IFS= read -r p; do
    [ -d "$p" ] || continue
    pgrep -f "$p" >/dev/null 2>&1 && continue
    if [ "$apply" = 1 ]; then rm -rf -- "$p" && echo "delete $p (render-compare, >60 min)"; else echo "would  $p (render-compare, >60 min)"; fi
  done < <(find "$base" -maxdepth 1 -type d -name 'render-compare-*' -mmin +60 2>/dev/null)
done
# build dirs that landed on the MAIN disk (old ~/sdd-targets convention, stray sdk/target of the old
# ~/Spectrum checkout): delete when nothing changed for 2 days and no process names the path
for path in "$HOME"/sdd-targets/*/ "$HOME/Spectrum/spectrum-design-data/sdk/target/"; do
  path=${path%/}; [ -d "$path" ] || continue
  pgrep -f "$path" >/dev/null 2>&1 && continue
  [ -n "$(find "$path" -newermt '-2 days' -print -quit 2>/dev/null)" ] && continue
  kb=$(du -sk "$path" 2>/dev/null | cut -f1)
  if [ "$apply" = 1 ]; then rm -rf -- "$path" && { echo "delete $path ($((kb/1048576)) GB, main-disk build dir, stale >2 days)"; freed=$((freed+kb)); deleted=$((deleted+1)); }
  else echo "would  $path ($((kb/1048576)) GB, main-disk build dir, stale >2 days)"; freed=$((freed+kb)); deleted=$((deleted+1)); fi
done
# agent scratch under the system TMPDIR's opencode dir, untouched for 2 days, none in use
oc="${TMPDIR:-/private/var/folders/gx/ns1hn8zj0xlgdgnrg20tx4hh0000gn/T}/opencode"
if [ -d "$oc" ]; then
  while IFS= read -r p; do
    pgrep -f "$p" >/dev/null 2>&1 && continue
    if [ "$apply" = 1 ]; then rm -rf -- "$p" && echo "delete $p (opencode scratch, >2 days)"; else echo "would  $p (opencode scratch, >2 days)"; fi
  done < <(find "$oc" -mindepth 1 -maxdepth 1 -mtime +2 2>/dev/null)
fi
echo "sweep-targets: system volume free: $(df -h /System/Volumes/Data | awk 'NR==2{print $4}')"
echo "sweep-targets: $([ $apply = 1 ] && echo deleted || echo 'would delete') $deleted dirs, $((freed/1048576)) GB; kept $kept"
