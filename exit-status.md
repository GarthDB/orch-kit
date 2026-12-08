# Exit status of the two focus epics (2026-12-08, session 19)

## 5m92 (structured data system)
| Item | State | Owner / next |
|---|---|---|
| Anatomy review (5m92.5) | children deferred Design confirmations | none needed |
| Colour split: radio/action-button/meter | #2484, #2486 merged; meter PR 2498 in review | Claude (+Neon) review, I merge |
| Colour split rest: 609 records (S1 buttons ~161, S2 fields ~120, S3 nav ~110, S4 rest ~220) | blocked on codemod collision fix (author 30ce15d7), then slices; 15 judgement records have Figma proposals (reports/color-judgement-2026-12-08.md) | owner decisions per PR questions; codemod PR needs owner click |
| Card (5m92.6.23, .24) | merged (#2491, #2494) | done |
| Identity gate 5m92.6.25 | branch being prepared (8bda7d57) | opens last; owner click (SPEC rule) |
| Non-term properties (30) | deferred debt 5m92.22.8 | none |

## hd0g (behavior contract rollout)
| Item | State | Owner / next |
|---|---|---|
| 2488 group activate (6.13) | Claude + Neon reviewers running | owner click (engine) |
| Chain after 2488: 36.4, 36.5, 31, 36.3, 17.7 | waiting on 2488, one slice at a time | I start each after the previous merges; most need owner click |
| 6.14 requires.cli raise | PR 1 (#2495 gate exemption) merged; PR 2 raise waiting (aa9bc474) | I open it now that the gate is on main |
| Phase 7 (hd0g.8) | last | after the chain |

## Release and deploy
Released 2026-12-07 (Version Packages #2469; CLI 0.63.22). Hub redeploy (A18): batched after the behavior chain.
