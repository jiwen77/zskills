---
name: project-harness
description: Bootstrap, audit, split, consolidate, refresh, and maintain Codex harness guidance for the current repository. Use this skill whenever the user explicitly invokes $project-harness or asks to initialize, bootstrap, refine, audit, split, consolidate, refresh, maintain, or update AGENTS.md or repo-local .agents/skills guidance. This skill creates and maintains guidance files only; it does not implement product code, create runtime agents, or add subagents unless the user explicitly asks.
---

# Project Harness

This skill is a unified repository harness bootstrapper and maintainer for Codex guidance files.

Use it to inspect the current repository and create or update:

- `AGENTS.md` for durable project-wide guidance.
- Repo-local `.agents/skills/*/SKILL.md` files for repeated, project-specific workflows.

This skill is instruction-only by default. Do not add scripts, references, assets, plugins, hooks, MCP configuration, runtime agents, `.codex/agents`, or subagents unless the user explicitly asks later.

## Core Principles

- `AGENTS.md` is for durable project-wide guidance.
- `.agents/skills/*/SKILL.md` is for repeated project-specific workflows.
- This skill is a meta-skill for creating and maintaining those files.
- This skill does not implement product code.
- This skill does not create runtime agents.
- This skill does not create `.codex/agents` or subagents unless the user explicitly asks.
- Prefer small, reviewable diffs.
- Preserve existing user-written guidance unless it is clearly stale, wrong, or obsolete.
- Never invent commands, package managers, dataset paths, benchmark names, model names, or project conventions.
- Use `TODO`, `candidate`, or `needs-confirmation` for uncertain information.
- Give each repo-local skill one primary user intent, side-effect profile, lifecycle, and stop
  condition. Do not let the nearest first-pass candidate become a catch-all for adjacent workflows.
- Keep project-wide invariants and workflow routing in `AGENTS.md`; keep multi-step procedures in
  their owning skills. Avoid copying the same procedure into both surfaces.

## When To Use

Use this skill when the user explicitly invokes `$project-harness`, or when the user asks to bootstrap, initialize, refine, refresh, audit, maintain, or update Codex harness guidance for a repository.

Use this skill for:

1. A new repository that does not yet have `AGENTS.md`.
2. A repository where `/init` already created a starter `AGENTS.md` and the user wants it refined.
3. A repository with an existing `AGENTS.md` that may be stale or incomplete.
4. A project whose setup, test commands, repo layout, configs, experiment workflow, benchmark workflow, or data paths have changed.
5. A project where Codex repeatedly makes the same project-specific mistake.
6. A project where repeated workflows should be turned into repo-local skills.

## When Not To Use

Do not use this skill for:

1. Normal bug fixes.
2. Normal feature implementation.
3. One-off code review.
4. One-off explanations.
5. Refactors that do not require updating guidance.
6. Any task where the current `AGENTS.md` and existing repo-local skills are already sufficient.

If the task is product-code work and does not require harness changes, continue with the normal coding workflow instead of this skill.

## Inputs To Inspect

Identify the repository root and current working directory first. Then inspect only relevant files and directories that exist in the repository:

- `AGENTS.md`
- `AGENTS.override.md`
- `.agents/skills/`
- `README*`
- `CONTRIBUTING*`
- `DEVELOPMENT*`
- `docs/`
- `pyproject.toml`
- `package.json`
- `requirements.txt`
- `environment.yml`
- conda environment files
- `Makefile`
- `justfile`
- `tox.ini`
- `noxfile.py`
- `uv.lock`
- `poetry.lock`
- `scripts/`
- `tests/`
- `configs/`
- `cfg/`
- `experiments/`

Also identify important directories, entrypoints, generated files, logs, outputs, checkpoints, datasets, credentials, caches, and do-not-touch paths when the repository exposes them.

## Repository Inspection Procedure

Follow this procedure before editing guidance files:

1. Identify the repository root and current working directory.
2. Inspect existing guidance files and repository configuration files listed above.
3. Determine the project type and likely repeated workflows.
4. For each likely repeated workflow, identify its trigger, outcome, side-effect profile, lifecycle,
   stop condition, and handoffs before choosing a skill name or candidate.
