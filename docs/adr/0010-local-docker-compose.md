# ADR-0010: Local single-user deployment on Docker Compose

- Status: Accepted
- Date: 2026-12-16
- Requirements: NFR-5, NFR-8, SR-7

## Context
Version 1 has one user and stores full article text privately for 30 days (ADR-0005). It must
start with one command and stay off the network.

## Options considered
1. Services installed directly on the host: least overhead, hardest to reproduce.
2. Docker Compose, bound to localhost: one command, same on any machine.
3. Public hosting: easy to show to others, but needs accounts, TLS, hardening and a review of
   copyright and source terms.

## Decision
Option 2. Compose runs the whole stack. Only the API publishes a port, on 127.0.0.1. There is
no public hosting in version 1.

## Consequences
No user accounts are needed, because only local users can reach the service. Anyone with access
to the machine can read the dashboard. A demo for others needs screenshots or a local run.
Public hosting would need a new ADR and a threat model review.
