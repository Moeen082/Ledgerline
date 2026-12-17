# Build phase 1: invoices

Started 2026-12-17. Maintained according to `docs/plans/README.md`.

## Purpose

Build the invoice pipeline, its evaluation and the AWS demo described in ADR-0003 to ADR-0012.
Done means: a committed test-split run that answers the "beats the baseline" question of ADR-0004,
cost and speed per document in the README, the demo live at a public URL, and `./dev up` and
`./dev down` both working from a clean checkout.

Hard constraints: about $50 of AWS credits in total, no NAT gateway, and no tuning on the test split.

## Progress

- [x] (2026-12-17) Repository foundation and design ADRs written. ADR-0003 to ADR-0012 are proposed.
- [ ] Owner approves the ADRs and they are marked accepted.
- [ ] Python and Terraform checks wired into `./dev` and CI (ADR-0002).
- [ ] Network smoke test: a Lambda function in the dual-stack VPC reaches OpenRouter and SSM over
      IPv6 (ADR-0009), then is torn down.
- [ ] DocILE loader, frozen splits, scorer and Textract baseline, with baseline numbers on dev.
- [ ] Pipeline: render, OCR, two readers, grounding, checks, re-reads (ADR-0005).
- [ ] Model selection on dev, recorded in a follow-up ADR (ADR-0006).
- [ ] Confidence model and threshold fitted (ADR-0007).
- [ ] Test-split run committed, including the cold timing pass (ADR-0012); README accuracy,
      test-split auto-accept, cost and speed numbers filled in from it.
- [ ] Infrastructure, demo page and limits deployed (ADR-0008, ADR-0010, ADR-0011);
      `./dev speedtest` run against the live demo and its result added to the README.

## Decisions and Discoveries

- 2026-12-17: DocILE test labels are hidden behind a submission portal, so the DocILE validation
  set is our test split (ADR-0004).
- 2026-12-17: `openrouter.ai` and `ssm.us-east-1.api.aws` publish AAAA records, which is what makes
  the no-NAT network of ADR-0009 possible.

## Validation

Each milestone ends with `./dev check` passing. The network smoke test passes when the test function
logs a successful HTTPS response from both endpoints. Evaluation milestones end with a committed run
under `eval/runs/` that a warm-cache rerun reproduces exactly.

## Outcome

## Next Action

Wait for the owner's approval of ADR-0003 to ADR-0012. Apply any changes, mark the ADRs accepted,
then wire the Python and Terraform checks into `./dev`.
