# Extraction pipeline: two readers, grounding, checks and re-reads

Status: proposed
Date: 2026-12-17

## Context

The costly failure in invoice extraction is a plausible value that is wrong, such as a total with
two digits swapped. One call to one vision model gives no dependable signal of when that has
happened. The pipeline needs independent evidence for every value so that a wrong value can be
caught and flagged.

Earlier research proposed two model families, bounding boxes, arithmetic checks, zoomed re-reads
and a learned confidence score. This ADR adopts that design and adds an OCR pass as the source of
boxes.

## Decision

For each document:

1. Render every page to an image at 200 DPI.
2. Run OCR on each page (RapidOCR: PaddleOCR models on ONNX Runtime, CPU only) to get words with
   boxes. The OCR is the source of every box and gives a third, independent reading of the text.
3. Two readers from different model families (ADR-0006) read each page independently. Each gets
   the page image and the OCR words with numeric IDs, and returns, for each field, a value or
   `null` and the IDs of the OCR words the value came from. If the OCR missed the text, the reader
   returns a box in page coordinates instead. Different families make their errors less likely to
   coincide.
4. Normalize each value. A value is grounded when its cited OCR words, normalized the same way,
   give the same value. Its box is the union of the cited word boxes.
5. Run the checks:
   - arithmetic: net plus tax equals gross; line-item amounts sum to net when line items were
     found; the amount due is no greater than gross. Each allows a one-cent rounding tolerance.
   - format: real calendar dates, a due date on or after the issue date, the IBAN checksum, a
     valid ISO 4217 currency code.
   - agreement: both readers give the same normalized value.
6. Zoomed re-read: when the readers disagree, a value is ungrounded or a check fails, crop the
   region around both readers' boxes with a margin, upscale it twice, and ask the stronger reader
   (chosen on dev) for that field alone. At most 6 re-reads per document; past that the document
   goes to review.
7. Each candidate value (reader A, reader B, re-read) gets a confidence score from the model in
   ADR-0007. The field takes the candidate with the highest score and is accepted when that score
   clears the threshold.

Considered and not chosen:

- One strong model, one pass. It is cheaper but gives no signal for confident mistakes. It stays
  in the evaluation as an ablation (ADR-0004).
- Fine-tuning a layout model such as LayoutLMv3 on DocILE. It needs GPU training and a model
  license that allows commercial use, and the DocILE paper reports weaker results on unseen
  layouts.
- Textract as one of the readers. It is the baseline, so it stays separate from the system it is
  compared with.

## Consequences

Each page costs two model calls, one OCR pass and up to six small crop calls, so the system costs
more and runs slower than a single pass. The evaluation measures both. Every value carries a box,
so the demo can show where on the page each value came from.

The OCR engine runs inside the container (ADR-0008), so the same OCR runs in evaluation and in the
demo.

Revisit if the dev ablation shows that reader B adds less than one point of coverage at the target
precision. In that case call it only when reader A's values fail a check. Also revisit if grounding
fails on more than 10% of correct dev values, which would mean the OCR engine is too weak for these
scans.
