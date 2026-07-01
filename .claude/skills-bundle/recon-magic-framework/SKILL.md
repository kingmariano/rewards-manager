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
that workflow's phases directly — no Python engine required. It is fully
self-contained: every workflow, agent prompt, reference doc, and stage guide is
bundled under `references/`.

- `references/catalog.md` — every runnable workflow, grouped, with its **exact
  flattened phase sequence** (the ordered agent prompts + decision gates).
- `references/workflows/*.json` — the original workflow definitions (source of truth).
- `references/agent/*.md` — the 75 agent/sub-agent prompts each phase runs.
- `references/prompts/*.md` — shared docs the agents reference (styleguide,
  clamping-handler-rules, invariant-workshop, objective-coverage, audit-template).
- `references/guides/*.md` — distilled domain guidance for each stage (audit,
  fuzzing setup, properties, coverage/clamping, and overview). Consult the
  matching guide for deeper help within a stage.

## What to do when invoked

### 0. Resume check (do this FIRST, before showing any menu)
This suite can run for a long time and may span usage-limit windows or fresh
sessions. Before anything else, check the target repo for a checkpoint at
`magic/recon-progress.json`.

- **If it exists and `magic/recon-COMPLETE.md` does not:** do NOT show the menu.
  Announce the in-progress workflow, then **resume** — continue from the first
  phase listed in `phases` that is not in `completed`. Re-run only that
  next-incomplete phase (a phase cut off mid-run is simply redone). Skip to "Execute".
- **If `magic/recon-COMPLETE.md` exists:** report that the workflow is already
  complete and ask whether to start a new one.
- **If no progress file exists:** this is a fresh start — continue to step 1.

See "Resumability" below for the checkpoint format and rules.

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
- **Toolchain**: the workflows shell out to `forge` (Foundry) and, for fuzzing
  stages, `echidna` / `medusa` / `lcov`. If a needed tool is missing, tell the
  user how to install it rather than failing silently.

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

## Resumability (long / multi-day runs across usage-limit resets)
The full suite may outlast a single session or usage window. To make it safe to
stop and resume in a **fresh** session (e.g. a scheduled routine re-run after the
limit resets) with no human "continue", checkpoint progress into the target repo:

1. **At the very start of a fresh run**, after the user picks a workflow, write
   `magic/recon-progress.json`:
   ```json
   {
     "workflow": "<workflow-name>",
     "phases": ["<flattened phase 1>", "<phase 2>", "..."],
     "completed": [],
     "updated": "<ISO-8601 timestamp>"
   }
   ```
   The `phases` array is the full flattened sequence from `references/catalog.md`.
2. **After each phase completes**, append it to `completed`, refresh `updated`,
   write the file, and (if commits are enabled) `git add magic/ && git commit` so
   the checkpoint is durable. The next session derives the resume point purely
   from this committed file — so a session cut off by the usage limit or a
   reclaimed container loses at most the single in-progress phase.
3. **On every invocation**, the resume check in step 0 decides menu-vs-resume.
4. **When the last phase finishes**, write `magic/recon-COMPLETE.md` (with a short
   summary) and report.

### Auto-continue after a usage-limit reset (no manual "continue")
Set up a **scheduled Routine** at <https://claude.ai/code/routines> pointed at the
target repo. Because scheduled runs that hit the usage limit are rejected until
the window resets — and the next scheduled run after the reset executes
automatically — a recurring routine *is* the "wait for reset, then resume" worker.

- **Schedule:** a recurring cadence (minimum 1 hour; e.g. every 3–5 hours so a
  run lands shortly after each window reset).
- **Repository:** the target repo. Enable **Allow unrestricted branch pushes** and
  work on a fixed branch (e.g. `recon/run`) so each run can read the previous
  run's checkpoint. Routines clone the **default branch**, so the prompt must
  `git fetch origin recon/run && git checkout recon/run` at the start if that
  branch exists (else create it), then push the checkpoint back to it each phase.
- **Routine prompt (self-contained):**
  > Run /recon-magic-framework on this repo in **resume mode**. First `git fetch
  > origin recon/run` and check it out if it exists (else create it from the
  > default branch). If `magic/recon-COMPLETE.md` exists, stop and report done.
  > Otherwise read `magic/recon-progress.json` and continue from the first phase
  > not in `completed`; commit + push `magic/` to `recon/run` after each phase.

This loop needs no usage-meter reading and no 97% threshold: each phase is
checkpointed, so stopping anywhere is safe and the next post-reset run resumes
exactly where it left off. (If you'd rather never pause, enabling usage credits
under Settings → Billing lets routines continue on metered overage instead.)

## Per-stage deep guidance
For richer help within a single stage, read the matching bundled guide:
- `references/guides/recon-smart-contract-audit.md` — phased audit & bug reporting
- `references/guides/recon-invariant-fuzzing-setup.md` — Echidna/Medusa scaffolding
- `references/guides/recon-invariant-properties.md` — invariant/property taxonomy
- `references/guides/recon-coverage-clamping.md` — coverage analysis + clamped handlers
- `references/guides/recon-magic.md` — overview + end-to-end methodology
