# Measuring speed per document

Status: proposed
Date: 2026-12-17

## Context

A business owner wants to know how long it takes from handing over an invoice to getting the
result. That time depends on the number of pages, how busy the model providers are, how many zoomed
re-reads a document needs, and whether the worker starts cold.

Two things make a naive number misleading. An evaluation run processes many documents in parallel,
which can queue requests at the providers and slow each one down. And a rerun from cached responses
(ADR-0004) returns almost instantly, so it reproduces accuracy and cost but says nothing about
speed.

## Decision

Time per document runs from the moment the upload is complete (the S3 event time) to the moment the
result is written. In evaluation the same span runs from the worker's entry point to its result, in
the same container image and code path as the deployed worker (ADR-0008).

The pipeline records how long each stage took: render, OCR, the two readers (which run in
parallel), checks, re-reads and scoring. The timings go into the run results and into each
document's log line.

Speed is measured twice:

1. In evaluation: a fixed random sample of 100 test documents, run cold with the cache turned off
   and two documents at a time, the same concurrency as the deployed worker (ADR-0010). The sample
   IDs are committed with the other splits. Textract AnalyzeExpense is timed on the same documents
   from the same machine for comparison.
2. On the live demo: `./dev speedtest` uploads 15 of the synthetic sample invoices one at a time
   through the public API and times each from the start of the upload to the result as seen by the
   client. The first upload after an idle period includes the cold start. Fifteen stays under the
   per-visitor daily quota.

Each result reports the median and 95th percentile per document and per page, with cold starts
reported apart from warm runs, and the median time of each stage. The README gives the typical
time (the median) and the slow case (95th percentile) for a one-page invoice, the added time per
extra page, and the live demo figure next to them. The run date and the providers used are
recorded with every timing, because provider speed changes from day to day.

No speed target is set. The 180-second worker timeout is the only hard limit, and any document that
hits it counts as a failure in the results.

## Consequences

Speed numbers are reproducible in method, not to the second: a cold rerun on another day will give
somewhat different times, and the README states the date they were measured. The cold timing pass
costs the same as running 100 documents, under $1 of model usage by the ADR-0006 estimate, and
takes about 15 to 20 minutes at two documents at a time.

The stage breakdown shows where time goes. If re-reads or one reader dominate, that is evidence for
the cascade option in ADR-0005.

Revisit if the median one-page time on the live demo exceeds one minute, or if live and evaluation
times differ by more than 50%, which would mean the evaluation does not reflect the deployed system.
