# Recon Magic — Claude Skills port

These skills are a workaround port of
[Recon-Fuzz/recon-magic-framework](https://github.com/Recon-Fuzz/recon-magic-framework)
into the Claude Code [Agent Skills](https://docs.claude.com/en/docs/agents-and-tools/agent-skills)
format.

The upstream project is a Python workflow engine (`recon-magic-framework` CLI +
`worker.py`) that orchestrates phased sub-agent prompts (`prompts/agent/*.md`)
via JSON workflows. It can't be `pip`/`uv`-installed *as* a Claude Skill,
because Skills are model-invoked Markdown bundles, not a Python package. The
workaround: distill each major workflow and its reusable reference docs into a
self-contained `SKILL.md` + `references/`, so Claude loads the right domain
knowledge automatically when a matching task comes up — no engine required.

## Skills

| Skill | Purpose | Ported from |
|-------|---------|-------------|
| `recon-magic` | Overview/router + end-to-end methodology | framework README / CLAUDE.md |
| `recon-smart-contract-audit` | Phased security audit & bug reporting | `audit-naive-phase-*`, `audit-template.md` |
| `recon-invariant-fuzzing-setup` | Chimera/Echidna/Medusa suite scaffolding | `setup-v2-phase-*`, `scout-*`, `styleguide.md` |
| `recon-invariant-properties` | Invariant/property taxonomy & spec | `properties-*`, `invariant-workshop.md` |
| `recon-coverage-clamping` | Coverage analysis + clamped handlers | `coverage-phase-*`, `clamping-handler-rules.md`, `objective-coverage.md` |

## Scope of the port

Captured: the reusable domain knowledge — the style guide, the 12 clamping
rules, the LCOV coverage guide, the property taxonomy, the bug-report template,
and the phase-by-phase methodology.

Not captured (requires the upstream engine): automatic git commit-per-step,
decision/looping control flow, the cloud worker, the visual workflow studio, and
the bundled Python CLI tools (`covg_eval`, `targeted_functions`, etc.). To use
those, install the framework from source: `uv tool install --editable .`.
