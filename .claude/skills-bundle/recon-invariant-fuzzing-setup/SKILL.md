---
name: recon-invariant-fuzzing-setup
description: >-
  Scaffold a Chimera-style invariant fuzzing suite (Echidna/Medusa) for a
  Solidity/Foundry project, ported from Recon-Fuzz's setup/scout workflows. Use
  when asked to set up fuzzing, add Echidna or Medusa, create Setup.sol /
  TargetFunctions / handlers, fix fuzzer compilation, or wire actors and assets.
  Covers Foundry compilation, suite scaffolding, library linking, access-control
  fixes, and the echidna.yaml policy.
---

# Recon Invariant Fuzzing Setup

Stand up a Chimera-framework-style invariant fuzzing suite that runs under both
Echidna and Medusa. Ported from the `setup-v2-phase-*` and `scout-*` sub-agents
of the recon-magic-framework.

## Phase 0 — Ensure Foundry compilation (Do No Harm)

**Run `forge build` first.** If it succeeds, change nothing — do not touch
`foundry.toml`, `remappings.txt`, or run any install command. Only diagnose/fix
if the build fails.

If it fails, detect the project type (in priority order) and install deps:
- `soldeer.lock` / `[soldeer]` → `forge soldeer install` (don't rewrite config)
- `.gitmodules` → `git submodule update --init --recursive && forge install --no-commit`
- `package.json` → install with the right manager (pnpm/yarn/npm by lockfile)
- Hardhat (and no `foundry.toml`) → migrate: detect src dir + solc pragma, scan
  imports to derive remappings, write a minimal `foundry.toml`, swap
  `hardhat/console.sol` → `forge-std/console.sol`.
- Ensure `lib/forge-std` exists (`forge install foundry-rs/forge-std --no-commit`).

Verify with `forge build` and confirm artifacts in `out/`. Do not proceed until
the build is green.

## Phase 1+ — Scaffold the suite

Build the standard Chimera layout (typically under `test/recon/`):

- **`Setup.sol`** — deploys the system under test, wires actors and assets, and
  grants every role so the fuzzer can reach all paths. The constructor used by
  Echidna/Medusa must be `payable`.
- **`TargetFunctions.sol`** — one handler per externally reachable function
  (e.g. `vault_deposit(uint256 amount)` calling `vault.deposit(amount)`),
  typically marked `asActor`.
- **Managers** — use `ActorManager.sol` for actors (`_getActor()`,
  `_addActor`) and `AssetManager.sol` for assets/tokens. `address(this)` is
  fine for privileged/admin roles; add other actors explicitly.
- **`echidna.yaml`** — use the default config (see the style guide). Set
  `corpusDir`, `coverage: true`, assertion `testMode`.

## echidna.yaml policy (critical)

**Never modify `echidna.yaml`** except for one case: **linking libraries** that
have `external`/`public` functions. When you hit a linking error, find and link
**all** such libraries (search every `library` declaration, including `lib/`),
giving each a unique address (`0xf01`, `0xf02`, …) in both `cryticArgs`
(`--compile-libraries=...`) and `deployContracts`. Apply the equivalent
`predeployedContracts` + compilation `args` for `medusa.json`.

## Common setup fixes

- **Access-control reverts** — grant the missing role in `Setup.sol`
  (`vm.prank(admin); c.grantRole(c.ROLE(), addr);`). User funcs → `_getActor()`,
  system funcs → the system address, missing actor → `_addActor` in setup.
- **Echidna/Medusa fail but Foundry compiles** — disable
  `dynamic_test_linking` (set `dynamic_test_linking = false`).
- **Slow** — expect Echidna to take several minutes to compile/run; that's normal.

## Next steps

Once the suite compiles and runs, define what to assert with the
**recon-invariant-properties** skill, then raise line coverage with the
**recon-coverage-clamping** skill.

## Reference

- `references/styleguide.md` — Echidna/Medusa config defaults, library-linking
  recipe, access-control role-fix patterns, and constructor/compilation gotchas.
