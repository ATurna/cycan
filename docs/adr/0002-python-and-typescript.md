# ADR-0002: Python for the pipeline and API, TypeScript and React for the dashboard

- Status: Accepted
- Date: 2026-12-16
- Requirements: FR-5, FR-7, FR-10, FR-12, NFR-2, NFR-5, SR-9

## Context
The pipeline needs language detection, entity extraction and embeddings in English and French,
running locally on CPU. The dashboard needs an interactive map and source timeline.

## Options considered
1. TypeScript throughout: one language, but weaker libraries for language processing.
2. Python throughout, with server-rendered pages: one language, but interactive views are harder.
3. Python for the pipeline and API, TypeScript and React for the dashboard: each side uses its
   strongest tools, at the cost of two toolchains.

## Decision
Option 3. Python 3.12 with FastAPI and Pydantic, managed by uv with a hashed lockfile. React,
TypeScript, Vite and MapLibre GL for the dashboard, which starts in M8.

## Consequences
spaCy, sentence-transformers and scikit-learn are available directly. Two ecosystems must be
linted, tested and audited. API types for the dashboard are generated from the FastAPI OpenAPI
schema, so the two sides cannot drift silently. No Node tooling is added before M8.
