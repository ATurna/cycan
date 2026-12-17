# cycan

Self-hosted dashboard that monitors public English and French news for events in Canada
and cyber incidents, especially attacks reported as AI-assisted. It clusters articles into events,
and flags **emerging events that several independent sources start reporting**.

Status: M0 (foundation) built; no news is collected yet.

## Quick start
Needs Docker with Compose, [uv](https://docs.astral.sh/uv/) and make.

1. Copy `.env.example` to `.env` and change the database password.
2. Run `make up`, then open http://127.0.0.1:8000/health. Stop it with `make down`.
3. For development, run `make install` and `uv run pre-commit install`, then `make check`.

## What it does (version 1 goals)
- Monitors RSS feeds, GDELT and an optional keyed news API
- Detects each article's language and groups English and French reports of the same event
- Categorises articles by subject, with cyber subcategories and an AI-assisted flag
- Extracts people, organizations and places, and puts events on a map
- Extracts threat actors, malware, CVEs and AI tools
- Tracks recurring entities across events
- Scores each event for independent corroboration (wire copy, shared ownership and
  "according to X" reports do not count as new confirmation) and raises an alert
- Builds a daily summary from quoted sentences with citations (no LLM)

## Documents
| Document | Purpose |
| --- | --- |
| [Plan](docs/plans/cycan-plan.md) | Requirements, architecture, milestones, risks |
| [Security baseline](docs/security/baseline.md) | Security requirements every change must meet |
| [Threat model](docs/security/threat-model.md) | Trust boundaries and STRIDE analysis |
| [Decision records](docs/adr/README.md) | Why the key choices were made |
| [Coding standard](docs/standards/coding.md) | Rules enforced by linters and review |
| [Releases](docs/releases.md) | Versions per milestone and how to tag one |
| [Changelog](CHANGELOG.md) | What changed in each version |
| [Release checklist](docs/release-checklist.md) | What must be true before a release |
| [Security policy](SECURITY.md) | How to report a problem |

## Data and attribution
Uses public news only. Shows headlines, links and short extracts, never full articles. Full
text is kept privately for 30 days for processing, then deleted, except for articles in the
evaluation set. Planned data sources include [The GDELT Project](https://www.gdeltproject.org/),
[GeoNames](https://www.geonames.org/) (CC BY 4.0) and MITRE ATT&CK®.

Secure coding follows
[Project CodeGuard](https://github.com/cosai-oasis/project-codeguard) v2.0.0.

## Development process
Follows the six phases of Cisco's published Secure Development Lifecycle (Plan, Develop,
Validate, Launch, Operate, Monitor) with four gates (design review, merge, quality,
release). See the plan for the mapping.
