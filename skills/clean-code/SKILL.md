---
name: clean-code
description: Apply clean-code discipline throughout software development for human readability, clear ownership, minimal meaningful abstraction, disciplined fallbacks, and a tidy workspace. Use when planning or implementing features, extending or debugging a project, refactoring or reviewing code, simplifying or de-slopping code, removing redundancy, evaluating helper or module boundaries, choosing the least complex implementation or dependency, reducing over-engineering, or preventing scripts, logs, outputs, and temporary artifacts from accumulating.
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
4. Use existing regression coverage when behavior must remain stable. Add a focused behavior test
   first when coverage is missing and the behavior is locally testable. Do not create plan documents
   or test scaffolding for a trivial, obvious edit.
5. Implement the simplest design that fits the current requirement and the repository's existing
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

## Control Public Surfaces and Fallbacks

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
