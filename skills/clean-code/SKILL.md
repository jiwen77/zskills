---
name: clean-code
description: Apply clean-code discipline for human readability, clear ownership, minimal meaningful abstraction, disciplined fallbacks, and a tidy workspace. Use throughout implementation, debugging, review, refactoring, simplification, boundary design, dependency choices, and public config, CLI, schema, or API changes. Trigger proactively whenever adjacent configs, CLIs, runners, scripts, parsers, tests, or entrypoints may express the same capability, a new path may supersede an old one, or one semantic change requires parallel maintenance. Also use when the user asks why things are separate, whether they are duplicated, or whether an older path is still useful, even without requesting cleanup. Detect duplicate decisions, silent overrides, change amplification, obsolete compatibility, one-off diagnostics leaking into core runtime, internal-model leakage, over-engineering, and workspace clutter before adding more code.
---

# Clean Code

Apply these rules throughout development, not only during after-the-fact cleanup. Produce code that
looks intentionally maintained by a human: one clear owner for each responsibility, the smallest
useful public surface, and no speculative layers. Optimize for comprehension and maintainability
rather than raw line count.

## Develop Cleanly from the Start

1. Read the repository guidance and the smallest set of nearby files that establishes ownership,
   existing patterns, public contracts, and verification commands.
2. Inspect version-control status before editing. Separate current-task changes from pre-existing
   changes, generated state, and user-owned artifacts.
3. State the intended behavior, ownership boundary, and success criteria. For a refactor, also state
   what behavior must remain stable and what concrete maintenance problem is being addressed. Do not
   start a broad cleanup without an observed problem.
4. Classify the change before editing. Implement small, local, low-risk, reversible improvements
   directly. Before a refactor that materially changes the overall architecture, ownership
   boundaries, or a public config, API, or data contract, explain why it is needed, list the code
   paths and contracts it will affect, describe migration and validation consequences, and wait for
   explicit user confirmation unless that specific structural change was already authorized. Do not
   expand a small cleanup into a structural rewrite without this discussion.
5. Use existing regression coverage when behavior must remain stable. Add a focused behavior test
   first when coverage is missing and the behavior is locally testable. Do not create plan documents
   or test scaffolding for a trivial, obvious edit.
6. Implement the simplest design that fits the current requirement and the repository's existing
   architecture. Do not pre-build alternate paths for hypothetical future needs.

## Choose the Lowest-Cost Solution That Fits

After understanding the requirement and tracing the affected flow, stop at the first option that
satisfies the required behavior, existing contracts, and maintainability needs:

1. Skip work that is speculative rather than required now.
2. Reuse the existing owner, helper, type, or established pattern.
3. Use the language standard library.
4. Use a native platform, framework, database, or infrastructure capability.
5. Reuse an already-installed dependency.
6. Write the smallest direct implementation that preserves clear responsibilities.
7. Add a dependency or abstraction only when the earlier options fail and its benefit justifies its
   ownership cost.

- Use this ladder after understanding the real flow, never instead of tracing it.
- Prefer boring, explicit code over clever compression.
- Do not simplify away trust-boundary validation, data-loss prevention, security controls,
  accessibility, or explicitly requested behavior.

## Make the Main Path Readable

- Prefer explicit names, shallow control flow, and one source of truth for parsing, state, and
  decisions.
- Give one fact one canonical representation and polarity across adjacent public boundaries. Do not
  expose or persist positive and negated aliases such as blocked/traversable when one is mechanically
  derived from the other. Normalize once at the owning boundary; keep an inverse or transformed form
  local and short-lived only when an operation needs it, and name it for the actual processing stage.
- Reuse the repository's existing types, utilities, configuration flow, and ownership boundaries
  before adding a new layer.
- For bugs, trace callers and sibling paths before editing. Fix the invariant at the lowest shared
  owner whose contract contains it; do not duplicate symptom guards or force unrelated callers
  through a shared change.
