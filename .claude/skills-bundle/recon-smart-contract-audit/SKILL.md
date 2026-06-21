---
name: recon-smart-contract-audit
description: >-
  Phased security-audit methodology for Solidity/Foundry smart contracts,
  ported from Recon-Fuzz's audit-naive workflow. Use when asked to audit,
  security-review, or find vulnerabilities in a smart-contract codebase, or to
  produce bug reports for production contracts. Covers scoping/prep, hunch
  generation, per-function bug hunting, and standardized reporting.
---

# Recon Smart Contract Audit

A structured, phased audit of a Solidity codebase. Ported from the
`audit-naive-phase-*` sub-agents of the recon-magic-framework. Run the phases
in order; each writes its artifacts under a `magic/` directory in the target
repo so later phases (and humans) can build on them.

## Scope rules (apply throughout)

- **Only review contracts that go into production.** Use tests and deploy
  scripts to understand context, but do not report bugs in them.
- Only read/write files within the codebase, with the exception of the
  `magic/` working directory.
- Be concise. Link findings to specific code locations.

## Phase 0 — Compilation & context (`magic/audit-prep.md`)

1. Compile: `forge build -o out --build-info`.
   - If it doesn't compile and the project isn't Foundry, **stop** and write a
     `CRITICAL_STOP.md` explaining the incompatibility.
   - If it is Foundry, fix compilation errors, then `forge clean && forge build
     -o out --build-info`. Note the build-info JSON in `out/build-info/`.
2. Generate system context (e.g. `npx -y sol-context@latest`) and record where
   it was saved.
3. Write a `magic/audit-prep.md` that breaks down the codebase structure:
   contracts, functions, and a call tree per function.

## Phase 1 — Hunches & bugs (per contract)

For each production contract in `magic/audit-prep.md`, walk the call tree of
every function. As you go:

- Record ideas of what could go wrong in `<contract>_hunches.md` (very
  concise, with code links).
- Record concrete bugs in `<contract>_bugs.md`. **Every bug report uses the
  template** in `references/audit-template.md` (Description / Impact / POC /
  Mitigation).
- Write a `<contract>_unit_summary.md` listing how things can go wrong and the
  preconditions required for each.

## Phase 2+ — Deepen & validate

Subsequent phases in the original workflow refine hunches into confirmed
findings, look for cross-function and cross-contract interactions, and validate
exploitability (ideally with a coded POC or a fuzzing property — see the
**recon-invariant-properties** and **recon-coverage-clamping** skills). Severity
follows standard impact × likelihood reasoning.

## Common vulnerability classes to keep in mind

Access control gaps, reentrancy, arithmetic over/underflow and precision/rounding
loss, unchecked external calls / return values, oracle and price manipulation,
share-inflation / first-depositor issues, donation attacks, DoS via gas or
revert, improper input validation, storage collisions in upgradeable contracts,
and accounting/solvency invariant violations.

## Output

A set of per-contract `*_bugs.md` reports (template-formatted) plus
`*_hunches.md` and `*_unit_summary.md` notes under the codebase, and
`magic/audit-prep.md` as the shared context file. When asked for a single
review, consolidate the confirmed findings into one ordered-by-severity report.

## Reference

- `references/audit-template.md` — the bug-report template (Description, Impact,
  POC, Mitigation). Always format findings with it.
