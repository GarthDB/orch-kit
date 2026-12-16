#!/bin/zsh
v=$1; c=$2
cd ~/orch-kit/scratch/rev2558/$v
$HOME/sdd-targets/rev2558/release/design-data render --batch ../cases-$c.json --out ../out/$v/$c --path packages/design-data > ../out/$v-$c.log 2>&1
