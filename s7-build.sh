export PATH=$HOME/.cargo/bin:/opt/homebrew/bin:$PATH CARGO_TARGET_DIR=$HOME/sdd-targets/behavior-collections RUSTC_WRAPPER=sccache CARGO_BUILD_JOBS=3
cd /Users/garthdb/.paseo/worktrees/059m7b51/sdd-behavior-collections/sdk
for d in wasm-behavior wasm-visual; do (cd $d && node scripts/build.mjs && node scripts/build.mjs web) || { echo FAIL $d; exit 1; }; echo DONE $d; done
echo ALL-DONE
