#!/bin/bash
# usage: bat.sh <tree> <out>
D=$HOME/sdd-targets/rev2609/debug/design-data
T=$1; O=$2; rm -rf $O; mkdir -p $O; cd $T/packages/design-data
norm(){ sed -E 's/:[0-9]+(:[0-9]+)?//g;s/line [0-9]+//g' | sort; }
$D validate ./tokens --components-path ./components --relationships-path ./relationships --visuals-path ./visuals --icons-path ./icons 2>&1 | norm > $O/validate.txt; echo "rc ${PIPESTATUS[0]}" >> $O/rc.txt
$D validate-dataset . 2>&1 | norm > $O/vd.txt
$D status --path ./tokens > $O/status.txt 2>&1
$D primer . > $O/primer.txt 2>&1
$D dump-legacy-keys ./tokens > $O/dlk.txt 2>&1
$D migrate legacy-output ./tokens --output $O/lo > $O/lo.log 2>&1
cd $T; $D spec-sheet --all --output $O/ss > $O/ss.log 2>&1
for m in $(ls platforms); do [ -f platforms/$m/manifest.json ] || continue; echo $m; done > $O/plist.txt
cd $T
$D platform list > $O/pl.txt 2>&1
for p in $(grep -oE '^\[platforms\.[^]]+' .design-data.toml 2>/dev/null | sed 's/\[platforms\.//'); do
 $D validate-manifest --platform $p > $O/vm-$p.txt 2>&1
 $D platform diff --platform $p > $O/pd-$p.txt 2>&1
 $D platform apply --platform $p --out $O/pa-$p > $O/pa-$p.log 2>&1
done
echo done
