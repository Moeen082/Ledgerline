# Infrastructure as code with one command up and one down

Status: proposed
Date: 2026-12-17

## Context

The whole AWS deployment has to come up with one command and go down with one command, and
teardown must leave nothing that bills. One person operates the account. Reviewers will read the
infrastructure code.

## Decision

Terraform (1.10 or later) with the AWS provider, in `infra/`.

`./dev up`:

1. checks the prerequisites: Terraform, AWS CLI v2, Docker, working AWS credentials, and
   `OPENROUTER_DEMO_API_KEY` in `.env`;
2. builds the worker image and pushes it to ECR;
3. runs `terraform apply`;
4. writes the OpenRouter key into the SSM parameter with the AWS CLI;
5. uploads the demo page and prints its URL.

Terraform creates the SSM parameter with a placeholder value and ignores later changes to it. The
real key goes in through the CLI and never appears in Terraform state, and `terraform destroy`
still deletes the parameter.

`./dev down` runs `terraform destroy`. The buckets have `force_destroy` and the ECR repository has
`force_delete`, so destroy empties them first. It then lists every AWS resource still tagged
`project=ledgerline`, through the Resource Groups Tagging API, and fails if any remain.

Every resource gets that tag through the provider's `default_tags`.

State lives in a local `terraform.tfstate` in `infra/`, which is gitignored. Remote state would
need a bucket that outlives teardown, so `./dev down` could not leave the account empty. If local
state is lost, the tag sweep finds the leftovers.

CI runs `terraform fmt -check` and `terraform validate`. CI has no AWS credentials and does not
deploy.

Not chosen:

- AWS CDK: it needs a bootstrap stack (a bucket, an ECR repository and roles) that stays in the
  account after teardown.
- CloudFormation or SAM: a reasonable choice, and it keeps state in AWS. Terraform shows up more
  often in the job postings this portfolio targets, and `terraform plan` output is easy for a
  reviewer to read.

## Consequences

`./dev up` takes an estimated 5 to 10 minutes, mostly CloudFront propagation. The tag sweep only
finds resources that carry the tag, so anything created by hand in the console is invisible to it.

Revisit if a second operator or CI deploys are added. Then state moves to an S3 backend with
Terraform's native lock file, and that bucket is documented as the one resource teardown leaves
behind.
