---
name: recon-magic-framework
description: >-
  Interactive runner for the Recon-Fuzz/recon-magic-framework smart-contract
  security workflows (audit, scouting, fuzzing setup, invariant properties,
  coverage/clamping, and full composite pipelines). Use when the user invokes
  /recon-magic-framework or asks to run a Recon Magic workflow, pick a fuzzing
  pipeline, or start an automated audit/fuzzing/properties/coverage run on a
  Solidity/Foundry repo. Presents the full workflow menu, lets the user choose,
  then executes the selected workflow's phases against the target repository.
---

# Recon Magic Framework — Interactive Workflow Runner

This skill ports the **entire** Recon-Fuzz/recon-magic-framework workflow set
into Claude. When invoked, it asks the user which workflow to run, then executes
that workflow's phases directly — no Python engine required.

All workflows, agent prompts, and shared reference docs are bundled under
`references/` of this skill:

- `references/catalog.md` — every runnable workflow, grouped, with its **exact
  flattened phase sequence** (the ordered agent prompts + decision gates).
- `references/workflows/*.json` — the original workflow definitions (source of truth).
- `references/agent/*.md` — the 75 agent/sub-agent prompts each phase runs.
- `references/prompts/*.md` — shared docs the agents reference (styleguide,
  clamping-handler-rules, invariant-workshop, objective-coverage, audit-template).

## What to do when invoked

### 1. Establish the target repo
Confirm the working directory is the root of the Solidity/Foundry repo to operate
on (the framework expects to run from a git repo root, or the dir containing
`foundry.toml` for monorepos). If it's ambiguous, ask.

### 2. Present the workflow menu (interactive)
Use **AskUserQuestion** to let the user choose a workflow. There are ~30
workflows, so drill down in two steps (AskUserQuestion allows max 4 options per
question; the "Other" escape lets the user type any workflow name directly):

**Question 1 — pick a category** (header: "Workflow"):
1. **Full pipeline (Recommended)** — end-to-end composite workflows
2. **Single stage** — audit / scouting / setup / properties / coverage / fuzz
3. **Examples & control-flow demos** — jump/loop/skip/test workflows

**Question 2 — pick the specific workflow** within that category, listing each
with its one-line description (see the catalog). Group into ≤4 options per
question and ask follow-ups as needed so **every** workflow is reachable.

The complete grouped menu (use these names + descriptions verbatim):

**Full pipelines (composite — recommended):**
- `compose-scout-setup-properties-coverage` — Scout → Setup → Properties → Coverage (full end-to-end)
- `compose-scout-setup-coverage` — Scout → Setup → Coverage
- `compose-setup-properties-coverage` — Setup → Properties → Coverage (scouting already done)
- `compose-setup-coverage` — Setup → Coverage
- `compose-coverage-properties` — Coverage + Properties together
- `compose-scout-setup-v2` — Scout V2 → Setup V2

**Audit:**
- `audit` — Naive security audit: scoping/prep → critical-stop gate → issue generation

**Scouting:**
- `workflow-fuzzing-scouting` — Scout a codebase to plan the suite
- `workflow-fuzzing-scouting-v2` — Scout V2 (streamlined)

**Fuzzing setup:**
- `workflow-fuzzing-setup` — Scaffold Chimera/Echidna/Medusa suite
- `workflow-fuzzing-setup-v2` — Setup V2 (incl. Foundry/Hardhat migration)

**Properties:**
- `workflow-properties-efficient-v4.0-claude` — Efficient property spec v4.1 (Claude-tuned)
- `workflow-properties-efficient-v4.0` — Efficient property spec v4.1
- `workflow-properties-full-opus` — Full property spec (Opus)
- `workflow-properties-full` — Full property spec
- `workflow-properties-partial-from-setup` — Properties continuing from existing setup

**Coverage:**
- `workflow-fuzzing-coverage` — Full coverage campaign (meaningful values → clamping → lcov, 36 phases)
- `workflow-fuzzing-coverage-short` — Short coverage pass

**Fuzz execution:**
- `workflow-compile-and-fuzz` — Compile then run the fuzzer
- `workflow-fuzz-only` — Run the fuzzer only
- `workflow-echidna-example` — Minimal single-step Echidna example

**Examples & control-flow demos:**
- `workflow-jump-example`, `workflow-skip`, `workflow`, `workflow-loop`,
  `workflow-sample`, `workflow_stop`, `test-composition`, `test-composition-sub`,
  `test_digest_workflow`, `test_missing_file_workflow`

(`workflow-gates` is shared preconditions only — not runnable standalone.)

### 3. Confirm run options
Before executing a real (non-demo) workflow, briefly confirm:
- **Permissions**: the framework's `--dangerous` flag maps to skipping
  permission prompts. Ask whether to proceed step-by-step (default) or run
  uninterrupted.
- Heads-up on length: composite/coverage workflows are long (e.g.
  `workflow-fuzzing-coverage` = 36 phases). Offer to run a single stage first.

### 4. Execute the chosen workflow
Open `references/catalog.md`, find the chosen workflow's **flattened phase
sequence**, and also open `references/workflows/<name>.json` as the source of
truth (it has full prompts, decision operators, and output config). Then run the
phases in order:

- **`task` step (CLAUDE_CODE/OPENCODE)** — load the referenced agent prompt from
  `references/agent/<agent>.md` and execute its instructions against the target
  repo. Agent prompts reference `${PROMPTS_DIR}/<doc>.md`; resolve those to
  `references/prompts/<doc>.md` in this skill. Write artifacts to the `magic/`
  directory in the target repo, exactly as the prompts specify.
- **`task` step (PROGRAM)** — run the shell command / tool from the step's
  `prompt`/command field with `cwd` at the repo root (or `foundry.toml` dir).
- **`decision` step** — evaluate the gate per its `mode`
  (FILE_EXISTS, FILE_CONTAINS, READ_FILE, JSON_KEY_VALUE, GREP, SHELL,
  USE_MODEL, READ_FILE_WITH_MODEL_DIGEST) and apply the matching action
  (CONTINUE / STOP / JUMP_TO_STEP / REPEAT_PREVIOUS_STEP). Honor the loop
  hardcap (max 5 repeats of a decision) to avoid infinite loops.
- **Composite workflows** — already flattened in the catalog; the underlying
  sub-workflow files are in `references/workflows/` if you need detail.

Track progress with a todo list mirroring the phases, commit after phases that
set `shouldCommitChanges: true` (if the user wants commits), and stop early when
a gate says STOP (e.g. `CRITICAL_STOP.md` / `COMPILATION_FAILED.md`).

## Relationship to the other recon-* skills
The thematic skills (`recon-smart-contract-audit`, `recon-invariant-fuzzing-setup`,
`recon-invariant-properties`, `recon-coverage-clamping`) hold the distilled
domain knowledge for one stage each. This skill is the **orchestrator** that runs
the actual multi-phase workflows; lean on those skills for deeper guidance within
a stage.
