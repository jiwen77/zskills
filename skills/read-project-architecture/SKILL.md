---
name: read-project-architecture
description: Use when a developer wants to understand an unfamiliar or evolving codebase, trace entrypoints and call paths, locate ownership boundaries, follow configuration or data flow, inspect integrations, or obtain an architecture guide tied to exact source locations.
---

# Read Project Architecture

## Purpose

Produce a read-only architecture guide that a developer can follow directly in source. Keep it clean: show a compact code index first, then interfaces, flow, decisions, and configuration with precise locations.

## Workflow

1. Read repository guidance and identify the requested scope, active entrypoint, and selected configuration.
2. Map directories by current responsibility. Separate active code from legacy, generated, test, example, and optional paths.
3. Trace the active path from entrypoint through orchestration, core logic, integrations, and outputs.
4. Divide the path into responsibility-owned Blocks appropriate to the project, such as bootstrap, configuration, input adapters, application/core logic, infrastructure, and persistence/output.
5. Trace important values through defaults, overrides, parsed configuration, constructors, and final use.
6. For external integrations, locate the call site, request builder, payload or prompt, response parser, and failure policy.
7. Re-read current line numbers before reporting. Run only lightweight read-only checks unless real execution is explicitly requested.

## Evidence rules

- Attach a clickable absolute file link and line range to every material claim, condition, formula, call, state transition, and output—not only section headings.
- Distinguish `Evidence`, `Inference`, and `Unknown`; never present static inference as observed execution.
- Separate effective values from their declaration and source. State override precedence only when code proves it.
- Follow the active path. Mention alternatives only when they affect the requested scope.
- Do not modify the target project, launch expensive jobs, or invent design intent.

## Output structure

Start with:

1. Scope and effective configuration.
2. Project responsibility table.
3. Compact end-to-end call graph.

Then use this structure consistently.

### Block N: Responsibility

#### Code index

- `[path/to/file.ext:line]`, lines X–Y: concise ownership statement
- `[path/to/other.ext:line]`, lines A–B: downstream responsibility

Keep this directory-like index even when detailed links appear later.

#### Interface and call relationship

```text
caller → interface(inputs) → callee → output or state change
```

State who calls it, what it calls, and what it returns or mutates.

#### Core flow

Use a short sequence or small table. Keep source links near the claims they support without interleaving a long link list with prose.

#### Rules and sources

| Rule or value | Effective value | Declaration/configuration source | Implementation/use |
|---|---:|---|---|
| `{rule name}` | `{resolved value}` | `[source.ext:line]` | `[implementation.ext:line]` |

Every row must point to the exact condition or assignment that supports it.

#### External integration

Include only when applicable. Quote the complete decision-bearing request, query, payload, or prompt portion. Locate the call site, builder, attached context, response parser, endpoint or transport, and failure behavior.

Finish with a prioritized reading order and a validation note listing checks run, checks skipped, and remaining unknowns.

## Presentation constraints

- Preserve the code index at the start of every Block; use detailed tables afterward.
- Prefer tables for repeated mappings and a small call graph for sequence.
- Module-level locations alone are insufficient; a link before every sentence is too fragmented. Put each link in the nearest useful cell or sentence.
- For large projects, cover the active execution path first and label omitted subsystems.