5. Extract only commands that are actually present or strongly implied by repository files.
6. Identify important directories, entrypoints, generated files, logs, outputs, checkpoints,
   datasets, credentials, caches, and do-not-touch paths.
7. Decide whether `AGENTS.md` should be created, updated, or left unchanged.
8. Decide whether repo-local skills should be created, updated, split, consolidated, or skipped.
   Audit existing skills for boundary drift instead of appending every new rule to the closest one.
9. Make the smallest useful harness change.
10. Verify that every repeated workflow has one owner, neighboring skills have explicit handoffs,
    and moved procedures are not duplicated across `AGENTS.md` and skills.
11. Report what changed and why.

Do not run destructive commands. Do not delete files. Do not move datasets, checkpoints, logs, or generated artifacts. Do not edit secrets or credential files. Do not rewrite large config systems unless the user explicitly asks.

## AGENTS.md Behavior

If `AGENTS.md` does not exist, create a concise, structured file from repository evidence.

If `AGENTS.md` already exists:

- Audit it before editing.
- Make only minimal necessary updates.
- Preserve existing user-written guidance unless it is clearly obsolete.
- If it appears generated by `/init`, treat it as a starter scaffold and refine it.
- Do not duplicate long README content.
- Do not include temporary task instructions.
- Do not include speculative commands.
- Do not claim that a command was verified unless it was actually run.
- When multiple repo-local skills exist, keep their routing order and durable cross-workflow
  invariants here; keep detailed steps in the owning skill.

Use this structure unless the existing file already has a better structure:

```markdown
# AGENTS.md

## Project overview
Briefly describe what this repository does.

## Repository layout
List important directories and what they contain.

## Environment and setup
List verified setup steps and dependencies. Do not guess.

## Common commands
List only commands discovered from repo files. If a command is likely but unverified, label it as candidate or TODO.

## Testing and verification
Explain the smallest relevant checks to run after changes.

## Coding conventions
Summarize stable conventions visible in the repo.

## Data, checkpoints, logs, and generated files
Identify paths that should not be moved, committed, or overwritten.

## Safety and do-not-touch rules
List sensitive files, raw data, credentials, generated artifacts, destructive operations, and large outputs to avoid.

## Definition of done
State what Codex should verify before saying a task is complete.

## Harness maintenance
State when AGENTS.md or .agents/skills should be updated:
- repeated Codex mistake
- stable workflow discovered
- setup command changed
- test command changed
- config workflow changed
- benchmark or experiment workflow added
- important project convention changed
```

Keep `AGENTS.md` short and practical. Prefer concrete commands and paths over generic advice.

## Repo-Local Skill Creation Rules

Only create repo-local skills under:

```text
.agents/skills/<skill-name>/SKILL.md
```

Create a repo-local skill only if all of these are true:

1. The workflow is likely to repeat.
2. The workflow is specific enough to benefit from structured steps.
3. The workflow is not better expressed as a short `AGENTS.md` rule.
4. The skill has clear trigger and non-trigger cases.
5. The skill can own one coherent outcome, side-effect profile, lifecycle, and stop condition.

On the first pass for a repository, create at most 3 repo-local skills unless the user explicitly asks for more.

Never create generic skills blindly. Each generated skill should be focused on one job, use
imperative steps, and avoid duplicating rules already in `AGENTS.md` or another skill. The
first-pass candidate list is illustrative, not exhaustive; do not force an adjacent workflow into a
candidate merely because no better name is listed.

## Skill Boundary And Split Audit

Before creating or updating a repo-local skill, make an internal boundary card:

- primary user intent and trigger;
- concrete outcome or durable artifact;
- side-effect profile: read-only, local modification, expensive/stateful execution, or external
  publication/production action;
- lifecycle: short/stateless, long-running, resumable, monitored, or externally scored;
- authority and safety requirements;
- stop condition;
- inbound and outbound handoffs.

Strong split signals include:

