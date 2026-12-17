# ADR-0012: Focus on Canada and cyber incidents

- Status: Accepted
- Date: 2026-12-16
- Requirements: FR-4, FR-5, FR-6, FR-11

## Context
The first plan covered general world news. That spreads 60 sources and the labelling
time too thin to do any subject well.

## Options considered
1. General world news: broad; shallow everywhere.
2. Canada only: clear scope; misses cyber incidents that start abroad.
3. Canada plus cyber incidents anywhere, especially AI-assisted attacks.

## Decision
Option 3. It shapes the intelligence requirements, the source mix, the categories (cyber
subcategories and an AI-assisted flag) and the entity types (threat actors, malware, CVEs and
AI tools). The AI-assisted flag records what a source claims, with the sentence as evidence.

## Consequences
Sources, rules and labels become specific and easier to judge. New source types `trade` and
`vendor` are needed, and several outlets repeating one advisory or vendor report count as one
origin, so many cyber events will not reach Corroborated. Threat actor and malware names come
from MITRE ATT&CK, which requires its copyright notice and lags new names. AI-assisted
incidents may be too few to score the flag well in the first evaluation set.
