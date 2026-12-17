# ADR-0015: No automatic archive saves, and a quarterly review of person links

- Status: Proposed
- Date: 2026-12-16
- Requirements: FR-13, FR-16, PV-1, PV-2, PV-3, PV-5, NFR-6
- Amends: ADR-0014 (archive saves; review of person links)

## Context
ADR-0014 lets Cycan ask the Wayback Machine to save an article when no copy exists, and keeps the
private `person_link` table permanently. A save request publishes a lasting public copy at this
system's request, and the archive's terms have not been reviewed. A permanent table of people mentioned
beside threat actors holds personal information, including mistakes, with no point at which it is
checked.

## Options considered
1. Keep ADR-0014 as it is: the most history; saves happen without a review and links are never checked.
2. Saves off by default, and person links expire after a set time: least data held; link analysis loses
   its history.
3. Saves off by default, and person links kept permanently with a regular review: history kept; the
   review has to happen for mistakes to be found.

## Decision
Option 3.

- **Archive saves are off by default.** Looking up an existing copy is still allowed once the M2 terms
  check passes. Asking for a new save needs an explicit setting, and that setting stays off until the
  maintainer has reviewed saves.
- **Person links have no expiry.** They are kept permanently, as in ADR-0014.
- **Person links are reviewed every quarter.** The maintainer checks the table and deletes wrong entries.

## Consequences
- Some event articles will have no archived copy if the original disappears.
- The table holds personal information with no end date, so a missed review leaves mistakes in place.
- The table keeps exactly its four fields (PV-2). Review dates are noted outside it, with no names.
- M2 tests that no save request is sent with the default settings, and that the 90-day cleanup leaves
  person links in place.
