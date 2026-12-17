# Ledgerline

Ledgerline reads an invoice and returns the details an accounts team would otherwise type in by
hand: invoice number, dates, supplier, customer, totals, tax and bank details. For every value it
shows where on the page it was read. When it is unsure of a value, it marks the value for a person
to check.

The project is in the design stage. The decisions are written up in [`docs/adr/`](docs/adr/), and
there is no code yet.

## How it works

You upload a PDF or a photo of an invoice. Two AI models from different companies read it
separately. The software then checks their answers: whether the two agree, whether each value can
be found in the printed text, and whether the totals add up. Values that pass are accepted
automatically. The rest are highlighted for review, with the reason.

## How accurate it is

Not measured yet. Accuracy will be measured on 500 invoices from the public DocILE dataset that the
system never sees during development, and compared with Amazon Textract's invoice reader on the same
invoices. This section will then give three numbers, all measured on those 500 test invoices: how
many fields it gets right, how many invoices need no human check, and how often a value it accepted
on its own was wrong. The system is tuned to accept values only when it expects 99% of them to be
right. The figure shown here will be the one it actually reaches on the test invoices.

## What it costs and how long it takes

Not measured yet. The design caps the model cost at Amazon Textract's list price of $0.01 per page,
and the demo's fixed AWS cost is estimated at under $1 a month. Measured cost per document will
appear here.

Speed will be shown as the typical time from upload to result for a one-page invoice, the time for
a slow one, and the extra time each additional page adds, measured both in testing and on the live
demo.

## Live demo

The link will appear here once the demo is deployed.

## For engineers

The design, one decision per record:

- [0003](docs/adr/0003-invoice-scope.md): 14 invoice fields, and room for bank statements later
- [0004](docs/adr/0004-evaluation.md): DocILE splits, metrics, the Textract baseline and one-command
  reproduction
- [0005](docs/adr/0005-extraction-pipeline.md): two readers, OCR grounding, arithmetic checks and
  zoomed re-reads
- [0006](docs/adr/0006-models-and-provider.md): Qwen and Gemini vision models through OpenRouter
- [0007](docs/adr/0007-confidence-and-review.md): a calibrated confidence score and a 99% precision
  review threshold
- [0008](docs/adr/0008-aws-runtime.md): CloudFront, API Gateway, Lambda, S3 and DynamoDB
- [0009](docs/adr/0009-private-network-without-nat.md): private subnets with IPv6 egress and no NAT
  gateway
- [0010](docs/adr/0010-demo-guards.md): rate limits, spending caps and 24-hour data deletion
- [0011](docs/adr/0011-infrastructure-as-code.md): Terraform with `./dev up` and `./dev down`
- [0012](docs/adr/0012-speed-per-document.md): how time per document is measured and reported

Every command goes through `./dev`. Run `./dev setup` once after cloning, then `./dev check`
before committing. `./dev status` shows the active plan. `./dev eval`, `./dev speedtest`, `./dev up` and
`./dev down` arrive with the code. Working rules for people and coding agents are in [AGENTS.md](AGENTS.md).
