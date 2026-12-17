# ADR-0015: No automatic archive saves, and an expiry for person links

- Status: Proposed
- Date: 2026-12-16
- Requirements: FR-13, FR-16, PV-1, PV-2, PV-3, PV-5, NFR-6
- Amends: ADR-0014 (archive saves; how long person links are kept)

## Context
ADR-0014 lets Cycan ask the Wayback Machine to save an article when no copy exists, and keeps the
private `person_link` table permanently. A save request publishes a lasting public copy at this
system's request, and the archive's terms have not been reviewed. A permanent table of people mentioned
beside threat actors holds personal information, including mistakes, with no point at which it is
checked or removed.

## Options considered
1. Keep ADR-0014 as it is: the most history; saves happen without a review and links never expire.
2. Drop archive lookups and the link table: least data held; loses dead-link backup and link analysis.
3. Keep both, with saves off by default and an expiry on person links: some history is lost.

## Decision
Option 3.

- **Archive saves are off by default.** Looking up an existing copy is still allowed once the M2 terms
  check passes. Asking for a new save needs an explicit setting, and that setting stays off until the
  maintainer has reviewed saves.
- **Person links expire.** An entry is deleted 12 months after its event was last seen. The date comes
  from the event, so the table keeps exactly its four fields (PV-2).
- **Person links are reviewed.** Every quarter the maintainer checks the table and deletes wrong entries.

The 12 months and the quarterly review are proposed values, to confirm before M2 builds the table.

## Consequences
- Some event articles will have no archived copy if the original disappears.
- Link analysis covers about a year, not the whole history.
- M2 tests that no save request is sent with the default settings, and that expired person links are
  deleted, including while archive lookups fail.
- On acceptance, PV-1 in the [security baseline](../security/baseline.md) changes to name this expiry.
