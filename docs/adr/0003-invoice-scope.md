# Invoice scope and room for bank statements

Status: proposed
Date: 2026-12-17

## Context

The first release has to do one document type well. Bank statements are the planned second phase.
They have other fields, run to many pages and are mostly transaction tables. Designing for them now
would mean guessing at needs we have not measured.

DocILE (ADR-0004) labels invoice-like business documents with field types such as `date_issue` and
`amount_total_gross`, plus line items. Using its field names lets us score against its labels
without a translation layer.

## Decision

Phase 1 extracts 14 header fields, named as in DocILE:

- `document_id`, `date_issue`, `date_due`
- `vendor_name`, `vendor_address`, `vendor_tax_id`
- `customer_billing_name`, `customer_billing_address`
- `currency_code_amount_due`, `amount_total_net`, `amount_total_tax`, `amount_total_gross`,
  `amount_due`
- `iban`

These are the values an accounts-payable clerk types in, and most of them take part in at least
one automatic check (ADR-0005).

Line-item amounts are extracted so the pipeline can check that they add up to the net total. In
phase 1 they are neither scored nor returned to the user. Scoring them against DocILE's line-item
labels can come later.

The output for one document is JSON. Each field has a normalized value (ISO 8601 dates, amounts as
decimal strings, ISO 4217 currency codes), the page number, a bounding box, a confidence score, a
status of `accepted` or `review`, and the reasons behind the status. A field missing from the
document gets the value `null`, and that absence is scored and flagged like any other value.

The pipeline stages (render, OCR, read, check, re-read, score) do not know any field names. A
document type is a single module that supplies the field list with a description of each field for
the prompts, the normalizers and the checks. Invoices are the only document type. Bank statements
will become a second module, and they get their own ADR when phase 2 starts. Until then no code
anticipates them.

Input is one invoice per file, as PDF, PNG or JPEG. The demo accepts up to 3 pages (ADR-0010).
DocILE is mostly English, so no claim is made for other languages.

## Consequences

A short field list keeps the prompts small and the evaluation readable, and Amazon Textract has a
matching field for 13 of the 14 (it has no IBAN field). Adding a field means a schema entry, a
normalizer and a new evaluation run.

Revisit when phase 2 starts, or if long multi-page tables show that reading page by page breaks
down.
