---
name: read-project-architecture
description: "Use when a developer wants a human-readable, evidence-grounded guide to an unfamiliar or evolving codebase: map the project-level components, annotated repository structure, verified import/call skeleton, active entrypoints and configuration, then explain the main algorithm, data, state, integrations, persistence, ownership boundaries, and exact source locations."
---

# Read Project Architecture

## Goal

Produce a read-only guide that helps a human first understand the system, then navigate its source.
Answer these questions in order:

1. What does the active system do?
2. Which source regions make up the project, and which are active, offline, legacy, generated,
   tests, or tooling?
3. How do the project-level components map to directories and to the real import/call path?
4. What are the core algorithm modules and their end-to-end path?
5. What data crosses each boundary and how does state change?
6. Which rules, configuration values, and external decisions control behavior?
7. Where is each fact implemented?

Preserve completeness through progressive disclosure, not by placing every detail in the first
diagram or repeating the same fact in several sections.

## Workflow

1. Read repository guidance. Identify the requested scope, report language, active entrypoint, and
   selected or default configuration from current source.
2. Enumerate the repository root and the primary source subtrees. Separate active code from legacy,
   generated, test, example, tooling, offline-analysis, optional, and experimental paths.
3. Establish a stable set of project-level components, such as entry/configuration, experiment or
   application shell, runtime orchestration, core/domain logic, external integrations, persistence,
   outputs, and offline analysis. Include only components supported by the repository. Assign each a
   short label such as `[A]` and reuse that label in every project-level view.
4. Starting at the active entrypoint, verify the real import and call chain through orchestration,
   core processing, external integrations, persistence, and outputs. Do not infer a call merely from
   directory names or imports; distinguish static imports from runtime calls and optional branches.
5. Divide the main algorithm or execution path into usually 3–7 responsibility-owned modules. Use
   domain responsibilities, not arbitrary directory boundaries.
6. Separate engineering shells—CLI plumbing, batch scheduling, GPU allocation, logging, manifests,
   deployment, and monitoring—unless they change core decisions.
7. Identify cross-module data objects and their lifetimes. Distinguish temporary observations,
   persistent entities or state, and request- or goal-conditioned projections when applicable.
8. Trace important values through defaults, overrides, parsed configuration, constructors, and final
   use. State precedence only when code proves it.
9. For each external decision or service, locate the call site, request or prompt builder, injected
   context, transport, response parser, state effect, and failure policy.
10. Render the report in three layers: project orientation, core-module walkthrough, then repository
    and source-navigation details. Keep the project block diagram, repository tree, import/call
    skeleton, and crosswalk aligned through the same component labels and names.
11. Re-read source locations before reporting. Run only lightweight read-only checks unless real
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

Use the following three Layer headings and subsection order in every report; translate the headings
to the user's language without changing their meaning or order. Layer 1, Layer 2, the first three
Layer 3 views, and the final validation note are mandatory. If source cannot establish a required
fact, keep the section and mark that fact **Unknown** with the inspected evidence instead of silently
omitting it. Optional reference subsections may be omitted.

### Layer 1: Orientation

Keep this layer brief enough to scan before reading implementation details.

1. **Scope and effective setup** — active entrypoint, effective configuration, included path, and
   important omissions or unknowns.
2. **System in one paragraph** — state the input, central transformation or responsibility, persistent
   state, and output.
3. **Project-level block diagram (required)** — show the whole software system, not only its algorithm
   kernel. Use stable labels such as `[A]`–`[G]` and cover the active entry/configuration, engineering
   or experiment shell, runtime orchestration, core/domain logic, external adapters or services,
   persistence/outputs, and offline evaluation or diagnostics when those areas exist. Mark inactive
   or offline branches explicitly and label important cross-boundary data on arrows.
4. **Responsibility map** — use a compact table for the labeled components, their responsibility,
   active status, and primary source owners.
5. **End-to-end walkthrough** — explain one normal cycle in roughly 5–10 ordered steps. Do not repeat
   the diagram box by box; emphasize decisions and state changes.

Example layout only; replace every label with source-backed project facts:

