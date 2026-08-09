---
name: read-project-architecture
description: "Use when a developer wants a concise, evidence-grounded architecture guide for an unfamiliar or evolving codebase. Create or refresh one PROJECT_ARCHITECTURE.md that leads with a paper-style ASCII core-algorithm diagram, then explains data/state flow, project composition, repository structure, and the verified runtime call path."
---

# Read Project Architecture

## Purpose

Create a durable architecture guide that a human can read in order:

1. understand what the project does in 30 seconds;
2. see the core algorithm as one paper-style block diagram;
3. follow data and state through the important algorithm stages;
4. understand how the whole software project is assembled;
5. move from each conceptual module to its real files and callers.

Optimize for comprehension, not inventory size. A complete guide makes every important responsibility
traceable without listing every file, class, field, branch, prompt, or configuration value.

## Output artifact

The default deliverable is:

`{project_root}/PROJECT_ARCHITECTURE.md`

Honor a user-specified Markdown path when one is explicitly provided. Otherwise always use the
default name.

- On the first run, create the document.
- On later runs, read the entire existing document and update it in place.
- Never create `v2`, numbered, dated, or timestamped copies merely because the skill is rerun.
- Correct stale generated material and remove repeated explanations.
- Preserve useful human-authored notes. If they no longer fit the generated section, move them to a
  clearly labeled `Preserved Manual Notes` section instead of silently deleting them.
- If the user explicitly requests chat-only output, do not write the file.
- Apart from this architecture document, do not modify product code, configuration, data, or generated
  experiment artifacts.

Wrap the maintained body with these invisible markers:

```markdown
<!-- read-project-architecture:managed:start -->
... maintained architecture guide ...
<!-- read-project-architecture:managed:end -->
```

When markers already exist, replace only the managed region and preserve material outside it. When an
older document has no markers, revise it once into this form while retaining non-duplicative manual
content.

## Workflow

1. Read repository guidance and the complete existing architecture document, if present.
2. Identify the active entrypoint, the actual default or selected configuration, and the scope the
   current source really executes.
3. Trace the normal runtime path from input through orchestration, core decisions, state changes,
   external adapters, persistence, and output. Distinguish an import from a call and a static
   possibility from an exercised default path.
4. Recover the core method as 4–6 responsibility-owned stages. Use algorithm responsibilities rather
   than arbitrary directory boundaries.
5. Identify the few data objects and long-lived states needed to explain those stages. Separate
   request/frame-local observations, persistent entities, and goal/request-conditioned hypotheses or
   results.
6. Map the whole repository by lifecycle: active runtime, offline evaluation, tests, tooling,
   generated outputs, optional paths, and legacy/archive material.
7. Trace decision-bearing configuration values from declaration and overrides to their final
   consumers. Inspect external decision paths from request construction through response parsing and
   state effect.
8. Draft the document in the required reading order below. Deduplicate facts before writing.
9. Re-read every cited source location, update the managed region in place, and perform lightweight
   validation. Do not launch expensive builds, models, simulations, benchmarks, or services unless
   the user explicitly requests them.

## Evidence rules

- Ground material claims in current source. In the document, use repository-relative source links
  such as `[runtime/run.py:42](evitopomap/runtime/run.py#L42)` so the file remains portable.
- Cite a compact group of related facts once at its natural source location. Do not attach a new link
  to every sentence.
- Mark `Evidence`, `Inference`, or `Unknown` only where the distinction matters. Never present an import,
  filename, comment, or plausible design as observed runtime behavior.
- Separate where a value is declared, overridden, resolved, and consumed. Do not infer a
  configuration's role from its filename. For example, a file containing `pilot` may still be the
  current default or main experiment configuration if the entrypoint and its coverage establish that.
- Follow the active/default path first. Put inactive variants and optional branches in the reference
  section only when they help explain the active system.
- For an external model or service, establish the call site, decision-bearing input, parser, state
  effect, and failure policy. Do not paste a full prompt or payload unless the user asks or exact text
  is essential to explain a decision.
- If required evidence is absent, state the smallest remaining unknown and what was inspected.

## Required document structure

