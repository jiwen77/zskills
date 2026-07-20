---
name: read-project-architecture
description: "Use when a developer wants a human-readable, evidence-grounded architecture and learning guide for an unfamiliar or evolving codebase: identify active entrypoints and configuration, explain the main algorithm or execution path with text diagrams, trace calls, data, state, integrations, persistence, ownership boundaries, and exact source locations."
---

# Read Project Architecture

## Goal

Produce a read-only guide that helps a human first understand the system, then navigate its source.
Answer these questions in order:

1. What does the active system do?
2. What are its main modules and end-to-end path?
3. What data crosses each boundary and how does state change?
4. Which rules, configuration values, and external decisions control behavior?
5. Where is each fact implemented?

Preserve completeness through progressive disclosure, not by placing every detail in the first
diagram or repeating the same fact in several sections.

## Workflow

1. Read repository guidance. Identify the requested scope, report language, active entrypoint, and
   selected or default configuration from current source.
2. Separate active code from legacy, generated, test, example, optional, and experimental paths.
3. Trace the active path end to end: input, orchestration, core processing, state changes, external
   integrations, persistence, and outputs.
4. Divide the main algorithm or execution path into usually 3–7 responsibility-owned modules. Use
   domain responsibilities, not arbitrary directory boundaries.
5. Separate engineering shells—CLI plumbing, batch scheduling, GPU allocation, logging, manifests,
   deployment, and monitoring—unless they change core decisions.
6. Identify cross-module data objects and their lifetimes. Distinguish temporary observations,
   persistent entities or state, and request- or goal-conditioned projections when applicable.
7. Trace important values through defaults, overrides, parsed configuration, constructors, and final
   use. State precedence only when code proves it.
8. For each external decision or service, locate the call site, request or prompt builder, injected
   context, transport, response parser, state effect, and failure policy.
9. Render the report in three layers: orientation, core-module walkthrough, then reference details.
10. Re-read source locations before reporting. Run only lightweight read-only checks unless real
    execution is explicitly requested.

## Evidence rules

- Attach clickable absolute source links to every material condition, formula, call, state transition,
  configuration value, and output. One nearby link may support a compact group of related sentences.
- Distinguish **Evidence**, **Inference**, and **Unknown**. Never present static inference as observed
  execution.
- Separate an effective value from where it is declared, overridden, and consumed.
- Follow the active path first. Mention alternatives only when they affect the requested scope; place
  non-active variants in reference details.
- Derive names, field meanings, and behavior from source. Never invent design intent or fill gaps with
  a plausible architecture.
- Do not modify the target project or launch expensive jobs.

## Output structure

### Layer 1: Orientation

Keep this layer brief enough to scan before reading implementation details.

1. **Scope and effective setup** — active entrypoint, effective configuration, included path, and
   important omissions or unknowns.
2. **System in one paragraph** — state the input, central transformation or responsibility, persistent
   state, and output.
3. **Responsibility map** — use a compact table for the active modules and their primary source owners.
4. **Main module overview** — draw usually 3–7 modules in one fenced `text` diagram. Label principal
   data objects on arrows.
5. **End-to-end walkthrough** — explain one normal cycle in roughly 5–10 ordered steps. Do not repeat
   the diagram box by box; emphasize decisions and state changes.

Example layout only; replace every label with source-backed project facts:

```text
[Input / observation]
         │ InputRecord
         ▼
[Interpretation] ── Candidate[] ──▶ [State update]
                                           │ PersistentState
                                           ▼
                                    [Decision / output]
```

If the engineering shell matters, show it later in a separate peripheral/runtime diagram rather than
wrapping every algorithm box with schedulers, workers, logs, and manifests.

### Layer 2: Core-module walkthrough

Create one Block for each core module. Do not create Blocks for trivial pass-through files. Use a
human label followed by the main code symbol, for example `状态更新（StateUpdater）`.

#### Block N: Human responsibility (`CodeSymbol`)

##### Code index

List only the few source anchors needed to enter the module:

- `[path/to/file.ext:line]`: owner or entry responsibility
- `[path/to/other.ext:line]`: decisive downstream responsibility

##### Responsibility and boundary

Explain in one or two sentences what the module owns and what it deliberately leaves to other
modules. Show the call and data boundary compactly:

```text
caller → InputObject → module.interface(...) → OutputObject / state change → downstream
```

##### Internal flow

Draw a separate fenced `text` flowchart when the module contains multiple transformations, a
decision branch, or an important lifecycle. Prefer a short sequence line for a simple module. Keep
an internal diagram to roughly 4–9 meaningful nodes; split it by phase when it becomes wider or more
dense than the overview it is meant to explain.

