# Release checklist (gate G4)

Copy into the release pull request and tick each item.

- [ ] All milestone definitions of done met; plan file updated
- [ ] CI green on the release commit: lint, types, tests, Semgrep, Bandit, gitleaks, pip-audit, npm audit, image scan
- [ ] No open high or critical findings (static analysis, dependencies, ZAP baseline scan)
- [ ] Evaluation report on `eval/v1` attached; metrics meet targets or an ADR records the change
- [ ] Privacy requirements PV-1 to PV-5 checked
- [ ] If the repo is public: branch protection on `main` and private vulnerability reporting are on
- [ ] Threat model reviewed for this release; new trust boundaries covered
- [ ] CycloneDX SBOM generated with Syft and attached to the release
- [ ] Services bind to localhost only (check with `ss -tlnp` while the stack runs)
- [ ] `.env.example` lists every variable; no secrets in the repo history (gitleaks full scan)
- [ ] README and attribution (GDELT, GeoNames, MITRE ATT&CK) up to date
- [ ] Tagged with a semantic version; release notes written
- [ ] Signed off by the maintainer
