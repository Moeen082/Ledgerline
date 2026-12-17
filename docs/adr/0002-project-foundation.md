# Project foundation

Status: accepted
Date: 2026-12-17

## Context

Stated requirements: a public GitHub repository that shows an invoice extraction system to two
audiences. Senior engineers review the architecture, code and evaluation. Business owners want a
live demo and a plain summary of accuracy and cost per document. Accuracy is measured against a
baseline on a held-out test set and reproduced with one command. The system runs on AWS with
private networking, built from infrastructure as code with one command up and one down, on about
$50 of AWS credits. No application code is written until the design ADRs (0003 to 0011) are
approved.

Assumptions: one person operates the repository and the AWS account. Claude Code does most of the
work, and Codex or Gemini CLI may also work here, since both are installed. The pipeline is written
in Python because the OCR, PDF and evaluation libraries it needs are Python libraries.

## Decision

The repository starts with no language stack: `./dev check` runs only the docs check, which
validates AGENTS.md, the ADRs and plans. A pytest check with no tests would pass without checking
anything, so the Python stack waits for the first code. In that change `./dev` gains the bootstrap
Python preset (Python 3.12, uv, ruff, mypy in strict mode, pytest), and `terraform fmt -check`
and `terraform validate` for `infra/`.

Modules:

- CI is on. The repository is public on GitHub, and CI runs the same `./dev check` as the git hooks,
  with actions pinned to commit SHAs.
- Gemini settings are on, because Gemini CLI is installed. Codex reads AGENTS.md without help.
- Protected paths are `data/**` (the downloaded DocILE copy) and `eval/splits/**` (frozen split
  lists). Agents cannot edit either.
- `data/` and `eval/runs/` are hidden from search. `data/` and `eval/cache/` are also gitignored,
  because DocILE is not ours to redistribute.
- Extra rules in AGENTS.md cover test-split discipline, published numbers and the ADR required for
  every AWS resource. A linter cannot check any of them.
- Jobs are off. A full test run makes about 1,500 model calls in parallel and should finish well
  under 20 minutes. Add the module if a run goes over that.
- Bench is off. Cost and speed per document are measured by the evaluation (ADR-0004), not by a
  separate benchmark.

Planned layout, created with the first code: `src/ledgerline/` for the pipeline and document
types, `eval/` for splits, scoring, baselines and committed run results, `infra/` for Terraform,
and `web/` for the static demo page.

Terraform and the AWS CLI are not installed yet. The build starts by installing them.

## Consequences

Until the first code lands, `./dev check` only proves the documents are well formed. The first code
change has to wire the Python and Terraform checks into the project-commands block of `dev` and
the CI setup.

Revisit this ADR if a second operator joins, which would mean remote Terraform state and CI
deploys, or if a frontend build step becomes necessary. That would need a Node stack in `web/`.