```text
[A: Entry / configuration]
           │ ParsedConfig + Input
           ▼
[B: Application shell] ── WorkItem ──▶ [C: Runtime orchestration]
                                             │ Observation / Request
                     ┌───────────────────────┼───────────────────────┐
                     ▼                       ▼                       ▼
             [D: Core/domain]       [E: External adapters]   [F: Persistence/output]
                     │ Result / factual events                        │
                     └───────────────────────────────┬────────────────┘
                                                     ▼
                                           [G: Offline analysis]
```

The project-level diagram establishes composition and ownership. It must not collapse the repository
into only the core algorithm. Keep scheduling, workers, logs, and manifests at subsystem granularity;
show their internal mechanics later only when they affect understanding.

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

Begin with these three required source-navigation views, in this order:

1. **Repository structure view (required)** — provide an annotated directory tree that shows all
   relevant top-level areas, the primary source subtrees, and the few owner or entry files needed to
   navigate the implementation. Reuse the project component labels from Layer 1. Render the tree in
   a fenced `text` block and mark regions as `[active]`, `[offline]`, `[legacy]`, `[generated]`,
   `[tests]`, `[tooling]`, or another factual lifecycle label. Show enough depth to locate
   responsibility without mechanically dumping every file. Generated results, caches, data, and
   weights should appear only as collapsed roots when they matter to orientation.
2. **Runtime import/call skeleton (required)** — draw the verified active path from executable
   entrypoint through configuration, orchestration, runtime, core/domain logic, adapters,
   persistence, and outputs in a fenced `text` block. Name decisive modules and symbols, show
   direction, and cite the call sites. Mark `imports`, `calls`, callbacks, and conditional or
   optional branches when the distinction matters. This is an execution/dependency view, not a
   second directory tree.
3. **Component-to-directory crosswalk (required)** — use a compact table to map every Layer 1
   component label to its owned directories or files and its position in the runtime skeleton. Use
   `offline only`, `not on active path`, or another evidence-backed status where appropriate. A
   reader must be able to move from a diagram box to source and then back to its caller or consumer
   without guessing.

Then include only the additional sections needed for completeness or future source navigation:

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

Always finish with **Validation note** — checks run, checks skipped, evidence limits, and remaining
unknowns.

Layer 3 preserves important evidence without interrupting the main learning path.

## Presentation constraints

- Write in the user's language. Pair a human-readable module label with code identifiers when helpful;
  in Chinese reports, annotate fields with concise Chinese explanations.
- Default to ordinary ASCII or Unicode box-and-arrow diagrams inside fenced `text` blocks. Do not use
  Mermaid unless the user explicitly requests it.
- Keep diagrams top-to-bottom when possible so they remain readable on narrow screens. Give each box
  one responsibility and label important data on arrows.
- Keep the overview at module granularity. Put detailed branches only in their owning module.
- Use the same label and responsibility name for a project component in the Layer 1 diagram,
  responsibility map, repository tree, runtime skeleton, and crosswalk. Do not silently rename or
  regroup components between views.
- The repository tree explains physical composition and lifecycle; the runtime skeleton explains
  verified dependency and execution order. Do not duplicate one view under the other heading.
- The project-level diagram must show how the complete active product is assembled. A diagram of only
  the algorithm or only the package internals does not satisfy this requirement.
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
- a project-level component diagram that includes the engineering shell, runtime, core, integrations,
  persistence/outputs, and offline consumers that actually exist;
- an annotated repository tree with lifecycle classification and reusable component labels;
- a source-backed runtime import/call skeleton that is distinct from the directory tree;
- a complete component-to-directory crosswalk with no unexplained or inconsistent labels;
- main modules and the normal end-to-end path;
- cross-module data contracts, ownership, and lifetimes;
- important state transitions, rules, formulas, and failure paths;
- external integrations from request construction through response handling;
- persistence, outputs, and important peripheral runtime behavior;
- exact source anchors, explicit inference/unknown labels, reading order, and validation limits.

Completeness means that every important responsibility and decision is traceable—not that every
implementation detail appears in the main narrative.
