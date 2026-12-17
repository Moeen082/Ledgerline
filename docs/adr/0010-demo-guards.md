# Demo limits, spending caps and data handling

Status: proposed
Date: 2026-12-17

## Context

A public demo that calls paid models lets anyone run up the bill. Visitors may also upload real
invoices that contain personal or business data. The budget leaves no room for a surprise.

## Decision

Input limits: PDF, PNG or JPEG, at most 5 MB and 3 pages. The presigned upload policy enforces the
size with `content-length-range`. The worker checks the type and page count again before it calls
any model.

Rate and volume limits:

- HTTP API stage throttling at 2 requests per second, with a burst of 5.
- Daily quotas kept as DynamoDB counters: 20 documents per visitor per day, identified by a salted
  hash of the IP address, and 200 documents per day in total. Past either limit the API returns 429
  with a plain message.
- Reserved concurrency of 2 on the worker.

Spending caps:

- The demo uses its own OpenRouter key with a monthly credit limit of $10. That is a hard ceiling
  on model spend from the demo. Evaluation runs use a different key.
- An AWS Budgets cost budget of $10 a month, with email alerts at 50% and 80% of actual spend and at
  100% of forecast spend. The first two budgets in an account are free.

Data handling:

- Uploads and results are deleted after 24 hours, by S3 lifecycle and DynamoDB TTL.
- The page asks visitors not to upload confidential invoices and offers sample invoices instead.
  The samples are synthetic invoices made for this repository. DocILE documents are not ours to
  republish.
- Model calls go only to providers that neither store nor train on the data (ADR-0006).
- IP addresses are stored only as salted hashes, and only in the quota counters.

AWS WAF is not used. A web ACL costs $5 a month plus $1 per rule, and the limits above already
cover the risk.

## Consequences

The demo can spend at most $10 a month on models. The daily quota limits the AWS side to a few
thousand Lambda invocations a month, well within the credits. On a busy day visitors reach the
quota and see a message.

Revisit if real demand exceeds the quota, or if the demo needs to accept larger files.
