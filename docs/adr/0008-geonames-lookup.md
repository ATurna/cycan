# ADR-0008: Plain GeoNames lookup that prefers Canadian matches

- Status: Accepted
- Date: 2026-12-16
- Requirements: FR-5, NFR-2, NFR-8

## Context
Places must become coordinates for the map. The target is a modest machine, with memory shared by Postgres, the
language models and the dashboard. The project's focus is Canada (ADR-0012).

## Options considered
1. Mordecai 3 with Elasticsearch: uses context, so more accurate; needs an extra service and
   a 2.2 GB index.
2. GeoNames tables in Postgres with ranking rules: no extra service; ignores most context.

## Decision
Option 2. Load all Canadian places, world cities over 500 people, and English and French
alternate names. Rank matches by explicit cue first ("London, Ont.", "Paris, France"), then
Canadian match, then population. Store a confidence score with each result.

## Consequences
One service fewer to run and secure, and French names such as "Montréal" work. Accuracy will be
lower than with context: a bare "London" or "Paris" in a Canadian outlet can land in Canada.
Known ambiguous names need tests, and accuracy within 161 km is reported in M5. If it misses
0.80, the next step is voting across all articles in an event. GeoNames is CC BY 4.0, so the
dashboard and README must credit it.
