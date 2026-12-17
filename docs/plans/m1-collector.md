# M1: Source registry and RSS collector

Phase: Develop (SDL). Gate at the end: G2 merge.
Branch: `feat/m1-collector` for the code. This plan needs the maintainer's OK before code starts.

## Goal
A collector that safely polls approved feeds in English and French and stores the raw items,
proven end to end by a replay test in CI, then by a live trial on a small subset before the full list
is switched on.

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

- The poller collects a feed only when `approval` is `approved` and `enabled` is `true`. A feed that
  responds but is `pending` is never collected. A failed response never changes the approval.

## Approval boundary
**Manual response check.** The maintainer can run a check on a `pending` or `approved` feed by hand. It
is never scheduled, and never runs on a `rejected` feed or where robots.txt forbids it. It uses the
shared fetcher, so SR-1 to SR-3 apply. It reads the answer in memory only to tell whether it is a
readable feed, then discards it. It records two things, `response` and the date (`response_checked`). It
never stores or logs articles, headlines or links, and never changes `approval` or `enabled`.

**Approved feed host.** Each source has one `domain`, checked by the maintainer. A feed host is allowed
when it is that domain or a subdomain of it, compared by whole labels: for `canada.ca`,
`api.io.canada.ca` is allowed, while `notcanada.ca` and `canada.ca.example` are not. If a publisher
serves its feed from a different domain, that domain is the one listed and approved for the source.

- Approval covers the exact feed URL. Changing the URL or the source's `domain` sets the feed back to
  `pending` and `enabled: false`.
- Every redirect must also stay on an allowed host. Otherwise it is not followed and the poll is
  recorded as `failed`.
- This covers feed hosts only. Links to articles inside a feed are stored, not fetched, in M1.

**Tests that must pass in CI:**
- The scheduled poller makes no request, counted at the test server, for a feed that is `pending`,
  `rejected`, or `approved` but not enabled. This includes a `pending` or `rejected` feed wrongly set to
  `enabled: true`.
- A manual check leaves the database, `approval` and `enabled` unchanged, and leaves no article text in
  the logs.
- A manual check on a `rejected` feed makes no request to that feed.
- The host rule accepts the domain and its subdomains, and refuses look-alikes and redirects elsewhere.

## Tasks
- [x] 1. Add the agreed 29 feeds and 18 owners to `sources/registry.yaml`, all `pending` and off.
- [ ] 2. Registry loader with strict validation: unique IDs, known owner, language and type, feed
  domain matches its source, counts of feeds and owners.
- [ ] 3. Shared fetcher with the SR-1 to SR-3 safeguards below. New dependencies are proposed first.
- [ ] 4. Feed parser for RSS and Atom, with property-based tests and French character-set fixtures.
- [ ] 5. Tables `source`, `feed` and `raw_item` with migrations; least-privilege roles, so the
  collector is not a superuser (SR-8).
- [ ] 6. Poller: per-feed schedule, ETag and Last-Modified, per-host rate limit, back-off (FR-1, NFR-6).
- [ ] 7. Manual response check command, recorded apart from approval; run it on every feed the rules allow.
- [ ] 8. Maintainer reviews terms, robots.txt, owner and `wire_dependence`, and approves or rejects
  each feed.
- [ ] 9. Replay test in CI, then the live trial after the merge, then enable the rest of the approved
  feeds.
- [ ] 10. Write ADR-0004 (core sources); update the threat model with the test evidence.

## Merge criteria: collector safeguards
The collector does not merge until the replay test and the approval boundary tests pass,
and each line below has an automated test that runs in `make check` and CI. Tests use local fixtures and
a local test server, never live sites. SR-2 blocks local addresses, so the tests pass the server's address
in from test code. No setting, variable or registry field can switch the block off.

| ID | Tests that must pass |
| --- | --- |
| SR-1 | An entity-expansion bomb and an external-entity payload are rejected; no file or network access happens while parsing |
| SR-2 | Schemes other than http and https are refused. Private, loopback, link-local and metadata addresses are refused for IPv4, IPv6 and IPv4-mapped IPv6, as a literal, through DNS and after a redirect. The address that was checked is the one connected to, so a second DNS answer cannot change it |
| SR-3 | A body over 5 MB is cut off, whether or not its length is declared, and also when a small compressed body expands past the cap. A sixth redirect is refused. A slow response stops at 20 s in total, not 20 s per read |

## Replay test (CI, merge criterion)
A fixed set of made-up English and French feed responses is replayed through the real fetcher, parser
and database, with a local test server and a controlled clock. The result is the same on every run.
It must prove:

- **Restart:** stopping and restarting the collector, also halfway through a poll, creates no duplicates.
- **Conditional fetches:** a saved ETag or Last-Modified is sent back, and "not modified" stores nothing
  and counts as healthy.
- **Failure isolation:** a feed that times out, returns an error or sends broken XML does not stop the
  others, and is retried with back-off.
- **No new items:** a healthy feed with nothing new is recorded as healthy, not as failed.
- **French text:** accents and character sets survive unchanged.
- **Approval boundary:** the tests listed under that heading pass.

## Live trial (after the merge, not a CI gate)
1. Pick four approved feeds, two English and two French, from at least three owners.
2. Enable only those four and run the collector for 24 hours.
3. Pass when every scheduled poll has a recorded outcome (`new_items`, `no_new_items`, `not_modified` or
   `failed`), each outcome matches what the site returned, all four feeds were polled successfully at
   least once, and no host was polled faster than its limit. A healthy feed with no new items passes.
   Failures and "not modified" need not occur; the replay test covers them.
4. Write the counts in this file. No headlines, names or article links (PV-3).
5. Only then enable the remaining approved feeds.

The 30-day deletion arrives in M2. Until it works, delete the data collected in M1 after each run.

## Definition of done
- 29 feeds from 18 owners in the registry, each with `response` and `approval` recorded.
- The merge criteria above pass in CI; the feed parser has property-based tests.
- The replay test passes in CI and the live trial passed. Only approved feeds are enabled.
- `make check` passes; threat model updated with the tests as evidence.

## Where things stand
Updated 2026-12-16. Plan written and the feed list added as configuration only: no feed has been
checked from this system, approved or enabled. No M1 code exists.

Open points:
- Six of the 29 feeds were seen only through a feed directory, because a direct fetch was refused.
  If a site refuses the collector too, the feed is rejected, not worked around.
- CBC/Radio-Canada is the only Canadian news owner. A story that only Canadian news outlets cover
  therefore cannot reach two owner groups, which the Corroborated state needs, until M3 adds sources.

Follow-ups from the plan review, not blockers for this plan:
- Threat model: give a reason for each "After controls" rating. Under its matrix, a high-impact risk
  cannot be Low unless the impact also falls. Do this before any M1 rating changes.
- ADR-0015: resolve before M2 whether a quarterly review is enough, or person links also need an expiry
  or explicit renewal. Once it is accepted, mark the automatic-save instruction in ADR-0014 superseded.

Next step: the maintainer merges this plan. Code starts after the maintainer's OK.