- Keep additional code when it expresses a real boundary, lifecycle step, invariant, side effect,
  or reusable policy. Code volume is not itself a defect.
- Remove pass-through wrappers, unused parameters or classes, duplicate parsing or state ownership,
  speculative abstractions, obsolete compatibility paths, and helpers that merely rename a
  straightforward call.
- Keep a helper when it isolates a meaningful external boundary, side effect, required lifecycle
  ordering, coherent policy, or genuinely reused operation. Single use alone neither justifies nor
  condemns a helper.
- Consolidate only when doing so removes real duplication or establishes one owner. Do not merge
  unrelated responsibilities merely to reduce functions, files, or lines.
- When a new path supersedes an old path, delete the obsolete path after verifying behavior. Do not
  retain it behind a switch for hypothetical future use.
- When deliberately accepting a bounded simple approach, document its ceiling and concrete upgrade
  trigger near the code if the tradeoff is not obvious. Do not add speculative configuration merely
  to avoid a hypothetical ceiling.

## Keep Small Programs Direct

- Optimize for the simplest flow a human can read and run, not the fewest lines or the most
  framework-conventional structure. Do not merge independent behaviors or hide linear work behind
  classes and helpers merely to remove small local repetition.
- For a small smoke check or research probe, prefer one directly executable sequential script with
  plain assertions. Add test classes, fixtures, parametrization, custom runners, or selection layers
  only when isolation, repeated setup, CI discovery, or suite scale makes them clearer.
- Give small first-party programs one short command from the repository root, normally
  `python path/to/script.py`. Avoid requiring users to remember `PYTHONPATH` prefixes, discovery
  syntax, wrapper commands, or long option lists; do not add a wrapper solely to hide a poorly owned
  entrypoint.
- Add CLI parameters only for real repeated runtime variation. Keep fixed checks argument-free, and
  fix shared import or environment setup once when several commands would otherwise repeat it.

## Detect Redundant Ownership Early

Treat similar neighboring configs, CLIs, runners, scripts, parsers, tests, or public entrypoints as a
cleanup signal even when the user has not explicitly requested a refactor. Similarity starts an
audit; it does not prove that the paths should be merged.

1. Trace each candidate only far enough to identify its core owner, inputs, outputs, exit behavior,
   side effects, lifecycle, artifacts, and genuinely unique capabilities. Use a compact capability
   map instead of inferring responsibility from file names or wrappers.
2. Use change amplification as evidence of duplicated ownership. If one semantic decision requires
   parallel edits across multiple entrypoints, parsers, dispatchers, docs, IDE tasks, or tests, find
   whether those surfaces are expressing one contract more than once.
3. When one path covers every durable capability of another, including a general or batch path
   configured for one item, prefer one canonical entrypoint and retire the narrower path. Before
   concluding that coverage is complete, compare validation, outputs, exit codes, error propagation,
   session or resource continuity, concurrency, artifacts, and operational ergonomics.
4. Classify the narrower path's remaining behavior before migrating or deleting it:
   - Migrate a real durable workflow or external contract that the canonical path does not yet
     express.
   - Remove a CLI flag or runtime override when an existing config or preset already owns the same
     decision.
   - Keep a one-off probe or diagnostic at a boundary command or focused test; do not thread it
     through the core runtime or hot loop.
   - Delete obsolete behavior rather than preserving it behind a speculative compatibility branch.
5. Treat compatibility as an evidence question. Remove internal compatibility kept only for a
   hypothetical caller. When external callers, documented commands, CI, or durable artifacts prove a
   contract exists, lock its behavior with a focused test and migrate or retire it deliberately.
6. Move behavior-level tests to the canonical owner. Delete tests that only preserve the old
   wrapper, duplicated parser, or obsolete entrypoint structure.
7. Complete a removal across code, tests, docs, README examples, IDE tasks, CI, repository guidance,
   related skills, and copied or generated guidance caches when applicable. Finish with a whole-repo
   reference search rather than assuming that deleting the implementation removed the workflow.
