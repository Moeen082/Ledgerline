# Record decisions as ADRs

Status: accepted
Date: 2026-12-17

## Context

Agents and people arrive without the history of why the code looks the way it does. Decisions left
in chat logs or commit messages get relitigated or silently reversed.

## Decision

Decisions that are costly to reverse, or that a reader would question, get a short record in
`docs/adr/NNNN-slug.md` created with `./dev adr "<title>"`: Status, Date, Context, Decision,
Consequences, at most 700 words. Status is proposed, accepted, or superseded by NNNN. A changed
decision gets a new ADR; the old one is marked superseded, not rewritten.

## Consequences

`./dev check` enforces the sections and the length. Accepted ADRs outrank plans and notes; source and
tests outrank ADRs for what the code does today.
