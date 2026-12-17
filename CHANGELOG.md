# Changelog

Notable changes to Cycan, in the [Keep a Changelog](https://keepachangelog.com/en/1.1.0/)
format. Versions follow [Semantic Versioning](https://semver.org/) and the milestone plan in
[docs/releases.md](docs/releases.md). Each version's date is the date of its git tag.

## [Unreleased]

### Changed
- M1 plan: 29 feeds from 18 owners, feed response tracked apart from approval, a replay test in
  CI, and a live trial on four feeds first.
- Threat model: collector and browser controls rated separately; ratings stay until their tests pass.
- Source registry: the 29 feeds listed, all pending approval and switched off.
- Proposed: archive saves off by default, and a quarterly review of person links (ADR-0015).

## 0.1.0: M0, foundation

### Added
- Python package `cycan` with an API that answers on `/health`.
- `make check`: lint, strict types, tests, Semgrep, Bandit, pip-audit and a dependency licence
  policy, run on every push by CI.
- CycloneDX software bill of materials built by CI.
- Docker Compose stack: the API on localhost, and PostgreSQL 16 with pgvector and PostGIS.
- Pre-commit hooks for ruff and mypy.
- Decision records for the language, database and deployment choices (ADR-0002, 0003, 0010).
- Design for text hashes, archive lookups, paywalled sources, permanent event facts and a private
  link table, to be built in M2 (ADR-0014).
- Privacy requirements PV-1 to PV-5 and risk ratings in the threat model.
- Project CodeGuard v2.0.0 adopted as the secure coding guideline.
- Monthly Dependabot updates for Python packages and Docker images.

### Security
- Dependencies pinned with hashes; CI actions pinned to commit SHAs.
- The database publishes no port.
- CI scans both container images; both now install Debian's security updates.
