# Security policy

cycan runs locally and is not offered as a service.

## Reporting a problem
If you find a security problem, open a private report through GitHub's
"Report a vulnerability" button on this repository (Security tab). Please do not open a
public issue for security problems.

## How issues are handled
- Findings are triaged with CVSS v3.1 severity.
- High and critical findings block merges and releases until fixed (gate G2 and G4).
- Fixes reference the finding in the commit message and update the threat model if a
  trust boundary changed.

## Scope
In scope: this repository's code, configuration and CI. Out of scope: third-party news
sources and their content.
