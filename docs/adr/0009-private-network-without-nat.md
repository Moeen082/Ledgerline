# Private networking without a NAT gateway

Status: proposed
Date: 2026-12-17

## Context

Private networking here means three things. Compute has no public address and no inbound path,
data stores are reached over AWS's network, and outbound traffic is limited to what the functions
need.

The usual design puts the functions in private subnets behind a NAT gateway. In `us-east-1` that
costs $0.045 an hour, about $33 a month, plus $0.045 per GB. That is two thirds of the budget in
one month. Interface endpoints cost about $0.01 an hour per availability zone, roughly $7.30 a
month each.

The functions need four destinations: S3, DynamoDB, SSM Parameter Store and the OpenRouter API.
On 2026-12-17, `openrouter.ai` published IPv6 (AAAA) records, as did SSM's dual-stack endpoint
`ssm.us-east-1.api.aws`. Since October 2023, Lambda functions in dual-stack subnets can open
outbound IPv6 connections.

## Decision

- One VPC with an IPv4 range and an Amazon-provided IPv6 /56, and two private dual-stack subnets in
  two availability zones. There is no internet gateway and no public subnet.
- An egress-only internet gateway, with `::/0` routed to it. It allows outbound IPv6 only and has
  no hourly charge.
- Gateway endpoints for S3 and DynamoDB, which are free. The bucket policy denies reads under
  `uploads/` unless they arrive through the S3 endpoint.
- Both functions run in the VPC with `Ipv6AllowedForDualStack` turned on. Their security group
  allows no inbound traffic and allows outbound TCP 443 only, to `::/0` and to the gateway endpoint
  prefix lists.
- The SSM client uses the dual-stack endpoint.

There is no NAT gateway, NAT instance or interface endpoint. The fixed network cost is $0 a month.

## Consequences

Every new outbound dependency must be reachable over IPv6 or through a gateway endpoint. Anything
else needs this ADR revisited with a cost note, which AGENTS.md requires.

A security group cannot filter by domain name, so outbound IPv6 on port 443 can reach any host. The
functions call a fixed set of endpoints, and filtering by name would need AWS Network Firewall at
an hourly charge that this budget does not cover.

The design depends on OpenRouter and SSM keeping their IPv6 addresses. The first build milestone
deploys a test function that reaches both over IPv6 before any pipeline code depends on it. If
either path fails, the fallback is a NAT instance (the fck-nat AMI on a `t4g.nano`), about $3 a month
for the instance plus $3.65 for its public IPv4 address, roughly a fifth of a NAT gateway.
