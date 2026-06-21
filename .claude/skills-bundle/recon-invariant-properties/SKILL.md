---
name: recon-invariant-properties
description: >-
  Specify invariant/property assertions for smart-contract fuzzing, ported from
  Recon-Fuzz's properties workflow and invariant workshop. Use when asked what
  invariants or properties to test, to write Echidna/Medusa assertions, to brainstorm
  system invariants, or to map functions and storage before writing properties.
  Covers the property taxonomy (valid states, state/variable transitions, high-level,
  doomsday, DoS, dust, stateful unit tests) and a dependency-driven review order.
---

# Recon Invariant Properties

Decide *what* to assert when fuzzing a system, and in what order to tackle it.
Ported from the `properties-phase-*` sub-agents and the invariant workshop of
the recon-magic-framework. Pair with **recon-invariant-fuzzing-setup** (to host
the assertions) and **recon-coverage-clamping** (to actually exercise them).

## Phase 0 — Map the system first

Before writing any property, build the dependency picture:

1. `magic/contracts-dependency-list.md` — for every contract/function, list the
   storage slots **read**, storage slots **written**, functions it **calls**,
   and functions that **call it**.
2. `magic/properties-review-priority.md` — order functions/contracts by
   dependency complexity. Functions touching more storage and making more calls
   are reviewed **later** (start simple, build up).

## The property taxonomy

For each contract, brainstorm properties across these categories (full
descriptions in `references/invariant-workshop.md`):

- **Spec-based properties** — behaviors/global checks that match the spec; each
  must cite the doc/comment it comes from.
- **Valid states** — variable combinations that are always safe/valid
  (e.g. solvent, `supply >= borrows`).
- **State transitions** — allowed FSM moves only (e.g. a user cannot
  self-liquidate).
- **Variable transitions** — a single variable changes to a reasonable value
  (e.g. adding supply always increases the value, never overflows).
- **High-level properties** — system-wide truths (e.g. total always equals the
  sum of individual balances).
- **Doomsday checks** — things that must never happen (e.g. a funded user can
  always repay and close their position). Note the conditions on "always".
- **DoS invariants** — behavior that must always work (e.g. `mint` must always
  succeed).
- **Dust invariants** — operations leave no remainders (router ends with zero
  balance; a closed/liquidated account is fully zeroed).
- **Stateful unit tests** — simple before/after checks for a specific operation
  sequence (e.g. you receive the shares returned by `deposit`).

## Writing the assertions

Express properties as fuzzer-checkable assertions (Echidna/Medusa), typically
in the `TargetFunctions`/properties contracts:

- Global/ghost invariants → `property_*` / `invariant_*` functions asserting the
  category checks above.
- Stateful unit tests → handlers that perform the op then assert the
  before/after relationship.
- Prefer asserting on values read from contract state, not hardcoded literals.
- Each spec-based property should reference the documentation/comment it derives
  from.

## Output

`magic/contracts-dependency-list.md`, `magic/properties-review-priority.md`, and
the property/assertion code added to the fuzzing suite, grouped by category and
contract.

## Reference

- `references/invariant-workshop.md` — the canonical definitions of each
  property category with examples.
