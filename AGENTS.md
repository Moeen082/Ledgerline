# AGENTS.md

Ledgerline turns invoices into structured fields with a box and a calibrated confidence for every
value, and sends uncertain values to review. It is a public portfolio project. Senior engineers
read the architecture, code and evaluation, and business owners use the live demo and the README.
Phase 1 covers invoices only. Bank statements are a later phase with their own ADR, so do not add
code for them now. Design decisions are ADR-0003 to ADR-0011 in `docs/adr/`.

## Commands

- `./dev setup` once after cloning; `./dev check` before calling any change done. It prints one
  PASS/FAIL line per check with the failure tail and a log path in `.dev/logs/`.
- `./dev fix` applies formatters and safe autofixes. `./dev test <args>` runs tests verbosely;
  there is no test suite yet.
- `./dev status` shows the branch, uncommitted files and each active plan's next action.
## Layout

- `docs/adr/`: decisions. ADRs marked `proposed` are not yet approved, so do not build on them.
- `docs/plans/`: multi-session work. The active build plan says what comes next.
- Created with the first code (ADR-0002): `src/ledgerline/` pipeline and document types, `eval/`
  splits, scoring and committed runs, `infra/` Terraform, `web/` static demo page.

## Rules

1. A change is done when `./dev check` passes and you have shown its output. Behaviour changes come
   with tests; a bug fix starts with a test that fails without it.
2. Authority: source and tests for facts, accepted ADRs in `docs/adr/` for decisions, plans for
   intent. Superseded ADRs and finished plans are history, never instructions.
3. Record a decision that is costly to reverse or that a reader would question: `./dev adr "<title>"`.
4. Work that spans sessions or has several milestones gets a plan (`./dev plan "<title>"`, rules in
   `docs/plans/README.md`). Keep its Progress and Next Action true; on resume, read it first.
5. Add a dependency only when it removes real code or risk, and commit the lockfile with it.
6. No secrets in the repository. `.env` is ignored and unreadable to agents; name required
   variables in `.env.example`.
7. Do not rewrite published history (force-push, `reset --hard`, `git clean`); these are denied.
8. When a check is wrong, fix the check in the same change and say so; never skip or weaken it quietly.
9. Read-only inputs: `data/**`, `eval/splits/**`. Agent edits are denied; write derived data elsewhere.
10. The test split (DocILE val, 500 documents) is for final scoring only. Tune prompts, model choices, checks and thresholds on the dev split; read the test split only through `./dev eval --split test`, and never change a frozen split file (ADR-0004).
11. A published accuracy, cost or speed number must come from a committed eval run that `./dev eval` reproduces. Do not quote numbers from ad-hoc runs.
12. Every AWS resource has an ADR that justifies it. Adding one without an ADR, or adding a NAT gateway or interface endpoint without a cost note, fails review (ADR-0009).

## Conventions

- Commits follow Conventional Commits (`feat:`, `fix:`, `docs:`, `refactor:`, `test:`, `chore:`).
- Keep this file under 150 lines (`./dev check` enforces it). Put detail in `docs/` and link it here.
