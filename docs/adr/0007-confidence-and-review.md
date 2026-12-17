# Confidence score and review policy

Status: proposed
Date: 2026-12-17

## Context

The system has to flag the values it is unsure of instead of guessing. The confidence that models
report about themselves, and their token log-probabilities, are poorly calibrated, and not every
provider returns log-probabilities. We need a score where 0.99 means that about 99 of 100 values
with that score are right, and we need to have measured it.

## Decision

The score is computed for each candidate value of each field (ADR-0005), from these features:

- whether the two readers agree;
- grounding: how much of the value appears in the cited OCR words, and the OCR confidence of those
  words;
- the result of each check the field takes part in: pass, fail or not applicable;
- whether the zoomed re-read agrees;
- the field type, whether the value is `null`, and the mean OCR confidence on the page.

No feature may use a label. The features are what the pipeline sees at run time and nothing else.

The model is a logistic regression fit on the calibration split (ADR-0004), followed by isotonic
calibration on a held-out part of that split. The fitted coefficients and the calibration table are
stored as a small JSON file, so scoring in Lambda is a dot product and a lookup with no ML library.
Gradient boosting replaces it only if it raises dev coverage at the target precision by three
points or more.

Review policy:

- The threshold is the lowest score at which auto-accepted fields on the dev split are at least 99%
  correct. The 99% target is a configuration value.
- A field is accepted when its score clears the threshold. A document passes straight through when
  every field is accepted and no arithmetic check fails. Anything else goes to review with the
  flagged fields highlighted.
- Each flag carries its reasons in plain words, such as "the two readers disagree" or "net plus tax
  does not equal the total".

The same threshold search runs on Textract's own confidence scores on dev, so the comparison in
ADR-0004 asks one question of both systems: at 99% precision, how many fields and documents go
through without a person?

Reporting on the test split:

- The threshold is frozen before the test run and is not changed after it.
- At that threshold, the test run reports the share of auto-accepted fields that are correct, with
  a 95% bootstrap interval, the share of fields auto-accepted, the same two figures for each field,
  the share of documents that pass straight through, and how many of those contain at least one
  wrong value.
- The dev figure is shown beside each test figure, so any drop from tuning to test is visible.
- Textract is reported the same way at its own dev threshold.
- The README publishes the measured test figure. The 99% target is never quoted as a result.

## Consequences

The business reading is direct: the share of invoices nobody needs to check, and how often an
auto-accepted value is still wrong. A reviewer can read every coefficient.

Logistic regression cannot learn interactions between features unless we add them by hand. The
gradient boosting comparison measures whether that matters.

Revisit if auto-accepted precision on the test split falls below 98%, which would mean the
calibration does not carry over from dev to test.