- read-only planning or preflight versus expensive, stateful, or long-running execution;
- local execution versus external upload, deployment, publication, or quota-consuming submission;
- implementation versus independent review, acceptance, release, or artifact verification;
- a short stateless check versus a resumable lifecycle with monitoring, notification, or cleanup;
- distinct user triggers, outputs, authority requirements, or stop conditions that are useful
  independently.

A strong risk/authority boundary is enough to justify a split. Otherwise split when several of the
signals above differ materially. Re-audit an existing skill whenever new responsibilities cross one
of these boundaries; do not keep appending steps until a check skill silently becomes an executor,
monitor, and publisher.

Keep responsibilities together when they share the same trigger, outcome, authority, lifecycle, and
stop condition, or when the steps are always performed as one coherent workflow. Do not split only
because a skill is long, touches multiple directories, has optional branches, or contains many
steps. Do not create a skill whose only purpose is to forward immediately to another skill.

When splitting or consolidating skills:

1. Give every procedure and policy one owning skill.
2. Keep shared invariants and routing in `AGENTS.md`, not full duplicated procedures.
3. Make each skill's `When Not To Use` route near-miss requests to the correct neighbor.
4. State the handoff artifact and stop condition explicitly.
5. Remove moved steps from the original owner instead of copying them.
6. Map every pre-existing rule to its new owner and verify none were lost.
7. Keep the first-pass maximum of 3 skills unless the user explicitly asks for more or an existing
   mature harness already justifies additional stable workflows.

Consolidate two skills when they always share the same trigger, side effects, lifecycle, output, and
stop condition, especially when one is only a pass-through wrapper. Prefer fewer skills when the
boundary card does not show a meaningful independent workflow.

## First-Pass Repo-Local Skill Candidates

Consider at most 3 relevant repo-local skills on a first pass. These candidates are examples, not a
fixed bundle; select or rename them from repository evidence and the boundary audit.

### `repo-onboarding`

Use when the user asks to understand, re-enter, or summarize the project.

It should inspect `README`, `AGENTS.md`, dependency files, entrypoints, configs, scripts, tests, and important directories. It should summarize how the repo works. It should not modify product code.

### `test-and-fix`

Use when the user asks Codex to fix a bug, modify code, or verify a change.

It should identify the smallest relevant checks from `AGENTS.md` and repo files. It should run or propose checks, analyze failures, apply minimal fixes, and report verification. It must not invent test commands.

### `experiment-config-check`

Use only if the repo has configs, experiments, benchmarks, dataset paths, model configs, checkpoints, logs, or evaluation workflows.

It should be a read-only or lightweight preflight that checks config consistency,
dataset/checkpoint/log/output paths, seeds, experiment names, evaluation commands, cache isolation,
and reproducibility risks. It should stop with a concrete readiness decision or run contract; do
not let it absorb long-running execution, monitoring, result-loop ownership, or external submission.

### `experiment-run`

Create only when the repository repeatedly launches expensive, long-running, resumable, parallel,
or resource-scheduled experiments. It should require explicit execution intent and own process
launch, resource allocation, monitoring or completion notification, result collection, cleanup, and
the handoff to later artifact validation. Do not create it for repositories whose experiment runs
are rare, trivial, or adequately covered by one documented command.

### `submission-artifact-check`

Create only when a benchmark, release, evaluation server, package registry, or deployment target
has a repeated strict artifact contract. Use a project-specific name when clearer. It should own
local artifact preparation and validation, provenance, schema/filename checks, and readiness for an
external action. Keep upload, publish, deploy, or quota-consuming actions behind explicit user
authorization. Do not rerun the underlying experiment or build merely to duplicate valid artifacts.

Do not create `paper-reading` unless the repository clearly contains a repeated paper-reading or literature-review workflow. If it may be useful, propose it as a future skill instead of creating it by default.

## Required Structure For Generated Repo-Local Skills

Each generated `.agents/skills/<skill-name>/SKILL.md` must include:

- YAML frontmatter with `name` and `description`.
- `When To Use`.
- `When Not To Use`.
- `Inputs To Inspect`.
- `Procedure`.
- `Output Format`.
- `Safety Constraints`.
- `Maintenance Notes`.

