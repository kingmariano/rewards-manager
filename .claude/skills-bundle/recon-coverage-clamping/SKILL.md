---
name: recon-coverage-clamping
description: >-
  Raise Echidna/Medusa fuzzing line coverage by analyzing lcov output and adding
  clamped handlers, ported from Recon-Fuzz's coverage workflow. Use when asked to
  improve fuzzing/test coverage, write clamped handlers, identify meaningful
  values for clamping, analyze coverage.lcov, or figure out why the fuzzer isn't
  reaching certain lines. Covers meaningful-value extraction, LCOV analysis, and
  the mandatory clamping rules.
---

# Recon Coverage & Clamping

Increase the line coverage of an invariant fuzzing campaign by finding the
values that unlock unreached code and writing clamped handlers that feed them
in. Ported from the `coverage-phase-*` sub-agents, the clamping rules, and the
LCOV guide of the recon-magic-framework. Assumes a suite already exists
(see **recon-invariant-fuzzing-setup**).

## Phase 0 — Identify meaningful values (`magic/meaningful-values.json`)

For each function listed in `magic/target-functions.json`, find the value that
*constrains* it — the thing that makes random inputs revert and blocks coverage.
Trace the actual failing operation (`require`s, `transferFrom`, balance/collateral
checks), not just the obvious one. Record each as:

```json
[
  { "target_function": "vault_deposit",
    "type": "max",
    "value": "uint256 amount",
    "access": "asset.balanceOf(_getActor())" }
]
```

- `type`: `max` (use with modulo to bound) or `exact` (replace the param, e.g. a
  required `MarketParams` struct created in `Setup`).
- **Never** use `type(uint256).max` (the fuzzer already explores the full range).
- **Never** hardcode literals in `access` — always reference contract state,
  constants, or calls (e.g. `market.FEE_MAX()`), so the source is unambiguous.
- Identify **all** constraining params per function; create one entry each.

## Phase 1+ — Write clamped handlers

Add `*_clamped` handlers driven by the meaningful values. The non-negotiable
rules (full detail + examples in `references/clamping-handler-rules.md`):

1. **`+ 1` after every modulo** — `amount %= (balance + 1);` (lets the max value
   through). This is mandatory.
2. Name handlers with the `_clamped` suffix.
3. A clamped handler makes **exactly one** state-changing call — to its
   **unclamped** counterpart (never the contract directly, never two writes).
4. Remove unused parameters that clamping makes unnecessary.
5. Clamp recipient/initiator addresses to tracked actors (`_getActor()`), not
   random addresses.
6. Only add a clamped handler when the search space is genuinely too large to
   reach a line; if a longer run would hit it, don't.
7. **Never** use `require`/early-return as clamping (those paths get pruned in
   shrinking anyway).
8. **Never** add conditional logic to selectively apply clamping, and never
   clamp to avoid reverts inside the clamp itself — let it revert.
9. For boundary-driven branches with no meaningful value, add a dedicated
   clamped handler that drives the state variable to its boundary, and name it
   for the specific action (e.g. `vault_liquidate_full_clamped`).
10. Store significant system values (markets, positions) as state variables
    (e.g. `defaultMarketParams`) and update them whenever a new one is created,
    so clamped handlers always reference a valid one.
11. For multi-step prerequisites (e.g. supply then borrow) use a **shortcut
    handler** that calls multiple clamped handlers — not multiple writes in one
    clamped handler.

## Phase 2+ — Measure with LCOV and iterate

Coverage files live in `echidna/` as `coverage.<timestamp>.lcov` (use the
highest timestamp). Full command reference in `references/objective-coverage.md`.

```bash
lcov --summary echidna/coverage.<timestamp>.lcov            # overall %
lcov --list    echidna/coverage.<timestamp>.lcov            # per-file
lcov --extract echidna/coverage.<timestamp>.lcov '**/Vault.sol' -o v.info
```

Drill into a function to see exactly which lines block coverage, add/adjust the
clamped handler that targets those lines, re-run the fuzzer, and confirm
coverage increased (it should rise as the timestamp increases). Repeat until the
target lines are covered.

## Output

`magic/meaningful-values.json`, the `*_clamped` handlers added to
`TargetFunctions`, and a record of before/after line coverage for the targeted
contracts/functions.

## References

- `references/clamping-handler-rules.md` — the 12 mandatory clamping rules with
  good/bad Solidity examples.
- `references/objective-coverage.md` — LCOV analysis guide for measuring and
  comparing coverage.
