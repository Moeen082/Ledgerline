# Models and provider

Status: proposed
Date: 2026-12-17

## Context

The pipeline needs two vision models from different families (ADR-0005). Two routes are available:
local models on an RTX 3060 (12 GB VRAM, 16 GB RAM), or hosted models through OpenRouter. The demo
runs on AWS, and the published numbers have to describe the system that is deployed.

## Decision

All model calls, in evaluation and in the deployed demo, go through OpenRouter.

- Reader A comes from Alibaba's Qwen vision-language family, which has open weights.
- Reader B comes from Google's Gemini Flash family.

Candidates, with OpenRouter list prices per million input and output tokens on 2026-12-17:

- `qwen/qwen3-vl-30b-a3b-instruct`: $0.15 / $0.60
- `qwen/qwen3-vl-235b-a22b-instruct`: $0.21 / $1.90
- `google/gemini-3.1-flash-lite`: $0.25 / $1.50
- `google/gemini-3-flash-preview`: $0.50 / $3.00

Selection happens on 100 dev documents. Within each family we take the cheapest model that comes
within one F1 point of the family's best, and the combined model cost must stay under $0.01 per
page, Textract's list price, so the system is never more expensive than the baseline. The chosen
model IDs and the dev numbers behind them go into a follow-up ADR.

Every request pins the provider (`provider.order` with `allow_fallbacks: false`) so that weights and
quantization do not change between runs, and sets `data_collection: "deny"` so that only providers
which neither store nor train on the data receive the request. Temperature is 0. Output uses
structured JSON where the provider supports it; elsewhere the reply is parsed and retried once on
failure.

Rough cost per page, to be replaced by measurements: about 2,000 input tokens (the image plus OCR
words) and 600 output tokens per reader, which comes to $0.002 to $0.006 per page for both readers
and the re-reads.

Not chosen:

- Local models. The RTX 3060 cannot serve the AWS demo, and evaluating locally run quantized
  weights would measure a different system from the one deployed. A local open-weights reader may
  come back later as a privacy option.
- Amazon Bedrock. Calls would stay inside AWS and could use the credits, but reaching it from a
  private subnet needs an interface endpoint at about $7.30 a month per availability zone
  (ADR-0009).

## Consequences

OpenRouter spend is billed separately from the AWS credits. Development and evaluation are
estimated at a few dollars per full test run.

Models get retired. Pinned IDs and cached responses keep published numbers reproducible from the
cache, but a cold rerun after a retirement needs a new selection and a new run.

Revisit when a pinned model is retired or a provider stops honoring the data-collection setting,
or if a single model alone matches the two-reader system on dev.
