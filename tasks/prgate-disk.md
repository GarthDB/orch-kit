Goal: pr-gate's free-space check must look at the volume the build writes to, not the repo root disk.
Bead: vyjw.3.7
In scope: tools/pr-gate/pr-gate.sh lines 92-93 only. Replace the free_gb computation with: check=${CARGO_TARGET_DIR:-$root/sdk/target}; while [ ! -e "$check" ]; do check=$(dirname "$check"); done; free_gb=$(df -g "$check" | awk 'NR==2 {print $4}'); and make the failure message name that volume (df "$check"). Keep the 15 GB need. Add a test or a manual check: show that with CARGO_TARGET_DIR on another volume (or a nonexistent path under it) the script reads that volume, and without CARGO_TARGET_DIR it behaves as before.
Out of scope: any other pr-gate change, rules text.
Constraints: tooling-only PR: no sdk/ source, no Cargo, no requires.cli, no changeset needed unless the changeset linter demands one (tools/ private?). Copyright header untouched.
Stop if: the script is sourced elsewhere with the same variable names.
