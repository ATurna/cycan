# ADR-0009: Extractive daily summary only

- Status: Accepted
- Date: 2026-12-16
- Requirements: FR-9, SR-5

## Context
The daily summary must be trustworthy and traceable. The first plan left an LLM-written
version open as an upgrade.

## Options considered
1. Extractive: sentences quoted from articles; plain style, nothing invented.
2. Local LLM: smoother text; too heavy beside the other models on a modest machine.
3. LLM API: best prose; costs money and sends article text off the machine.

## Decision
Option 1. The summary quotes lead sentences from the top events, each linked to its article.
No LLM API is used.

## Consequences
No article text leaves the machine, there is no running cost, and prompt injection has no
target. The summary reads as a list of quotes and mixes English and French, because nothing is
translated. SR-5 stays in the baseline as a guard in case an LLM is ever proposed, which would
need a new ADR.