##### Data contract

Show data objects that cross this module boundary or control decisions. Never output a bare field
inventory. Add a short meaning in the report language beside every listed field:

```text
DetectedObject — 当前帧中的临时检测结果
├─ detection_id: 本帧内的检测标识，不等同于持久对象 ID
├─ category: 检测到的语义类别
├─ confidence: 检测器对该类别的置信度
└─ position: 由当前观测估计的空间位置
```

Treat the example names as formatting examples, not project facts. For a small data class, show all
core fields. For a large one, show fields that cross boundaries, alter lifecycle, or affect decisions;
group meaningful `metadata` keys by purpose and omit pure logging or diagnostic keys. Define a reused
data object once, then refer back to that definition instead of copying its field tree into every
Block.

When applicable, state the semantic difference among:

- a frame- or request-local observation such as `DetectedObject`;
- a cross-frame or persistent entity such as `ObjectNode`;
- a goal-conditioned hypothesis or result such as `HypothesisNode` or `CandidateResult`.

##### Decisions and rules

Include only rules that change behavior. Use prose for one rule and a table for repeated mappings:

| Rule or value | Effective behavior | Declaration/source | Implementation/use |
|---|---|---|---|
| `{rule}` | `{resolved meaning}` | `[source.ext:line]` | `[implementation.ext:line]` |

Show exact formulas and branch conditions when they are decision-bearing. Explain their practical
effect in plain language.

##### External integration

Include this subsection only when applicable. In the main Block, explain what is sent, what decision
is expected, how the response is parsed, what state it may change, and what happens on timeout,
invalid output, or failure. Keep the complete decision-bearing prompt, request, or payload available
in Layer 3; do not truncate clauses that affect the decision.

Omit headings that add no information. Merge adjacent subsections when the same compact diagram or
table already explains them. Never fill the report with `Not applicable` placeholders.

### Layer 3: Reference details

Include only sections needed for completeness or future source navigation:

- **Configuration resolution** — defaults, override order, effective values, and final consumers.
- **Shared data glossary** — data objects reused across several Blocks, with annotated fields and
  lifetime or ownership.
- **Peripheral/runtime layer** — batch, workers, GPU, logs, manifests, deployment, or monitoring.
- **Persistence and outputs** — state stores, files, databases, checkpoints, reports, and consumers.
- **External decision appendix** — complete decision-bearing prompt/request/payload, injected dynamic
  fields, parser, transport, endpoint, failure policy, and exact source links. Use a collapsible
  `<details>` section when the quoted material is long.
- **Alternatives and inactive paths** — only variants relevant to understanding the active path.
- **Prioritized reading order** — a short route through the source for a new maintainer.
- **Validation note** — checks run, checks skipped, evidence limits, and remaining unknowns.

Layer 3 preserves important evidence without interrupting the main learning path.

## Presentation constraints

- Write in the user's language. Pair a human-readable module label with code identifiers when helpful;
  in Chinese reports, annotate fields with concise Chinese explanations.
- Default to ordinary ASCII or Unicode box-and-arrow diagrams inside fenced `text` blocks. Do not use
  Mermaid unless the user explicitly requests it.
- Keep diagrams top-to-bottom when possible so they remain readable on narrow screens. Give each box
  one responsibility and label important data on arrows.
- Keep the overview at module granularity. Put detailed branches only in their owning module.
- Prefer prose for a single fact, a list for a short sequence, and a table only for repeated mappings
  or comparisons. Avoid wide tables with paragraph-sized cells.
- Keep the code index compact. Put source links in the nearest useful sentence or table cell, but do
  not prefix every sentence with another link.
- Explain a fact once in its natural home. Refer back to it rather than repeating the same field tree,
  configuration rule, or call path.
- Do not expose every directory, class, field, or helper merely because it exists. Cover all important
  responsibilities and decision paths at the level needed to understand and navigate them.

## Completeness check

Before finishing, confirm that the report covers:

- active scope, entrypoint, and effective configuration;
- main modules and the normal end-to-end path;
- cross-module data contracts, ownership, and lifetimes;
- important state transitions, rules, formulas, and failure paths;
- external integrations from request construction through response handling;
- persistence, outputs, and important peripheral runtime behavior;
- exact source anchors, explicit inference/unknown labels, reading order, and validation limits.

Completeness means that every important responsibility and decision is traceable—not that every
implementation detail appears in the main narrative.