Use these six sections, in this order. Translate the canonical English headings below into the user's
language when necessary. Omit empty optional subsections rather than filling them with “Not applicable”.

### 1. 30-Second Project Overview

Keep this to one short paragraph plus at most four bullets:

- problem and input;
- central method and persistent state;
- output or observable result;
- active entrypoint and effective configuration.

State important scope exclusions in one sentence. Do not begin with a directory list or implementation
history.

### 2. Core Algorithm Overview

This is the main figure and the first detailed view. Draw one top-to-bottom, paper-style ASCII block
diagram inside a fenced `text` block. Replace all example names with source-backed project facts:

```text
+-----------------------------+          +-----------------------------+
| Goal / Task Input           |          | Observation / Data Input    |
+--------------+--------------+          +--------------+--------------+
               |                                        |
               v                                        v
+-----------------------------+          +-----------------------------+
| (1) Goal Interpretation     |          | (2) Perceptual Grounding    |
+--------------+--------------+          +--------------+--------------+
               |                                        |
               +--------------------+-------------------+
                                    |
                                    v
+---------------------------------------------------------------------------+
| (3) Persistent Core Memory                                                |
|  +-------------------------------+     +--------------------------------+  |
|  | Environment / World State     |     | Hypothesis / Evidence State    |  |
|  +-------------------------------+     +--------------------------------+  |
+------------------------------------+--------------------------------------+
                                     |
                                     v
+---------------------------------------------------------------------------+
| (4) State Update / Evidence Fusion                                        |
+------------------------------------+--------------------------------------+
                                     |
                                     v
+---------------------------------------------------------------------------+
| (5) Query / Decision Policy                                               |
+------------------------------------+--------------------------------------+
                                     |
                                     v
+---------------------------------------------------------------------------+
| (6) Action / Output / Termination                                         |
+------------------------------------+--------------------------------------+
                                     |
                                     v
                         +---------------------------+
                         | Environment / Next Input  |
                         +---------------------------+
```

Diagram rules:

- Use plain ASCII borders (`+`, `-`, `|`) and arrows. Do not use Mermaid, SVG, or generated
  images unless the user explicitly requests them.
- Show inputs, 4–6 algorithm stages, persistent state, output, and the main feedback loop.
- Give each large box one responsibility and at most three short lines.
- Nested boxes are appropriate for two or more cooperating persistent states.
- Keep CLI parsing, GPU workers, logging, tests, report generation, and directory names out of this
  algorithm figure.
- Put VLMs or other helpers inside their owning stage or on one secondary branch only when they
  materially affect the algorithm.
- Use `(1)–(6)` for algorithm stages. Do not reuse engineering component labels here.

After the figure, add one short paragraph explaining its central idea and feedback loop. Do not
restate every box in prose.

### 3. Understand Core Modules Along the Data Flow

Follow the algorithm-stage order. For each meaningful stage, use a compact subsection:

```markdown
#### (N) Human-Readable Responsibility (`CodeSymbol`)

- Role: one sentence
- Data Flow: Input -> state change / decision -> Output
- Key Rules: only decision-bearing formula, gate, or failure behavior; zero to two bullets
- Source Entry Points: one to three owner/call-site links
```

Define a shared data object once at its first important boundary and refer back to it later. Explain
field semantics only for fields that cross a boundary, change lifecycle, or control a decision. Avoid
bare dataclass inventories, exhaustive helper lists, and one subsection per source file.

### 4. Key Data and State Lifecycles

Use one compact table or short flow to show:

- temporary observation/request data;
- cross-step or persistent entities;
- goal/request-conditioned hypotheses, candidates, or results;
- the events that create, update, confirm/refute, consume, reset, persist, or restore them.

Include exact formulas or gates only when they change the method's behavior. Explain ownership and
lifetime, not every field already mentioned in Section 3.

### 5. Project Code Map

This section connects the method to the software project. Keep engineering labels `[A]–[F]`
separate from algorithm stages `(1)–(6)`.

#### 5.1 Overall Project Component Diagram

Draw one small secondary ASCII view with no more than 6–7 subsystem boxes:

