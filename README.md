# zskills

Reusable Codex skills.

## Skills

- [`clean-code`](skills/clean-code/): Apply readable, low-redundancy development practices while
  keeping project workspaces tidy.
- [`herdr-wake`](skills/herdr-wake/): From an active Herdr pane, run long jobs and wake the target
  agent through Herdr's native prompt API when they finish.
- [`paper-skim`](skills/paper-skim/): Triage a paper's evidence and relevance, then decide
  whether it deserves a deeper read.
- [`paper-tutor`](skills/paper-tutor/): Teach prerequisites and guide a bilingual,
  paragraph-by-paragraph reading with one question per turn.
- [`project-harness`](skills/project-harness/): Bootstrap and maintain `AGENTS.md` and
  repo-local skills from verified repository evidence.
- [`pyzotero`](skills/pyzotero/): Search local Zotero first for paper sources, then fall back
  to primary web sources without blocking the task.
- [`read-project-architecture`](skills/read-project-architecture/): Trace a codebase's active
  architecture, interfaces, configuration, and data flow to exact source locations.
- [`tmux-wake`](skills/tmux-wake/): Run or retrofit long tmux jobs and wake the originating Codex
  pane when completion evidence is ready.

## Install

Copy a skill into the Codex user skill directory:

```bash
cp -R skills/clean-code "${CODEX_HOME:-$HOME/.codex}/skills/"
```

Then invoke it in a prompt:

```text
$clean-code Implement this change with clear ownership and minimal unnecessary abstraction.
```
