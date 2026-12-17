# M1: Source registry and RSS collector

Phase: Develop (SDL). Gate at the end: G2 merge.
Branch: `feat/m1-collector` for the code. This plan needs the maintainer's OK before code starts.

## Goal
A collector that safely polls approved feeds in English and French and stores the raw items,
proven end to end on a small subset before the full list is switched on.

## Scope
- In: the registry (29 feeds from 18 owners), the shared fetcher, the feed parser, the poller, the
  tables it writes to and their database roles.
- Out: any UI work (M8), article normalisation, deduplication and archive lookups (M2), GDELT and
  keyed APIs (M3).

## Registry rules
- **Owners:** every feed carries an `owner_group`. The Communications Security Establishment (CSE)
  and its Canadian Centre for Cyber Security share one owner ID, so their feeds never count as two
  independent sources.
- **Responding is not approval.** The two are recorded separately:

| Field | Question it answers | Set by | Values |
| --- | --- | --- | --- |
| `response` | Does the feed answer with a readable feed? | A check, with its date | `unchecked`, `ok`, `failed` |
| `approval` | May Cycan collect it? | The maintainer, after terms, robots.txt and owner are checked at the source | `pending`, `approved`, `rejected` |

- The poller collects a feed only when `approval` is `approved` and the feed is enabled. A feed that
  responds but is `pending` is never collected. A failed response never changes the approval.

## Tasks
- [x] 1. Add the agreed 29 feeds and 18 owners to `sources/registry.yaml`, all `pending` and off.
- [ ] 2. Registry loader with strict validation: unique IDs, known owner, language and type, feed
  domain matches its source, counts of feeds and owners.
- [ ] 3. Shared fetcher with the SR-1 to SR-3 safeguards below. New dependencies are proposed first.
- [ ] 4. Feed parser for RSS and Atom, with property-based tests and French character-set fixtures.
- [ ] 5. Tables `source`, `feed` and `raw_item` with migrations; least-privilege roles, so the
  collector is not a superuser (SR-8).
- [ ] 6. Poller: per-feed schedule, ETag and Last-Modified, per-host rate limit, back-off (FR-1, NFR-6).
- [ ] 7. Response check for every feed, recorded apart from approval.
- [ ] 8. Maintainer reviews terms, robots.txt, owner and `wire_dependence`, and approves or rejects
  each feed.
- [ ] 9. Subset run (below), then enable the rest of the approved feeds.
- [ ] 10. Write ADR-0004 (core sources); update the threat model with the test evidence.

## Merge criteria: collector safeguards
The collector does not merge until each line has an automated test that runs in `make check` and CI.
Tests use local fixtures and a local test server, never live sites.

| ID | Tests that must pass |
| --- | --- |
| SR-1 | An entity-expansion bomb and an external-entity payload are rejected; no file or network access happens while parsing |
| SR-2 | Schemes other than http and https are refused. Private, loopback, link-local and metadata addresses are refused for IPv4, IPv6 and IPv4-mapped IPv6, as a literal, through DNS and after a redirect. The address that was checked is the one connected to, so a second DNS answer cannot change it |
| SR-3 | A body over 5 MB is cut off, whether or not its length is declared, and also when a small compressed body expands past the cap. A sixth redirect is refused. A slow response stops at 20 s in total, not 20 s per read |

## Subset run
1. Pick four approved feeds, two English and two French, from at least three owners.
2. Run the real path: registry, fetcher, parser, database. Poll for 24 hours.
3. Pass when: items from all four feeds are stored, French accents survive unchanged, unchanged feeds
   answer "not modified" where the site supports it, no host is polled faster than its limit, a
   restart creates no duplicates, and a failing feed does not stop the others.
4. Write the counts in this file. No headlines, names or article links (PV-3).
5. Only then enable the remaining approved feeds.

The 30-day deletion arrives in M2. Until it works, delete the data collected in M1 after each run.

## Definition of done
- 29 feeds from 18 owners in the registry, each with `response` and `approval` recorded.
- The merge criteria above pass in CI; the feed parser has property-based tests.
- The subset run passed, and only approved feeds are enabled.
- `make check` passes; threat model updated with the tests as evidence.

## Where things stand
Updated 2026-12-16. Plan written and the feed list added as configuration only: no feed has been
checked from this system, approved or enabled. No M1 code exists.

Open points:
- Six of the 29 feeds were seen only through a feed directory, because a direct fetch was refused.
  If a site refuses the collector too, the feed is rejected, not worked around.
- CBC/Radio-Canada is the only Canadian news owner. A story that only Canadian news outlets cover
  therefore cannot reach two owner groups, which the Corroborated state needs, until M3 adds sources.

Next step: review of this plan. Code starts after the maintainer's OK.
