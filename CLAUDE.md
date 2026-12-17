@AGENTS.md

## Claude Code

- `.claude/settings.json` denies reading `.env` and secrets, destructive git commands and edits to `data/**`, `eval/splits/**`.
  Its Stop hook runs `./dev check --fast` while the tree has uncommitted changes.
- The session starts with `./dev status`; rerun it only after state changes.
