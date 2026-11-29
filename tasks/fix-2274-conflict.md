# Resolve conflicts on PR 2274 (fixture split PR 3)

Goal: PR 2274 (branch feat/fixture-split-goldens, bead vyjw.3.9) is APPROVED (report ~/orch-kit/reports/2274-reviewer-r1.md, not readable on Grenda: summary: 761 golden SVG hashes identical, 7 mutations caught) but DIRTY against main. Merge origin/main into the branch, resolve conflicts, port any golden cases main added to visual_goldens.rs into the per-component JSON case data, keep SVG hashes of all pre-existing cases identical, regenerate nothing else, push.
Bead: none on this host.
In scope: conflict resolution and porting new goldens only.
Out of scope: new features, Cargo bump, requires.cli.
Constraints: CARGO_BUILD_JOBS=4, NEXTEST_TEST_THREADS=4; run pr-gate on the final head and paste the table.
Stop if: a main change cannot be expressed as case data.
