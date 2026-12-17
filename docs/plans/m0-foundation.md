# M0: Foundation (repo, standards, CI, empty stack)

Phase: Plan (SDL). Gate at the end: G1 design review.
Branch: `feat/m0-foundation`

## Goal
A repo where every later milestone starts from working tooling: one command starts an
empty stack, and CI runs every check on every push.

## Tasks
- [x] 1. Confirm the stack in ADR-0002, ADR-0003 and ADR-0010 with the maintainer; write those ADRs.
- [x] 2. Python project with uv: `pyproject.toml`, `src/cycan/`, `tests/`, lockfile.
- [x] 3. Tooling config: ruff, mypy --strict, pytest, Hypothesis, Bandit, Semgrep, pip-audit.
- [x] 4. `Makefile` with `up`, `down`, `check`, `eval` (eval can be a stub).
- [x] 5. `docker-compose.yml`: PostgreSQL 16 with pgvector and PostGIS, with no published port
  (SR-7 is stricter than the localhost binding first planned here); an API container with a
  `/health` route, bound to 127.0.0.1. Done last, on request.
- [x] 6. Extend `.github/workflows/ci.yml` with lint, types, tests, Semgrep, Bandit, pip-audit;
  pin every GitHub Action to a full commit SHA (checkout 7, gitleaks-action 3).
- [x] 7. Add ruff and mypy hooks to `.pre-commit-config.yaml`.
- [x] 8. Document the project commands.
- [x] 9. Review `docs/security/threat-model.md` with the maintainer (gate G1). Approved 2026-12-16; its
  condition, the Cisco SDL check below, is met.
- [x] 10. Releases per milestone (added 2026-12-16): `CHANGELOG.md` and a v0.1.0 tag plan.
  The maintainer tags after merging M0.
- [x] 11. Supply-chain checks in CI (added 2026-12-16): generate an SBOM and check dependency
  licences (SR-9).
- [x] 12. Decisions of 2026-12-16 written up for M2: ADR-0014, FR-13 to FR-16, threat model.
- [x] 13. Dependabot for Python (uv) and Docker (SR-9).
- [x] 14. Check M0 against the Cisco SDL process (below), and close the gaps it found.

## Definition of done
- `make up` starts Postgres and the API; `curl 127.0.0.1:<port>/health` returns OK.
- `make check` passes locally and in CI on the pull request.
- ADR-0002, 0003 and 0010 written; threat model v0 reviewed.
- Pull request open with a full description.

## Cisco SDL check
Done 2026-12-16 against what Cisco publishes: the phase list in its
[value chain overview](https://www.cisco.com/c/dam/en_us/about/doing_business/trust-center/docs/cisco-value-chain-security-overview.pdf)
and its [Trust Center overview](https://www.cisco.com/c/dam/en_us/about/doing_business/trust-center/docs/trust-center-built-in-security-overview.pdf).
The seven practices come from the summary in the main plan, because Cisco's process page did not
load. Cisco does not publish its internal criteria, so this is a self-check, not compliance.

**Result: passed on the second check, with two accepted exceptions. ADR-0001 is Accepted.**

| Phase or practice | M0 evidence | Result |
| --- | --- | --- |
| Plan: threat modelling, risk assessment | Threat model with data flow, STRIDE and risk ratings | Met |
| Plan: security and privacy requirements | SR-1 to SR-9 and PV-1 to PV-5, each with a check | Met |
| Develop: secure modules and static analysis | ruff, mypy strict, Bandit and Semgrep block CI | Met |
| Secure coding: guidelines, review | Coding standard, CodeGuard rules, PR template; formal training is scaled down to these | Met |
| Third-party security | Hash-pinned lockfile, pinned actions and images, pip-audit, image scan, licence policy, SBOM, Dependabot | Met |
| Secret scanning (SR-6) | gitleaks in pre-commit and CI | Met |
| Gates G1 and G2 | G1 approved 2026-12-16; the maintainer merges | Two exceptions |
| Vulnerability testing, Validate | Property test on the API; feed fuzzing is due in M1, ZAP in M8 | Not due yet |
| Launch, Operate, Monitor | Release checklist and security policy drafted | Not due yet |

The first check found seven gaps:

| Gap | Outcome |
| --- | --- |
| No privacy requirements | Fixed: PV-1 to PV-5 in the baseline |
| No risk ratings | Fixed: every threat rated before and after controls |
| CodeGuard rules not adopted | Fixed: v2.0.0 is the secure coding guideline |
| Container images not scanned | Fixed: CI builds and scans both. The first scan found high-severity flaws in Debian packages, so both images now install Debian's security updates |
| Pre-commit hooks not installed | Fixed in this clone; the step is in the README |
| M0 code written before the G1 review | Exception accepted (ADR-0001) |
| No branch protection | Exception accepted for M0 (ADR-0001) |

## Where things stand
Updated 2026-12-16. Every task is done and gate G1 is closed. `make check` passes locally.

Notes for later milestones:
- Semgrep pins `mcp` and `wcmatch` versions with known vulnerabilities, so `pyproject.toml`
  overrides both. Drop the overrides when Semgrep updates.
- The API container has no database access yet. M1 or M2 adds the least-privilege roles (SR-8)
  before anything connects; today the only role is the image's superuser.
- The PostgreSQL extension packages are pinned to exact versions. If the package repository
  drops one, the image build fails and the pin needs a bump.
- M2 builds the archive lookups and the private link table before entity extraction (M5) and
  clustering (M6) exist, so it tests them with made-up events.
- The image scan fails only on high or critical flaws that have a fix. Because Debian's security
  updates are installed at build time, those package versions are not pinned; the scan covers that.
  A new flaw can turn CI red with no code change: rebuild, or wait for Debian's fix.

Next step: the maintainer reviews and merges, tag v0.1.0 (see [releases](../releases.md)), then write the M1 plan.
