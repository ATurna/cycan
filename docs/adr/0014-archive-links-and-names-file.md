# ADR-0014: Archive lookups, permanent cyber facts and a private link table

- Status: Accepted
- Date: 2026-12-16
- Requirements: FR-13, FR-14, FR-15, FR-16, PV-1 to PV-5, SR-2, SR-3, SR-8, NFR-6
- Amends: ADR-0005 (what is kept after 90 days)

## Context
ADR-0005 deletes article text after 30 days and extracts and mentions after 90. Three things
are then lost: proof of what an article said when it was collected, the technical facts of an
event (which CVE, malware or group), and which people were reported
alongside which groups. Links also rot, and some events rest
on a paywalled article alone.

## Options considered
1. Keep ADR-0005 as it is: least data held; old events lose their facts and dead links stay dead.
2. Keep the full text for longer: simple; more copyright and privacy exposure.
3. Keep a hash, archive links and a short list of facts, with people's links to groups held
   apart in a private table: more parts, some lasting personal data, no extra article text.

## Decision
Option 3.

**Hash.** At ingest, store a SHA-256 of the normalised text and the version of the extractor
that produced it. Both are kept permanently.

**Archive lookups.** Two new external services, used only for articles that belong to an event,
one day after ingest:

| Service | Use | Limits |
| --- | --- | --- |
| Wayback Machine (Internet Archive) | Look up a copy; request a save if there is none | Published rate limits |
| archive.today | Free sources only: look up an existing copy as a backup link | Never asked to save; its text is never fetched, compared or used as evidence |

Lookups are optional. A failure is retried later and never delays ingest or the 90-day cleanup.
A Wayback copy whose hash does not match shows as "differs".

**Paywalled articles.** No bypass. Keep the RSS headline, summary, link and a Wayback link. The
article counts toward the multi-source alert under the normal independence rules. If it is the
only source, the event is labelled "Paywalled, only source". When a government or free source
joins the event, that source becomes primary.

**Kept on events permanently.** CVEs, malware, threat-actor groups, categories and dates.

**Links between people and groups.** A private table, `person_link`, supports link analysis
between people and organizations, threat actors and groups. It is outside the 90-day cleanup and
kept permanently. Each entry holds only:

- the person's name
- the event ID
- the organization, threat actor or group they appear with in the article
- the link to the source article

It holds no criminal status, charge or role. Entity extraction adds entries automatically from
articles Cycan already ingests. People are never looked up in any other source. Person names
outside this table are still deleted at 90 days.

**Article links.** Kept as they are, even when the URL contains a person's name, and only in the
local database. They never go in the repo, so evaluation labels in git use article IDs and hashes.

## Consequences
- The archives learn which article URLs this machine asks about. No article text or
  link table content is sent, though an article URL can itself contain a name.
- "Differs" means the two texts are not identical. Edits, page furniture and corrections cause
  it too, so it is not proof of tampering. Text taken from a feed, or extracted by another
  version, is shown as "not compared".
- English Wikipedia blacklisted archive.today in February 2026 over altered snapshots and a
  denial-of-service script on its pages. Its links are therefore labelled as an unverified
  backup and listed last.
- Each archive's terms and robots.txt are checked in M2 before any request. If they forbid
  automated lookups, or answer with a CAPTCHA, the lookup is skipped, not worked around.
- **A co-mention can wrongly suggest involvement.** Victims, police, reporters and experts are
  named beside threat actors too, and extraction makes mistakes. The source link is kept so every
  entry can be checked, and entries are always worded "mentioned together in this article".
- The table is personal information with no expiry. It stays in the local database, closed to the
  API role, and out of logs, exports and git. A wrong entry can be deleted by hand.
- M2 builds the table and its tests. It starts to fill once entity extraction (M5) and event
  clustering (M6) exist.
