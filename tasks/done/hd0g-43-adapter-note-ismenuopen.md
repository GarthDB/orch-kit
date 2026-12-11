STATUS: ready
HOST: local
VARIANT: quick-fix
CONFLICT: none (docs only)

Goal: document that the adapter must reset isMenuOpen when the host closes the coach mark.
Bead: hd0g.43 (parent hd0g). Cause: coach-mark.json composes.when gates the live menu session on open AND menuOpen; nothing in data resets isMenuOpen on host close, so a reopen shows aria-expanded=true.
In scope: one short note in the adapter docs (start at packages/design-data-spec/spec/accessibility-adapters.md; if a composes section exists elsewhere, put it there), covering any composite with a host-gated composed session, with coach-mark as the example; changeset only if the package requires one.
Out of scope: changing the contract, engine, runner (hd0g.42).
Constraints: docs only, no sdk/ change, no Cargo bump, never touch requires.cli. Run pr-gate and report.
Precedent: PR 2518 (coach-mark menu behavior, e0b03e613) and its review notes.
Stop if: the doc has no adapter section for composes: report where it should live, do not restructure docs.
