# Threat model (v0)

Status: gate G1 approved by the maintainer on 2026-12-16, on condition that M0 followed the Cisco SDL
process. The [check](../plans/m0-foundation.md#cisco-sdl-check) passed the same day with two
accepted exceptions (ADR-0001). Review at every milestone and whenever a trust boundary changes.

## Data flow
Dashed lines are planned; M0 has only the API and an empty database. Numbers are the trust
boundaries below.

```mermaid
flowchart LR
    NET["Feeds, pages and news APIs<br/>(untrusted)"] -.->|1| COL["Collector"]
    COL -.->|2| DB[("PostgreSQL<br/>raw_item is private")]
    DB -.->|3| API["API, read-only role"]
    API -.->|4| UI["Browser on localhost"]
    DB -.-> ARC["Archive lookup"]
    ARC -.->|"5: article URLs out,<br/>untrusted copies in"| WEB["Wayback Machine,<br/>archive.today"]
    DB -.->|6| LINKS["Link analysis<br/>person_link, local only"]
```

## Assets
- Integrity of event scores and alerts (the product's output)
- API keys for news services
- The analyst's machine and local network
- Personal information about people named in news articles
- Stored full article text (30 days; evaluation articles permanently) and permanent event records
- The private link table (people and the groups they are mentioned with, kept permanently)

## Trust boundaries
1. **Internet to collector:** all feed, page and API content is untrusted.
2. **Collector to database:** only validated, size-capped, normalised records cross.
3. **Private raw table to API:** full text never crosses; the API role has no read access to `raw_item`.
4. **API to browser:** the browser receives escaped data from a read-only API on localhost.
5. **Archive lookup to the Wayback Machine and archive.today (built in M2):** article URLs go out;
   everything that comes back is untrusted and passes the shared fetcher.
6. **Private link table (built in M2):** `person_link` stays in the local database. The API role
   cannot read it, and nothing from it reaches git, logs or an outside service.

Version 1 has no LLM boundary: summaries are extractive and no article text leaves the machine
(ADR-0009). Archive lookups send article URLs only (ADR-0014). SR-5 stays in the baseline as a guard; adding an LLM needs a new ADR and a review here.

## Risk ratings
Likelihood and impact are rated Low, Medium or High before controls, for one user on a private
machine. They are judgements, not measurements, and are reviewed with this file.

| | Low impact | Medium impact | High impact |
| --- | --- | --- | --- |
| **High likelihood** | Medium | High | High |
| **Medium likelihood** | Low | Medium | High |
| **Low likelihood** | Low | Low | Medium |

"After controls" is the risk expected once every listed control is built and its tests pass. Until
then, the Risk column is the current rating; writing a control down does not lower it. A Medium left after controls is accepted and watched; a High needs a decision record.

## STRIDE
| Category | Threat | Likelihood | Impact | Risk | Control | Requirement | After controls |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Spoofing | A look-alike site imitates a trusted outlet's feed | Low | High | Medium | Feeds only from the registry; domain must match the source | FR-1 | Low |
| Tampering | Planted or copied articles inflate an event's independent-source count | High | High | High | Copy families, owner groups and attribution detection decide independence | FR-8 | Medium |
| Tampering | A translated copy of one story counts as a second independent source | Medium | Medium | Medium | Likely translations get `possible_translation` and are not counted until reviewed with a local command; reviews are recorded | FR-8 | Low |
| Tampering | An article is edited after collection, or an archived copy is altered | High | Low | Medium | SHA-256 of the normalised text and extractor version saved at ingest; a Wayback copy that does not match shows as "differs"; archive.today is only an unverified backup link, never evidence | FR-13 | Low |
| Tampering | A paywalled article nobody can check stands as an event's only source | High | Medium | High | Label "Paywalled, only source"; a government or free source on the same event becomes primary | FR-14 | Medium |
| Repudiation | No way to tell why an alert fired | Medium | Medium | Medium | Every independence decision stored with a reason code | FR-8 | Low |
| Information disclosure | API keys leak through git, logs or error pages | Medium | Medium | Medium | `.env` only, gitleaks, log redaction | SR-6, SR-7 | Low |
| Information disclosure | Stored full text leaks through the API, logs, backups or git | Low | High | Medium | Private table closed to the API role; no article text in logs; deletion at 30 and 90 days; backups follow the same limits; git holds only labels, article IDs and hashes | SR-7, SR-8 | Low |
| Information disclosure | Permanent records keep personal details about people in the news | High | Medium | High | Event records hold no article text, only CVEs, malware, threat-actor groups, categories and dates; mentions deleted after 90 days; evaluation set kept small and private | SR-8, FR-15 | Low |
| Information disclosure | The link table, or an article link with a name in it, leaks through git, the API, logs or a backup | Low | High | Medium | Local database only; closed to the API role; never logged or exported; eval labels use article IDs; backups get the same care as full text | FR-16, PV-3 | Low |
| Information disclosure | The link table grows into profiles of people | Medium | High | High | Four fields only; no status, charge or role; no lookups of people in other sources | FR-16, PV-2, PV-4 | Medium |
| Tampering | A co-mention or an extraction mistake wrongly suggests a person is involved with a threat actor | High | High | High | Source article link kept on every entry for checking; worded as "mentioned together"; wrong entries deleted by hand | FR-16, PV-5 | Medium |
| Tampering | A compromised package, CI action or base image runs in the build or on this machine | Low | High | Medium | Versions pinned by hash; pip-audit, image scan and Dependabot; unprivileged containers | SR-9 | Low |
| Information disclosure | Lookups show the archives which articles this machine follows | High | Low | Medium | Event articles only; generic user agent; nothing sent but the article URL, which can contain a name; residual risk accepted (ADR-0014) | FR-13 | Medium |
| Denial of service | Collector (M1): huge, slow or endless feeds stall workers | High | Medium | High | Size, redirect and time caps; per-host rate limits; job time-outs | SR-3 | Low |
| Denial of service | Slow, blocked or rate-limited archives hold up the pipeline | High | Low | Medium | Lookups are optional jobs with back-off; they never block ingest or the 90-day cleanup | FR-13, SR-3 | Low |
| Elevation of privilege | A link to archive.today runs hostile script in the analyst's browser (reported in 2026) | Medium | Medium | Medium | Never opened or embedded by the dashboard; listed last, marked unverified, opened only by a click with no referrer | FR-13, SR-4 | Low |
| Elevation of privilege | Collector (M1): XML entity attacks read files or exhaust memory while a feed is parsed | Medium | High | High | defusedxml | SR-1 | Low |
| Elevation of privilege | Collector (M1): a feed or redirect makes the fetcher reach local services (SSRF) | Medium | High | High | Address blocking before connecting, after DNS and after every redirect | SR-2 | Low |
| Elevation of privilege | Browser (M8): script in a title or extract runs in the dashboard | Medium | High | High | Escaping and a strict CSP; feed HTML never rendered | SR-4 | Low |

## Which controls are proven
| Where | Controls | Built in | Current rating changes when |
| --- | --- | --- | --- |
| Collector | SR-1, SR-2, SR-3 | M1 | The [M1 merge criteria](../plans/m1-collector.md#merge-criteria-collector-safeguards) pass in CI |
| Browser | SR-4 | M8 | The Playwright script-injection test and the ZAP baseline scan pass |

Neither set is built yet, so every rating in the Risk column stands. Passing the collector tests does
not lower a browser risk: stored text stays untrusted until the dashboard escapes it.

## Open items
- M2: test that no archive save is requested with the default settings (ADR-0015, proposed).
- From M5, when the link table starts to fill: the maintainer reviews it every quarter (ADR-0015,
  proposed). It has no expiry, so this review is the only routine check on old or wrong entries.
- M2: test that the API role cannot read `raw_item`, and that the 30-day and 90-day deletions work.
- M2: test that the 90-day cleanup runs while archive lookups are pending or failing.
- M2: test that the API role cannot read `person_link`, and that it has only the four fields.
- M2: check the terms and robots.txt of both archives before the first request (ADR-0014).

## Closed items
- LLM summary, local or API: neither; extractive only (ADR-0009, 2026-12-16).
- Article links that contain a person's name: kept as they are, in the local database only, never
  in the repo (decided 2026-12-16).
