# Execution plans

A plan is the durable state of work that spans sessions or has several milestones. A fresh agent
with the working tree and the plan alone must be able to continue. Small, single-session changes
need no plan.

- Create one with `./dev plan "<title>"`; `./dev status` lists active plans and their Next Action.
- Update it at milestones, discoveries, decisions and when the next step changes, not after every
  command. Progress must reflect reality; the Next Action is the single next step.
- On resume or after compaction, read the plan, verify it against the tree, repair stale state, and
  continue. Never redo finished work only because it left the conversation.
- `./dev check` requires exactly one `## Next Action` and at most 32 KB per plan.
- When finished, fill Outcome and move the file to `docs/plans/done/` (hidden from default search by
  `.ignore`). Move large finished detail there early instead of growing the plan.
- A plan records intent; it never authorizes an action the operator has not asked for.
