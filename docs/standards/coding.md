# Coding standard

Enforced by tools wherever possible; review covers the rest.

## Python
- Python 3.12, formatted and linted with ruff; type-checked with `mypy --strict`.
- No bare `except`; log and re-raise or handle a named exception.
- No `eval`, `exec`, `pickle` on untrusted data, `shell=True`, or string-built SQL.
- All database access through parameterised queries (SQLAlchemy Core or psycopg parameters).
- Network fetches only through the shared fetcher, which enforces SR-2 and SR-3.
- XML only through defusedxml (SR-1).
- Every module that touches fetched content has property-based tests (Hypothesis).

## TypeScript
- `strict: true`; ESLint with security rules; no `dangerouslySetInnerHTML`.
- API types generated from the FastAPI OpenAPI schema, not hand-written.

## Both
- Functions do one thing; files under about 400 lines.
- Requirement IDs (FR, NFR, SR) in commit messages and tests where they apply.
- Static analysis findings of high severity block merge (Semgrep, Bandit).
- Follow the [Project CodeGuard](https://github.com/cosai-oasis/project-codeguard) v2.0.0 rules.
