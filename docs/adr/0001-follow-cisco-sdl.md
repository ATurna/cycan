# ADR-0001: Follow Cisco's secure development lifecycle, scaled down

- Status: Accepted (2026-12-16, after the [M0 check](../plans/m0-foundation.md#cisco-sdl-check))
- Date: 2026-12-14
- Requirements: all SR

## Context
The project is planned to Cisco software engineering standards. Cisco publicly
describes a Secure Development Lifecycle with six phases (Plan, Develop, Validate, Launch,
Operate, Monitor) and seven CSDL practices (Product Security Requirements, Third-Party
Security, Secure Design, Secure Coding, Secure Coding Standards, Secure Analysis,
Vulnerability Testing). Cisco does not publish its internal gate criteria.

## Options considered
1. No formal process: fastest start, weak evidence of practice.
2. NIST SSDF (SP 800-218) directly: well documented, less recognisable as a company practice.
3. Cisco's published SDL and CSDL practices, scaled down, with SSDF as a cross-check.

## Decision
Option 3. Each CSDL practice maps to a repo artifact (baseline, SBOM, threat model,
coding standard, static analysis, vulnerability testing). Four gates of this project's
own design: G1 design review, G2 merge, G3 quality, G4 release.

## Accepted exceptions
Accepted by the maintainer on 2026-12-16:

1. **M0 code came before the G1 review.** The tooling and the empty stack were built before the
   threat model was approved. No news was collected in that time. From M1 on, the design review
   comes first.
2. **No branch protection on `main` during M0.** GitHub did not offer it while the repository was
   private, so gate G2 relied on the maintainer merging only when CI was green. Turn it on once the
   repository is public.

## Consequences
More documents up front; every milestone must update the threat model and plan. In return,
each requirement is traceable to a test or check, which is the evidence a reviewer looks for.
