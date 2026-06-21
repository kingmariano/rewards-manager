---
name: recon-magic
description: >-
  Overview and router for the Recon Magic smart-contract security toolkit
  (ported from Recon-Fuzz/recon-magic-framework). Use when a user wants to
  audit a Solidity/Foundry codebase, set up Chimera/Echidna/Medusa invariant
  fuzzing, write invariant properties, or improve fuzzing line coverage, and
  isn't sure which step to start with. Routes to the specialized recon-* skills
  and explains the end-to-end methodology.
---

# Recon Magic

A methodology and set of skills for LLM-driven smart-contract security work,
ported from the [Recon-Fuzz/recon-magic-framework](https://github.com/Recon-Fuzz/recon-magic-framework).
The original is a Python workflow engine that orchestrates phased "agent"
prompts. These skills capture that domain knowledge so Claude can apply it
directly, without the engine.

## When to use which skill

The original framework runs multi-phase workflows. Each major workflow maps to
a skill here:

| Goal | Skill | Original workflow |
|------|-------|-------------------|
| Find bugs / write a security review of a codebase | **recon-smart-contract-audit** | `audit`, `audit-naive-phase-*` |
| Stand up an invariant fuzzing suite (Setup, TargetFunctions, handlers) | **recon-invariant-fuzzing-setup** | `setup-v2-phase-*`, `scout-*` |
| Decide *what* properties/invariants to assert | **recon-invariant-properties** | `properties-*`, `invariant-workshop` |
| Raise Echidna/Medusa line coverage via clamped handlers | **recon-coverage-clamping** | `coverage-phase-*`, `clamping-handler-rules` |

## End-to-end methodology

A typical Recon engagement chains these phases (the framework composes them as
JSON workflows; here you run them as needed):

1. **Compile** — get the target building under Foundry (`forge build -o out
   --build-info`). Migrate from Hardhat only if it doesn't already compile.
2. **Scope & context** — break down the codebase, generate context (e.g.
   `npx -y sol-context@latest`), and prioritize contracts/functions by
   dependency complexity.
3. **Audit** — review production contracts for bugs (use
   **recon-smart-contract-audit**).
4. **Fuzzing setup** — scaffold a Chimera-style suite: `Setup.sol`,
   `TargetFunctions.sol`, `ActorManager`/`AssetManager`, `echidna.yaml`
   (use **recon-invariant-fuzzing-setup**).
5. **Properties** — specify invariants across the property categories
   (use **recon-invariant-properties**).
6. **Coverage** — analyze `lcov` output, identify meaningful values, and add
   clamped handlers to unlock unreached lines (use **recon-coverage-clamping**).

## Core conventions carried over from the framework

- Working artifacts go under a `magic/` directory in the target repo
  (e.g. `magic/audit-prep.md`, `magic/meaningful-values.json`,
  `magic/target-functions.json`).
- **Never modify `echidna.yaml`** except to link libraries with
  `external`/`public` functions.
- Always run commands from the repo root (or the directory containing
  `foundry.toml` for monorepos).
- Use `ActorManager.sol` for actors and `AssetManager.sol` for assets.

## Provenance

These skills are a workaround port: the upstream project is a Python CLI
(`recon-magic-framework`) plus JSON workflows and `prompts/agent/*.md`
sub-agent definitions. The reusable domain knowledge (style guide, clamping
rules, coverage analysis, property taxonomy, bug-report template) has been
bundled here as skill references. To run the full automated engine instead,
install it from source per its README (`uv tool install --editable .`).
