---
name: simplify-code
description: Keep new and modified code consistent with the project's existing architecture, naming, data conventions, and workflows. Use for implementation, bug fixes, new source files, refactoring, and simplification. Reuse existing code, preserve behavior outside the requested change, and avoid unnecessary temporary files or documents. Not for prose-only edits.
---

# Simplify Code

Make new code a natural continuation of the existing project. Project consistency, correct behavior, and comprehension take priority over personal preferences, generic design patterns, or fewer lines. Apply these rules before coding, when creating files, and during refinement.

## Before Coding: Establish Project Conventions

1. Read applicable `AGENTS.md` files and existing development guidance. Inspect current changes and distinguish user-owned edits from this task. Keep project-specific rules in their existing locations; reference them rather than creating another standard.
2. Trace the relevant flow from the main entrypoint through shared modules and representative implementations of similar features. Nearby files alone do not establish project conventions. Avoid an unfocused scan of the entire repository.
3. Identify the existing owner of the responsibility and the conventions for naming, imports, configuration, errors, logs, directories, and tests. Naming includes casing, prefixes, suffixes, and abbreviations. In mixed-style projects, follow explicit guidance and the established conventions of the owning layer. Do not promote an isolated legacy example or a personal preference into a new convention.
4. Reuse existing names, types, units, array shapes, index bases, defaults, and state meanings for the same concepts across files. Do not introduce another vocabulary, field alias, or conversion convention in a new file.
5. Search existing modules, functions, types, and entrypoints before implementing. Identify what can be reused or extended and where the change belongs. Support a necessary deviation with code evidence and the smallest suitable adjustment; being more modern or cleaner is not enough.

## Implementation: Reuse the Architecture and Workflow

- Extend the existing owning module, call established functions, and join the current execution flow first. Consider the standard library, installed dependencies, or a small direct implementation only when existing code cannot meet the actual requirement.
- Apply the same conventions to new files: layers, dependency direction, configuration sources, input/output contracts, naming, and test organization. Do not build a parallel framework, dispatcher, configuration system, test framework, or processing flow for one feature.
- Reuse existing implementations in the way the project already uses them. Do not copy their logic into another implementation or add wrappers that only rename, forward, or hide an established interface.
- Reuse code at the correct responsibility boundary. Do not couple unrelated modules or merge distinct workflows solely because they look similar. When nothing suitable exists, add the necessary code using the project's established patterns.
- Change only behavior required by the task. Preserve all other functionality, interfaces, outputs, defaults, numerical semantics, error handling, and necessary lifecycle ordering. For a bug fix, identify the behavior to correct and verify other affected callers.
- Do not rename the entire codebase for consistency or replace its architecture or entrypoints to satisfy generic design principles. Architecture and public-contract changes must be within the user's authorized scope; otherwise explain the need and clarify the scope.
- Give each fact one owner. Configuration, parsing, state, and business decisions should retain a canonical owner and representation, not independently editable copies. When one semantic change repeatedly requires edits across entrypoints, investigate duplicated ownership without assuming those entrypoints should be merged.
- Trace callers and sibling paths when fixing a bug. Repair the root cause at the shared owner whose contract covers it rather than adding a patch at every call site or forcing unrelated callers through the change.
- Use fallbacks for evidenced external inputs, dependencies, legacy data, or environment differences, with a clear trigger and verification for each branch. Expose diagnosable errors for invalid internal states instead of swallowing exceptions, silently defaulting, or stacking alternate paths.
- Shape parameters, configuration, commands, and public interfaces around actual usage. Preserve existing configuration ownership and precedence. Do not mechanically expose internal object structures, add speculative options, or let multiple settings express and override the same decision.
- Keep small programs as readable sequential flows using the existing execution method. Do not add classes, dispatchers, wrapper scripts, or test frameworks for simple work. Continue using an established framework as designed rather than introducing a parallel entrypoint in the name of directness.

## Refinement: Keep the Main Flow Readable

- Reduce redundancy and unnecessary nesting within the task's changes. Keep names, branches, and data flow explicit. Local variables should follow project conventions; public names and established names for the same concepts should remain stable.
- Retain functions and modules that express real responsibilities, boundaries, lifecycle steps, or reused operations. Do not optimize for the fewest lines, collapse independent concerns into one function, or add abstractions without an actual use.
- Refine touched code by default. If reuse requires changing shared code, inspect its callers and verify the impact without expanding into unrelated cleanup.
- Before replacing an entrypoint, verify complete coverage of functionality, validation, outputs, exit behavior, error propagation, and resource lifecycle. Migrate or remove the old entrypoint only within the authorized scope, and check related callers, tests, and documentation references. Apparent duplication alone does not justify deletion.

## Minimize Artifacts

- Unless explicitly requested by the user, do not generate unnecessary temporary files, documents, plans, logs, reports, diagnostic scripts, or duplicate versions. Keep analysis, planning, review conclusions, and verification explanations in the conversation by default.
- Add files only when they directly serve requested functionality, deliverables, or a tool that genuinely requires file input or output. Do not create files merely to satisfy a generic workflow or repeat explanations already in the conversation. Do not turn a one-off check into a permanent script.
- When writing files is necessary, reuse existing output, log, or temporary locations and retain the minimum needed artifacts. Keep scratch outputs out of the repository root and source directories. Place necessary product code and meaningful tests in the project's established directories.
- Before finishing, remove disposable artifacts created by this task and retain requested deliverables and necessary results. Do not delete, restore, move, or hide user-owned changes or files of uncertain origin.

## Verify and Deliver

1. Reuse the project's tests and execution commands. Before a refactor that may change behavior, establish the original behavior and existing regression coverage. Add the narrowest meaningful verification when coverage is missing. Check normal, boundary, and error paths in proportion to the change without building another test system.
2. Review the actual diff and affected callers. Confirm that new files join the existing workflow and reuse established names and data representations. Check for duplicate parsing or state, another entrypoint, or a framework created solely for the feature.
3. Briefly explain the reference implementations, reused code, integration of necessary new files, verification results, and real limitations in the conversation. Save a separate explanatory document only when the user explicitly requests that deliverable.
4. Stop once the requested outcome is verified. Do not keep refactoring merely to consolidate more code or reduce line count.

Acceptance criterion: Someone familiar with the old code can understand the new code without learning another architecture, workflow, or naming system. Both behavior verification and project-consistency review require evidence; this skill does not replace them.

Source inspiration: [Brian Lovin's simplify](https://github.com/brianlovin/agent-config/blob/30d44c17f48856b585774149082eeb495356dc0f/skills/simplify/SKILL.md).
