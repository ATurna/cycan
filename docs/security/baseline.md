# Product security baseline

Modelled on Cisco's Product Security Baseline (PSB) idea: a fixed list of security
requirements every change must meet, each with a way to prove it. Cisco's own PSB is
internal; this list is this project's own.

| ID | Requirement | How it is verified |
| --- | --- | --- |
| SR-1 | Parse XML with entity expansion disabled (defusedxml) | Unit test with an XML bomb and an external-entity payload |
| SR-2 | Fetch only http/https; block private, loopback and link-local addresses, including after redirects and DNS resolution | Unit tests for 127.0.0.1, 10/8, 169.254.169.254, IPv6 ::1, redirect to private |
| SR-3 | Cap response size (5 MB), redirects (5) and time (20 s) per fetch | Unit tests with oversized and slow fixtures |
| SR-4 | Escape all article text in the UI; never render feed HTML; strict Content Security Policy | Playwright test injects a script-bearing title; ZAP baseline scan |
| SR-5 | Mark article text as untrusted data in any LLM prompt; summary may cite only article IDs from the cluster | Test with a prompt-injection fixture; post-generation citation check |
| SR-6 | Secrets only in an untracked `.env`; no secrets in logs | gitleaks in pre-commit and CI; log redaction test |
| SR-7 | Services bind to localhost; the database is not exposed outside Docker | Compose config review; port scan in release checklist |
| SR-8 | Least-privilege database roles: workers write, API reads, no superuser at runtime | Integration test that the API role cannot write |
| SR-9 | Every dependency pinned with hashes; SBOM produced per release | Lockfiles in git; pip-audit and npm audit in CI; Syft SBOM in release |

## Privacy requirements

The Plan phase of Cisco's SDL covers privacy as well as security controls. News names real people,
so these apply to every change that stores or shows personal information (ADR-0005, ADR-0014).

| ID | Requirement | How it is verified |
| --- | --- | --- |
| PV-1 | Delete full text after 30 days, and headlines, extracts and mentions after 90. Only evaluation articles and the records listed in ADR-0014 are kept longer | Integration test of both deletions, including the exceptions (M2) |
| PV-2 | A person link holds only the person, event ID, the group or organization, and the source article link. No criminal status, charge or role | Test that the table has exactly these columns (M2) |
| PV-3 | Personal information stays in the local database: never in git, logs, fixtures or exports. Article links never go in the repo. The API role cannot read person links | Database role test and log test (M2); fixtures use made-up names and links; review of each pull request |
| PV-4 | Person links come only from articles Cycan already ingests. People are never looked up in other sources | Review of every outbound request; test that only registry sources, the news APIs and the two archives are contacted (M2, M3) |
| PV-5 | Every person link is shown with its source article and worded as "mentioned together", never as involvement | Test of the output wording and link, wherever entries are shown |

Changes to this file need a decision record and the maintainer's approval.
