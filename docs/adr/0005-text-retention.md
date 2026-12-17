# ADR-0005: Keep full text privately for 30 days

- Status: Accepted
- Date: 2026-12-16
- Requirements: FR-3, FR-5, FR-8, FR-11, NFR-7

## Context
The first plan stored only a 1,000-character extract. That is enough to cluster articles,
because news stories put the event first. It is not enough to find CVE identifiers, malware
names, "according to" lines or end-of-article wire credits, which often come later and which
the corroboration count depends on. Model upgrades also need the same text to be re-scored.

## Options considered
1. Extract only: least text held; misses late names and credits.
2. Read the full body in memory, then discard it: strict on copyright; nothing can be re-run.
3. Keep the full body privately for 30 days: re-runs possible; more text held.

## Decision
Option 3. Payloads and full text stay in the private `raw_item` table for 30 days, then are
deleted. Three further rules apply:

- **90 days:** headlines, extracts, embeddings, mentions, evidence sentences and summary text
  are then deleted.
- **Permanent:** event-level records with no article text: the event, its sources and links,
  timeline, corroboration score and reason codes.
- **Evaluation set:** labelled articles keep their full text permanently in the same private
  table, so new models are scored on the same data.

## Consequences
Full text is never shown, exported or committed to git. The body is fetched only where a
source's terms allow it. Derived data older than 30 days cannot be rebuilt from full text and
keeps its old model version. Deletion, the evaluation hold and the
permanent event records need tests (M2). Events older than 90 days show sources and scores
but no headlines. Evaluation
articles may name private individuals, so the set stays small and private.