8. Retain separate entrypoints when the audit finds a real, repeated, non-overlapping workflow or a
   meaningfully different public contract. Apply the structural-change confirmation rule before a
   broad retirement; do not turn a local cleanup into an unapproved architecture rewrite.

## Control Public Surfaces and Fallbacks

- Treat configuration files, CLI shapes, schemas, public APIs, and user-visible structures as
  interfaces designed for humans. Organize them around the user's concepts and workflow; do not
  mirror internal dataclasses, module boundaries, or runtime object graphs one-to-one.
- An internal type does not by itself justify a public section or field group. Keep a separate public
  group only when users need to understand, configure, or version that concept independently.
  Otherwise keep the public surface cohesive and translate it into internal structures at one owned
  parsing or adapter boundary.
- Proactively audit a public surface whenever reviewing or changing it, even when the user points to
  only one field. Trace each setting from input through precedence and overrides to its consumer.
  Flag cases where users can express the same decision in multiple places, one value silently
  overwrites or makes another irrelevant, a group exists only to mirror an internal type, or a name
  and placement would be difficult to predict without reading the implementation.
- Treat a public structure as suspect when moving or renaming an internal dataclass would force an
  otherwise unnecessary user-facing schema change, or when the grouped fields do not form an
  independently meaningful user concept. Report the issue and its smallest coherent repair; apply
  the structural-change confirmation rule above before any broad refactor.
- Add a config field, CLI option, class, report column, script, or extension point only for a real
  repeated axis, external integration boundary, or durable artifact contract.
- Do not add knobs, alternate modes, parser ladders, wrappers, or hooks because they might be useful
  later. Prefer one clear implementation plus tests.
- Allow recovery fallbacks at factual boundaries such as user input, external IO, legacy data,
  optional dependencies, or observed backend variability.
- For internal states that should be impossible, use explicit validation, one factual error path,
  and a regression test. Do not build silent best-effort fallback piles.
- Give every fallback one named owner and one testable trigger. Consolidate competing recovery paths
  that handle the same condition.

## Keep the Workspace Clean

- Keep repository roots, source directories, and config directories free of ad hoc outputs.
- Put disposable diagnostics, scratch data, status files, and agent-control state in a task-specific
  system temporary directory such as `/tmp/<project>-<scope>/`.
- Put outputs that must remain inspectable only in the repository's existing ignored output, log, or
  temporary roots, grouped under a clearly named task or run directory.
- Do not add one-off cleanup, diagnosis, or reporting scripts. Use direct inspection, existing tools,
  short shell commands, or temporary files outside the repository.
- Keep a permanent script only when it supports a repeated workflow, has a stable contract, belongs
  to a clear directory owner, and is documented or tested as appropriate.
- Before finishing, remove disposable artifacts created by the current task. Never delete, restore,
  move, or hide pre-existing or ambiguous files merely to make the workspace look clean.

## Verify and Stop

1. Review the actual diff for behavior changes, duplicated ownership, unused surfaces, speculative
   branches, accidental generated files, and unrelated edits.
2. Run the smallest targeted test that proves the changed behavior, followed by repository lint,
   typecheck, build, or broader tests in proportion to the affected boundary.
3. Recheck version-control status and classify anything left behind. Remove only disposable state
   created by the current task.
4. Stop when the requested behavior is verified, the main ownership path is clear, and no known
   task-generated clutter remains. Do not continue refactoring solely because more consolidation is
   possible.

## Report Concisely

Report in the final response unless the user or repository requires a durable artifact. Keep the
summary concise and evidence-dense; expand only when risk or the user requires more detail.

Summarize:

- changed files and behavior;
- deleted or consolidated redundancy;
- helpers or boundaries deliberately retained and why;
- verification commands and results;
- skipped checks or remaining risks;
- temporary or generated artifacts retained, removed, or intentionally left untouched.
