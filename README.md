# zskills

Reusable Codex skills.

## Skills

- [`clean-code`](skills/clean-code/): Apply readable, low-redundancy development practices while
  keeping project workspaces tidy.

## Install

Copy a skill into the Codex user skill directory:

```bash
cp -R skills/clean-code "${CODEX_HOME:-$HOME/.codex}/skills/"
```

Then invoke it in a prompt:

```text
$clean-code Implement this change with clear ownership and minimal unnecessary abstraction.
```