```text
+------------------+     +----------------------+     +------------------+
| [A] Entry/Config | --> | [B] App/Experiment   | --> | [C] Runtime      |
+------------------+     +----------------------+     +---------+--------+
                                                               |
                              +--------------------------------+----------------+
                              |                                |                |
                              v                                v                v
                    +------------------+             +----------------+  +------------------+
                    | [D] Core Method  | <---------- | [E] Adapters   |  | [F] State/Output |
                    +------------------+             +----------------+  +------------------+
```

Adapt the composition to the repository. Add an offline consumer only if it is important. This
figure shows ownership and assembly, not internal algorithms, worker mechanics, or every package.

#### 5.2 Project Directory Tree

Provide an annotated, selective tree: relevant top-level roots, primary source subtrees, and a few
owner or entry files. Mark lifecycle such as `[active]`, `[offline]`, `[tests]`, `[tooling]`,
`[generated]`, and `[legacy]`. Usually stop at two or three levels and collapse generated data,
caches, weights, and results to one line.

#### 5.3 Verified Runtime Call Skeleton

Show the verified default call direction from executable entrypoint to configuration, orchestration,
core method, adapters, persistence, and outputs. Name decisive modules or symbols. Mark optional
branches and distinguish `imports` from `calls` only where ambiguity would otherwise mislead.
This must be a call/dependency view, not a second directory tree.

#### 5.4 Concept-to-Source Crosswalk

Use one compact crosswalk table to map algorithm stages and engineering components to their primary
code owners and immediate caller/consumer. Do not add a separate responsibility table containing the
same facts.

### 6. Reference Appendix

Include only applicable subsections:

- **Effective Configuration** — default/selected config, override precedence, decision-bearing values,
  consumers;
- **External Integrations** — model/service request, response, state effect, and failure policy;
- **Persistence and Artifacts** — durable state and important outputs with their consumers;
- **Offline, Optional, and Historical Paths** — only distinctions needed to avoid following the wrong
  implementation;
- **Suggested Reading Order** — at most 5–8 source anchors for a new maintainer;
- **Verification Notes** — inspected sources, lightweight checks run or skipped, evidence limits, and
  unknowns.

Operational details such as GPU allocation, concurrency, manifests, full prompts, exhaustive output
schemas, and offline metric definitions belong here, and only when relevant to the user's scope.

## Presentation constraints

- Write in the user's language. Pair human-readable labels with code identifiers only where it helps
  source navigation.
- Target a 6–10 minute first read. Prefer roughly 1,000–1,800 words of prose, scaled for the target
  language and excluding diagrams, trees, and source links; expand only when the project genuinely
  requires it.
- Lead with the algorithm, then reveal implementation detail. The project component diagram is
  secondary and must remain smaller and simpler than the core algorithm figure.
- Explain each fact once in its natural section. Use a short backward reference instead of repeating
  the same call path, field tree, rule, or configuration mapping.
- Prefer prose for one fact, bullets for a short sequence, and tables only for repeated mappings.
  Avoid wide tables and paragraph-sized cells.
- Keep diagrams top-to-bottom when possible and visually aligned in a monospace block. Avoid crossing
  arrows, decorative borders, and boxes that contain file paths.
- Do not dump the repository, enumerate all public symbols, reproduce full prompts, or narrate every
  helper merely to appear complete.
- Keep source anchors close to the claims they support, but let the narrative remain readable without
  opening every link.
- In the final chat response, give only the outcome, the architecture document link, and concise
  validation evidence. Do not paste the complete document again.

## Completion check

Before finishing, confirm that:

- one maintained Markdown file exists at the selected path and no duplicate version was created;
- the 30-second summary names the real active entrypoint and effective configuration;
- the first detailed figure is a bordered ASCII core-algorithm diagram with inputs, state, decisions,
  output, and feedback;
- the project component view is smaller and distinct from the algorithm view;
- the selective directory tree and verified runtime call skeleton are both present and are not
  duplicates of each other;
- algorithm stages and engineering components map to real source owners;
- important data lifetimes, rules, external decisions, persistence, and unknowns are traceable;
- material claims have current source evidence;
- repeated explanations and stale generated text were removed while manual additions were preserved;
- no product code, configuration, data, or expensive runtime was changed or launched.
