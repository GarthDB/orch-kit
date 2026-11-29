STATUS: ready
HOST: grenda
VARIANT: sdk
CONFLICT: G4 (sdk/core/src/data_source/fetch.rs only), G5 (CLI-visible error)

# Fail when an expected data folder is missing after a github fetch

Goal: after a github source fetch and extract, a missing expected data folder is a clear error, not an empty result.
Bead: Bead: none on this host (spectrum-design-data-h890.36.6, epic h890.36 "fail loudly"). Original text: "Fail instead of silently producing empty results."
In scope: sdk/core/src/data_source/fetch.rs: after extract_github_tarball in fetch_github (and the platform-repo path fetch_platform_repo), check the folders the cache must hold (the same set should_extract keeps; see cache_is_current) and return a new FetchError variant naming the folder, repo and ref. A test per case in the existing tests module (missing tokens dir, complete cache OK). CLI surfaces it with the existing FetchError display.
Out of scope: npm/git sources, platform doctor changes, retry logic, other beads in h890.36.
Constraints: do not reject a repo that legitimately has no optional folder: derive the expected set from should_extract's required entries only, and say which you chose in the PR. Remove the half-written cache dir on failure so the next run refetches. Follow the CLI version section of orchestrated-work.md. 4 build jobs, 4 test threads.
Precedent: PR 1864 (keep the whole design-data tree in github fetches), PR 1889 (platform doctor), PR 1888.
Verify first: write a test fetching a tarball fixture without the folder; if the current code already errors, report stale and stop.
Stop if: the expected folder set is ambiguous for external platform repos (ask in the report, do not guess).