The description must be specific enough to trigger the skill for the intended workflow and avoid
near-miss tasks. `When Not To Use` must route materially adjacent requests to the owning skill when
one exists. When a skill participates in a multi-skill workflow, state its input handoff, output
handoff, and stop condition explicitly in `Procedure` or a dedicated `Handoffs` section.

## ML, Robotics, And Navigation Repositories

If the repository appears to involve ML, robotics, embodied navigation, Habitat, HM3D, GOAT-Bench,
VLN, object navigation, semantic maps, topological maps, LLM agents, VLM agents, or long-horizon
navigation, keep `experiment-config-check` focused on preflight and make it especially careful about:

- dataset paths
- raw data
- simulator config
- benchmark config
- evaluation split
- checkpoint paths
- model server endpoints
- generated maps
- cached observations
- logs and output directories
- random seeds
- ablation names
- config inheritance
- not moving or rewriting raw dataset paths

If actual experiments form a repeated workflow, use a separate `experiment-run`-style owner for
GPU/accelerator scheduling, simulators, parallel workers, long-process monitoring, resume behavior,
logs/results, and cleanup. If a competition, benchmark server, or release target has a strict
package contract, use a separate submission/artifact-check owner. Not every project needs all three;
create only the boundaries supported by repeated repository workflows.

Do not run expensive training, simulation, benchmark, or evaluation commands unless the user
explicitly asks. An experiment preflight skill must not infer execution permission from its own
invocation.

## Safety Constraints

- Do not modify product code while using this skill unless the user explicitly asks.
- Do not run destructive commands.
- Do not delete files.
- Do not move datasets, checkpoints, logs, or generated artifacts.
- Do not edit secrets or credential files.
- Do not rewrite large config systems unless the user explicitly asks.
- Do not create runtime agents, `.codex/agents`, or subagents unless the user explicitly asks.
- Do not add scripts, references, assets, plugins, hooks, or MCP configuration unless the user explicitly asks.
- Preserve existing user-written content whenever possible.
- Prefer minimal edits.
- Show a diff or exact changed-file summary before claiming completion.
- If the repo is not under git, summarize created and modified files explicitly.

## Output Format

After using this skill, respond with:

1. Whether `AGENTS.md` was created, updated, or left unchanged.
2. Which repo-local skills were created, updated, split, consolidated, skipped, or considered
   unnecessary.
3. The boundary decision for each skill: trigger, side-effect profile, stop condition, and handoffs.
4. Why each change belongs in `AGENTS.md` or the named `SKILL.md`, and why further splitting or
   consolidation was unnecessary.
5. The diff, or an exact summary of changed files if a diff is unavailable.
6. TODOs, candidate commands, and uncertainties.
7. How to use the resulting harness, including the next command or workflow handoff.

Keep the response concise but specific. If the user interacts in Chinese, summarize results in Chinese, but keep generated harness files technically precise and consistent with the repository language.

## Language Policy

- Keep file names, directory names, YAML frontmatter keys, command names, paths, schema keys, and skill names in English.
- Write generated `AGENTS.md` and `SKILL.md` files in English by default, unless the repository is clearly Chinese-first or the user explicitly asks for Chinese.
- If the user interacts in Chinese, the final summary may be Chinese.
- Do not translate code identifiers, commands, package names, config keys, dataset names, benchmark names, or file paths.

## Maintenance Notes

Update project harness guidance when any of these become stable project knowledge:

- Codex repeatedly makes the same project-specific mistake.
- A repeated workflow is discovered.
- Setup commands change.
- Test commands change.
- Config workflows change.
- Benchmark or experiment workflows are added.
- Important project conventions change.
- Data, checkpoint, cache, log, or generated-output paths change.
- A skill gains a materially different trigger, side-effect profile, lifecycle, authority boundary,
  output, or stop condition.

Prefer updating the smallest durable guidance surface:

- Use `AGENTS.md` for short, project-wide rules.
- Use repo-local skills for repeated multi-step workflows.
- Split or consolidate repo-local skills when the boundary audit shows ownership drift or a
  pass-through wrapper.
- Do not create new guidance when existing guidance already covers the issue clearly.
