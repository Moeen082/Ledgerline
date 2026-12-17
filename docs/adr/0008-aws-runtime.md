# AWS runtime: request flow, compute and storage

Status: proposed
Date: 2026-12-17

## Context

The demo runs on AWS on about $50 of credits and has to stay up for months. Traffic will be low and
bursty, a few documents a day. One document takes an estimated 10 to 30 seconds, most of it spent
waiting on model calls. Anything billed by the hour while idle uses up the budget.

## Decision

Region `us-east-1`. Each piece and the reason for it:

- CloudFront in front of a private S3 bucket serves the demo page, which is plain HTML and
  JavaScript. Origin access control keeps the bucket private. The CloudFront free tier covers demo
  traffic, and the default domain gives HTTPS at no cost.
- An API Gateway HTTP API has two routes. `POST /jobs` returns a job ID and a presigned upload, and
  `GET /jobs/{id}` returns status and result. It has the throttling ADR-0010 relies on and costs $1
  per million requests.
- An `api` Lambda function (Python, arm64) creates jobs, signs uploads, enforces quotas and reads
  results.
- An S3 documents bucket holds uploads and rendered pages. It is private and encrypted with SSE-S3,
  public access is blocked, and objects expire after one day.
- A `worker` Lambda function (container image, arm64, 2,048 MB, 180-second timeout) starts on S3
  `ObjectCreated` events under `uploads/`, runs the pipeline and writes the result to DynamoDB.
  Async retries are set to 0 so a failure cannot double the model spend. The worker records its own
  failures. Lambda's async event queue buffers bursts, so no SQS queue is needed.
- ECR stores the worker image. The OCR models and ONNX Runtime bring the package close to Lambda's
  250 MB zip limit, and `./dev eval` runs the same image locally, so the code that was evaluated and
  the code that is deployed are the same build. A lifecycle rule keeps the last three images.
- A DynamoDB table in on-demand mode holds job status and results, which expire after one day, and
  the daily quota counters.
- An SSM Parameter Store SecureString holds the OpenRouter demo key. The standard tier is free. The
  worker reads it once per cold start.
- CloudWatch Logs keeps Lambda logs for 14 days, with one JSON line per document recording cost,
  total time, time per pipeline stage, and the accepted and flagged counts.
- IAM gives each function its own role, limited to its bucket prefixes, the table and the one
  parameter.

Not chosen:

- ECS on Fargate or EC2: an always-on task or instance, plus a load balancer or public address,
  costs more each month than this whole design.
- SQS: an extra piece doing what the Lambda async queue already does.
- Step Functions: the pipeline for one document is a single function's work.

## Consequences

Idle cost is estimated at under $1 a month (ECR and S3 storage, logs). AWS compute per document is
about $0.0005 (2 GB for about 20 seconds on arm64). The worker's cold start loads the OCR models,
which adds a few seconds to the first document after an idle period.

The pipeline's 180-second limit and the 3-page demo cap (ADR-0010) bound the worst case.

Revisit if traffic grows enough that an always-on service is cheaper than Lambda, or if a single
document regularly needs more than three minutes.
