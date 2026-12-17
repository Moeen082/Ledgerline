# Evaluation: data, metrics and baselines

Status: proposed
Date: 2026-12-17

## Context

The repository makes three claims: the system is more accurate than a common baseline, it flags
the values it is unsure of, and its cost and speed per document are known. Each claim needs data
the system never trained or tuned on, a fixed baseline, and one command that reproduces the
numbers.

DocILE has 5,180 labelled training documents, 500 validation documents and 1,000 test documents.
The test labels are hidden, and test predictions can only be scored by submitting them to the
Robust Reading Competition site. The validation and test sets include layouts that do not appear in
training. The code is MIT licensed. The data is downloaded with a personal token from
docile.rossum.ai and is not redistributed here.

## Decision

Splits:

- Test: the 500 DocILE validation documents. They are used for scoring only, after every choice is
  frozen.
- Dev: 300 DocILE training documents, sampled by layout cluster so that some of their layouts
  appear nowhere else in our training pool, as with the test set. All tuning happens here: prompts,
  model selection, checks and thresholds.
- Calibration: 1,000 further training documents, used only to fit the confidence model
  (ADR-0007).

The document IDs of each split are committed under `eval/splits/` with the seed that produced them.
That path is protected. A submission to DocILE's hidden test set can be added later for outside
comparison.

Metrics, over the 14 fields of ADR-0003:

- Field F1 after normalization. Dates, amounts, IDs, currency codes and IBANs must match exactly.
  Names and addresses are compared after normalizing case, whitespace and punctuation. A correctly
  predicted absence counts as correct.
- Auto-accept results on the test split, at the threshold frozen on dev (ADR-0007): the precision
  and coverage of auto-accepted fields, the share of documents that pass with no field flagged, and
  the error rate among those documents.
- DocILE's official localization metric, from its own evaluator, so the results compare with
  published work.
- Cost per document in USD (provider-reported model usage plus Lambda compute at list price), and
  time per document as defined in ADR-0012.
- 95% confidence intervals by bootstrap over documents. Comparisons with the baseline are paired on
  the same documents.

Baselines:

1. Amazon Textract AnalyzeExpense, the off-the-shelf invoice reader most businesses on AWS would
   try first, at a list price of $0.01 per page. Its fields are mapped to ours in a committed table
   and scored on the 13 fields it supports. Textract returns its own confidence scores, so the same
   threshold search runs on them, and coverage at the target precision can be compared like for
   like.
2. A single reader making a single pass with no checks: the primary model from ADR-0006, alone. It
   shows what the verification steps add.

"Beats the baseline" is fixed before the test run: higher field F1 than Textract with the 95%
interval of the paired difference above zero, and more coverage at the target precision. If the
test run misses this, the README reports the miss.

`./dev eval --split <name>` does the whole run: it downloads DocILE with `DOCILE_TOKEN`, runs both
baselines and the pipeline, scores them and writes `eval/runs/<date>-<config hash>/` containing
the metrics, the configuration and a per-field right-or-wrong record with no document text. Raw
model and Textract responses are cached under `eval/cache/` (gitignored), keyed by document hash
and configuration hash, so a rerun with a warm cache is free and gives the same accuracy and cost
numbers. Timing comes from cold runs only (ADR-0012). A cold run
of the test split is estimated at under $10 of Textract credits and a few dollars of OpenRouter
usage.

## Consequences

Every number in the README traces to a committed run. Tuning on the test split is ruled out in
AGENTS.md and is visible in git history if it happens.

The test set is 500 documents, so a difference of a point or two may not be significant. The
intervals show that.

Revisit if DocILE's terms change, or if dev and test scores drift apart enough to suggest the dev
split does not match the test layouts.
