STATUS: ready
HOST: local
VARIANT: data
CONFLICT: none

# Contract test: implementations[] entries resolve to real exports

Goal: a test that fails when a populated implementation mapping names an npm package or componentName that does not exist.
Bead: spectrum-design-data-lagk (epic 8pir; scope updated for h890.29)
In scope: a node test (ava, in the package that fits best; check where other data contract tests live) that reads implementation fragments under platforms/<id>/extensions/implementations/ and the foundation defaults, and for each entry checks the package resolves and componentName is a real export of the installed package. Run per platform. Wire into moon CI via the existing test task.
Out of scope: stamping verifiedAgainst, lint of stale entries (optional stretch: list it as a follow-up in the report), changing any mapping data, new dependencies unless the package is already installed.
Constraints: no network at test time; if a referenced package is not installed in the repo, report "not installed" per entry as a skipped list, never fail on it silently or add a dependency without saying so. Keep it under ~80 lines.
Precedent: packages/design-data-spec/conformance/manifest-extensions/*/extensions/implementations/ fixtures show the fragment shape; PR 1889 for per-platform checks.
Stop if: no foundation or platform implementation fragment holds an entry yet (then the test has nothing to assert: report).
